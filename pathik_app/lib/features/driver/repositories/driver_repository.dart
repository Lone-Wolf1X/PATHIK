import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/driver_model.dart';
import '../../../core/services/firebase_service.dart';
import 'package:firebase_database/firebase_database.dart';

class DriverRepository {
  final _driversRef = FirebaseService.driversRef;
  final _locationsRef = FirebaseService.driverLocationsRef;

  // Save driver profile
  Future<Either<String, DriverModel>> saveDriver(DriverModel driver) async {
    try {
      await _driversRef.doc(driver.uid).set(driver.toMap());
      return Right(driver);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Get driver profile
  Future<Either<String, DriverModel?>> getDriver(String uid) async {
    try {
      final doc = await _driversRef.doc(uid).get();
      if (!doc.exists) return const Right(null);
      return Right(DriverModel.fromFirestore(doc));
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Stream driver profile
  Stream<DriverModel?> driverStream(String uid) {
    return _driversRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return DriverModel.fromFirestore(doc);
    });
  }

  // Toggle online/offline status
  Future<Either<String, void>> setOnlineStatus({
    required String uid,
    required bool isOnline,
    LatLng? location,
  }) async {
    try {
      final update = <String, dynamic>{'isOnline': isOnline};
      if (location != null) {
        update['currentLocation'] =
            GeoPoint(location.latitude, location.longitude);
      }
      await _driversRef.doc(uid).update(update);

      // Update or remove from realtime DB
      if (isOnline && location != null) {
        await _locationsRef.child(uid).set({
          'lat': location.latitude,
          'lng': location.longitude,
          'updatedAt': ServerValue.timestamp,
        });
      } else {
        await _locationsRef.child(uid).remove();
      }

      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Update driver's real-time location
  Future<void> updateLocation(String uid, LatLng location, double heading) async {
    await _locationsRef.child(uid).update({
      'lat': location.latitude,
      'lng': location.longitude,
      'heading': heading,
      'updatedAt': ServerValue.timestamp,
    });

    await _driversRef.doc(uid).update({
      'currentLocation': GeoPoint(location.latitude, location.longitude),
    });
  }

  // Stream nearby online drivers
  Stream<List<DriverModel>> nearbyDriversStream(String vehicleType) {
    return _driversRef
        .where('isOnline', isEqualTo: true)
        .where('vehicleType', isEqualTo: vehicleType)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => DriverModel.fromFirestore(doc)).toList());
  }

  // Update driver rating after trip
  Future<void> updateRating(String uid, double newRating, int totalTrips) async {
    await _driversRef.doc(uid).update({
      'rating': newRating,
      'totalTrips': totalTrips,
    });
  }

  // Add earnings
  Future<void> addEarnings(String uid, double amountNPR) async {
    await _driversRef.doc(uid).update({
      'totalEarningsNPR': FieldValue.increment(amountNPR),
      'totalTrips': FieldValue.increment(1),
    });
  }
}
