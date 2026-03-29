import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/trip_model.dart';
import '../repositories/trip_repository.dart';

final tripRepositoryProvider = Provider<TripRepository>((_) => TripRepository());

// Active trip stream for a rider
final riderActiveTripProvider = StreamProvider.family<TripModel?, String>((ref, tripId) {
  return ref.watch(tripRepositoryProvider).tripStream(tripId);
});

// Rider trip history
final riderTripHistoryProvider = StreamProvider.family<List<TripModel>, String>((ref, riderId) {
  return ref.watch(tripRepositoryProvider).riderTripHistory(riderId);
});

// Driver trip history
final driverTripHistoryProvider = StreamProvider.family<List<TripModel>, String>((ref, driverId) {
  return ref.watch(tripRepositoryProvider).driverTripHistory(driverId);
});

// Available trips for driver
final availableTripsProvider = StreamProvider.family<List<TripModel>, String>((ref, vehicleType) {
  return ref.watch(tripRepositoryProvider).availableTripRequests(vehicleType);
});

// Current active trip ID (stored locally during session)
final activeTripIdProvider = StateProvider<String?>((ref) => null);

// Ride request state
class RideRequestState {
  final bool isLoading;
  final String? error;
  final TripModel? trip;
  final String selectedVehicleType;

  const RideRequestState({
    this.isLoading = false,
    this.error,
    this.trip,
    this.selectedVehicleType = 'Car',
  });

  RideRequestState copyWith({
    bool? isLoading,
    String? error,
    TripModel? trip,
    String? selectedVehicleType,
  }) =>
      RideRequestState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
        trip: trip ?? this.trip,
        selectedVehicleType: selectedVehicleType ?? this.selectedVehicleType,
      );
}

class RideRequestNotifier extends StateNotifier<RideRequestState> {
  final TripRepository _repo;
  final Ref _ref;

  RideRequestNotifier(this._repo, this._ref) : super(const RideRequestState());

  void selectVehicleType(String type) {
    state = state.copyWith(selectedVehicleType: type);
  }

  Future<bool> requestRide({
    required String riderId,
    required LatLng pickupLocation,
    required String pickupAddress,
    required LatLng destinationLocation,
    required String destinationAddress,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repo.createTrip(
      riderId: riderId,
      pickupLocation: pickupLocation,
      pickupAddress: pickupAddress,
      destinationLocation: destinationLocation,
      destinationAddress: destinationAddress,
      vehicleType: state.selectedVehicleType,
    );

    return result.fold(
      (error) {
        state = state.copyWith(isLoading: false, error: error);
        return false;
      },
      (trip) {
        state = state.copyWith(isLoading: false, trip: trip);
        _ref.read(activeTripIdProvider.notifier).state = trip.id;
        return true;
      },
    );
  }

  Future<void> cancelTrip(String tripId) async {
    await _repo.cancelTrip(tripId: tripId, reason: 'Cancelled by rider');
    _ref.read(activeTripIdProvider.notifier).state = null;
    state = const RideRequestState();
  }

  Future<bool> rateDriver({
    required String tripId,
    required double rating,
  }) async {
    final result = await _repo.rateTrip(
      tripId: tripId,
      isRider: true,
      rating: rating,
    );
    return result.fold((_) => false, (_) => true);
  }

  void reset() {
    state = const RideRequestState();
    _ref.read(activeTripIdProvider.notifier).state = null;
  }
}

final rideRequestProvider =
    StateNotifierProvider<RideRequestNotifier, RideRequestState>((ref) {
  return RideRequestNotifier(ref.watch(tripRepositoryProvider), ref);
});
