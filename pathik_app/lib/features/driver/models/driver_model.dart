import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DriverModel extends Equatable {
  final String uid;
  final String name;
  final String phone;
  final String? photoUrl;
  final double rating;
  final int totalTrips;
  final bool isOnline;
  final LatLng? currentLocation;
  final String vehicleType;
  final String vehicleNumber;
  final String vehicleModel;
  final String? vehicleColor;
  final String? licenseNumber;
  final double totalEarningsNPR;

  const DriverModel({
    required this.uid,
    required this.name,
    required this.phone,
    this.photoUrl,
    this.rating = 5.0,
    this.totalTrips = 0,
    this.isOnline = false,
    this.currentLocation,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.vehicleModel,
    this.vehicleColor,
    this.licenseNumber,
    this.totalEarningsNPR = 0.0,
  });

  factory DriverModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    GeoPoint? geo = data['currentLocation'];
    return DriverModel(
      uid: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      photoUrl: data['photoUrl'],
      rating: (data['rating'] ?? 5.0).toDouble(),
      totalTrips: data['totalTrips'] ?? 0,
      isOnline: data['isOnline'] ?? false,
      currentLocation:
          geo != null ? LatLng(geo.latitude, geo.longitude) : null,
      vehicleType: data['vehicleType'] ?? 'Car',
      vehicleNumber: data['vehicleNumber'] ?? '',
      vehicleModel: data['vehicleModel'] ?? '',
      vehicleColor: data['vehicleColor'],
      licenseNumber: data['licenseNumber'],
      totalEarningsNPR: (data['totalEarningsNPR'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'phone': phone,
        'photoUrl': photoUrl,
        'rating': rating,
        'totalTrips': totalTrips,
        'isOnline': isOnline,
        'currentLocation': currentLocation != null
            ? GeoPoint(currentLocation!.latitude, currentLocation!.longitude)
            : null,
        'vehicleType': vehicleType,
        'vehicleNumber': vehicleNumber,
        'vehicleModel': vehicleModel,
        'vehicleColor': vehicleColor,
        'licenseNumber': licenseNumber,
        'totalEarningsNPR': totalEarningsNPR,
      };

  DriverModel copyWith({
    bool? isOnline,
    LatLng? currentLocation,
    double? rating,
    int? totalTrips,
    double? totalEarningsNPR,
  }) =>
      DriverModel(
        uid: uid,
        name: name,
        phone: phone,
        photoUrl: photoUrl,
        rating: rating ?? this.rating,
        totalTrips: totalTrips ?? this.totalTrips,
        isOnline: isOnline ?? this.isOnline,
        currentLocation: currentLocation ?? this.currentLocation,
        vehicleType: vehicleType,
        vehicleNumber: vehicleNumber,
        vehicleModel: vehicleModel,
        vehicleColor: vehicleColor,
        licenseNumber: licenseNumber,
        totalEarningsNPR: totalEarningsNPR ?? this.totalEarningsNPR,
      );

  @override
  List<Object?> get props =>
      [uid, name, phone, isOnline, vehicleNumber, rating, totalTrips];
}
