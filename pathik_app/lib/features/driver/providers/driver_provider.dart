import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/driver_model.dart';
import '../repositories/driver_repository.dart';
import '../../trip/models/trip_model.dart';
import '../../trip/repositories/trip_repository.dart';
import '../../../core/services/firebase_service.dart';

final driverRepositoryProvider =
    Provider<DriverRepository>((_) => DriverRepository());

// Driver profile stream
final driverProfileProvider = StreamProvider<DriverModel?>((ref) {
  final uid = FirebaseService.currentUid;
  if (uid == null) return Stream.value(null);
  return ref.watch(driverRepositoryProvider).driverStream(uid);
});

// Nearby drivers (for rider map)
final nearbyDriversProvider =
    StreamProvider.family<List<DriverModel>, String>((ref, vehicleType) {
  return ref.watch(driverRepositoryProvider).nearbyDriversStream(vehicleType);
});

// Driver online/trip management
class DriverSessionState {
  final bool isOnline;
  final bool isLoading;
  final String? error;
  final TripModel? activeTrip;
  final LatLng? currentLocation;

  const DriverSessionState({
    this.isOnline = false,
    this.isLoading = false,
    this.error,
    this.activeTrip,
    this.currentLocation,
  });

  DriverSessionState copyWith({
    bool? isOnline,
    bool? isLoading,
    String? error,
    TripModel? activeTrip,
    LatLng? currentLocation,
  }) =>
      DriverSessionState(
        isOnline: isOnline ?? this.isOnline,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        activeTrip: activeTrip ?? this.activeTrip,
        currentLocation: currentLocation ?? this.currentLocation,
      );
}

class DriverSessionNotifier extends StateNotifier<DriverSessionState> {
  final DriverRepository _driverRepo;
  final TripRepository _tripRepo;
  StreamSubscription<Position>? _locationSub;
  StreamSubscription<TripModel?>? _tripSub;

  DriverSessionNotifier(this._driverRepo, this._tripRepo)
      : super(const DriverSessionState());

  Future<void> goOnline(String uid) async {
    state = state.copyWith(isLoading: true);

    final position = await Geolocator.getCurrentPosition();
    final location = LatLng(position.latitude, position.longitude);

    final result = await _driverRepo.setOnlineStatus(
      uid: uid,
      isOnline: true,
      location: location,
    );

    result.fold(
      (error) => state = state.copyWith(isLoading: false, error: error),
      (_) {
        state = state.copyWith(
          isOnline: true,
          isLoading: false,
          currentLocation: location,
        );
        _startLocationUpdates(uid);
      },
    );
  }

  Future<void> goOffline(String uid) async {
    _stopLocationUpdates();
    await _driverRepo.setOnlineStatus(uid: uid, isOnline: false);
    state = state.copyWith(isOnline: false, activeTrip: null);
  }

  Future<bool> acceptTrip({
    required String tripId,
    required String driverId,
  }) async {
    state = state.copyWith(isLoading: true);

    final result = await _tripRepo.acceptTrip(
      tripId: tripId,
      driverId: driverId,
    );

    return result.fold(
      (error) {
        state = state.copyWith(isLoading: false, error: error);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        _listenToTrip(tripId);
        return true;
      },
    );
  }

  Future<void> markArrived(String tripId) async {
    await _tripRepo.markDriverArrived(tripId);
  }

  Future<void> startTrip(String tripId) async {
    await _tripRepo.startTrip(tripId);
  }

  Future<bool> completeTrip({
    required String tripId,
    required String driverId,
    required double fareNPR,
    required double distanceKm,
    required int durationSeconds,
  }) async {
    final result = await _tripRepo.completeTrip(
      tripId: tripId,
      fareNPR: fareNPR,
      distanceKm: distanceKm,
      durationSeconds: durationSeconds,
    );

    return result.fold(
      (_) => false,
      (_) async {
        await _driverRepo.addEarnings(driverId, fareNPR);
        _tripSub?.cancel();
        state = state.copyWith(activeTrip: null);
        return true;
      },
    );
  }

  void _startLocationUpdates(String uid) {
    _locationSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 15,
      ),
    ).listen((position) {
      final location = LatLng(position.latitude, position.longitude);
      state = state.copyWith(currentLocation: location);
      _driverRepo.updateLocation(uid, location, position.heading);
    });
  }

  void _stopLocationUpdates() {
    _locationSub?.cancel();
    _locationSub = null;
  }

  void _listenToTrip(String tripId) {
    _tripSub = _tripRepo.tripStream(tripId).listen((trip) {
      state = state.copyWith(activeTrip: trip);
    });
  }

  @override
  void dispose() {
    _stopLocationUpdates();
    _tripSub?.cancel();
    super.dispose();
  }
}

final driverSessionProvider =
    StateNotifierProvider<DriverSessionNotifier, DriverSessionState>((ref) {
  return DriverSessionNotifier(
    ref.watch(driverRepositoryProvider),
    ref.watch(Provider((_) => TripRepository())),
  );
});
