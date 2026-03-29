import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/trip_model.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/utils/helpers.dart';

class TripRepository {
  final _tripsRef = FirebaseService.tripsRef;
  final _uuid = const Uuid();

  // Create a new trip request
  Future<Either<String, TripModel>> createTrip({
    required String riderId,
    required LatLng pickupLocation,
    required String pickupAddress,
    required LatLng destinationLocation,
    required String destinationAddress,
    required String vehicleType,
  }) async {
    try {
      final tripId = _uuid.v4();
      final distanceKm =
          Helpers.calculateFare(distanceKm: 0, durationMinutes: 0);
      // Calculate estimated distance
      final distance = _estimateDistance(pickupLocation, destinationLocation);
      final estimatedFare = Helpers.calculateFare(
        distanceKm: distance,
        durationMinutes: distance * 3, // rough estimate
      );

      final trip = TripModel(
        id: tripId,
        riderId: riderId,
        pickupLocation: pickupLocation,
        pickupAddress: pickupAddress,
        destinationLocation: destinationLocation,
        destinationAddress: destinationAddress,
        status: TripStatus.searching,
        vehicleType: vehicleType,
        fareNPR: estimatedFare,
        distanceKm: distance,
        createdAt: DateTime.now(),
      );

      await _tripsRef.doc(tripId).set(trip.toMap());
      return Right(trip);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Driver accepts a trip
  Future<Either<String, void>> acceptTrip({
    required String tripId,
    required String driverId,
  }) async {
    try {
      await _tripsRef.doc(tripId).update({
        'driverId': driverId,
        'status': TripStatus.accepted.name,
        'acceptedAt': Timestamp.now(),
      });
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Driver arrived at pickup
  Future<Either<String, void>> markDriverArrived(String tripId) async {
    try {
      await _tripsRef.doc(tripId).update({
        'status': TripStatus.driverArrived.name,
        'arrivedAt': Timestamp.now(),
      });
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Start the trip
  Future<Either<String, void>> startTrip(String tripId) async {
    try {
      await _tripsRef.doc(tripId).update({
        'status': TripStatus.inProgress.name,
        'startedAt': Timestamp.now(),
      });
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Complete the trip
  Future<Either<String, void>> completeTrip({
    required String tripId,
    required double fareNPR,
    required double distanceKm,
    required int durationSeconds,
  }) async {
    try {
      await _tripsRef.doc(tripId).update({
        'status': TripStatus.completed.name,
        'fareNPR': fareNPR,
        'distanceKm': distanceKm,
        'durationSeconds': durationSeconds,
        'paymentStatus': PaymentStatus.completed.name,
        'completedAt': Timestamp.now(),
      });
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Cancel trip
  Future<Either<String, void>> cancelTrip({
    required String tripId,
    required String reason,
  }) async {
    try {
      await _tripsRef.doc(tripId).update({
        'status': TripStatus.cancelled.name,
        'cancelReason': reason,
      });
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Rate trip
  Future<Either<String, void>> rateTrip({
    required String tripId,
    required bool isRider,
    required double rating,
  }) async {
    try {
      await _tripsRef.doc(tripId).update({
        isRider ? 'driverRating' : 'riderRating': rating,
      });
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Stream a single trip
  Stream<TripModel?> tripStream(String tripId) {
    return _tripsRef.doc(tripId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return TripModel.fromFirestore(doc);
    });
  }

  // Get trip history for a rider
  Stream<List<TripModel>> riderTripHistory(String riderId) {
    return _tripsRef
        .where('riderId', isEqualTo: riderId)
        .where('status', isEqualTo: TripStatus.completed.name)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => TripModel.fromFirestore(doc)).toList());
  }

  // Get trip history for a driver
  Stream<List<TripModel>> driverTripHistory(String driverId) {
    return _tripsRef
        .where('driverId', isEqualTo: driverId)
        .where('status', isEqualTo: TripStatus.completed.name)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => TripModel.fromFirestore(doc)).toList());
  }

  // Stream available trip requests near a driver (searching status)
  Stream<List<TripModel>> availableTripRequests(String vehicleType) {
    return _tripsRef
        .where('status', isEqualTo: TripStatus.searching.name)
        .where('vehicleType', isEqualTo: vehicleType)
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => TripModel.fromFirestore(doc)).toList());
  }

  double _estimateDistance(LatLng from, LatLng to) {
    // Rough Haversine approximation in km
    const R = 6371.0;
    final dLat = _toRad(to.latitude - from.latitude);
    final dLng = _toRad(to.longitude - from.longitude);
    final a = (dLat / 2) * (dLat / 2) +
        (from.latitude * 3.14159 / 180).abs() *
            (to.latitude * 3.14159 / 180).abs() *
            (dLng / 2) *
            (dLng / 2);
    return R * 2 * (a < 1 ? a : 1);
  }

  double _toRad(double deg) => deg * 3.14159 / 180;
}
