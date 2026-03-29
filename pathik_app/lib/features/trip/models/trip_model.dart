import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum TripStatus {
  searching,
  accepted,
  driverArrived,
  inProgress,
  completed,
  cancelled,
}

enum PaymentMethod { cash }

enum PaymentStatus { pending, completed }

class TripModel extends Equatable {
  final String id;
  final String riderId;
  final String? driverId;
  final LatLng pickupLocation;
  final String pickupAddress;
  final LatLng destinationLocation;
  final String destinationAddress;
  final TripStatus status;
  final double? fareNPR;
  final double? distanceKm;
  final int? durationSeconds;
  final String vehicleType;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final double? riderRating;
  final double? driverRating;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? arrivedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? cancelReason;

  const TripModel({
    required this.id,
    required this.riderId,
    this.driverId,
    required this.pickupLocation,
    required this.pickupAddress,
    required this.destinationLocation,
    required this.destinationAddress,
    required this.status,
    this.fareNPR,
    this.distanceKm,
    this.durationSeconds,
    required this.vehicleType,
    this.paymentMethod = PaymentMethod.cash,
    this.paymentStatus = PaymentStatus.pending,
    this.riderRating,
    this.driverRating,
    required this.createdAt,
    this.acceptedAt,
    this.arrivedAt,
    this.startedAt,
    this.completedAt,
    this.cancelReason,
  });

  factory TripModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    GeoPoint pickup = data['pickupLocation'];
    GeoPoint destination = data['destinationLocation'];

    return TripModel(
      id: doc.id,
      riderId: data['riderId'] ?? '',
      driverId: data['driverId'],
      pickupLocation: LatLng(pickup.latitude, pickup.longitude),
      pickupAddress: data['pickupAddress'] ?? '',
      destinationLocation:
          LatLng(destination.latitude, destination.longitude),
      destinationAddress: data['destinationAddress'] ?? '',
      status: TripStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => TripStatus.searching,
      ),
      fareNPR: (data['fareNPR'] as num?)?.toDouble(),
      distanceKm: (data['distanceKm'] as num?)?.toDouble(),
      durationSeconds: data['durationSeconds'],
      vehicleType: data['vehicleType'] ?? 'Car',
      paymentMethod: PaymentMethod.values.firstWhere(
        (p) => p.name == data['paymentMethod'],
        orElse: () => PaymentMethod.cash,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (p) => p.name == data['paymentStatus'],
        orElse: () => PaymentStatus.pending,
      ),
      riderRating: (data['riderRating'] as num?)?.toDouble(),
      driverRating: (data['driverRating'] as num?)?.toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      acceptedAt: (data['acceptedAt'] as Timestamp?)?.toDate(),
      arrivedAt: (data['arrivedAt'] as Timestamp?)?.toDate(),
      startedAt: (data['startedAt'] as Timestamp?)?.toDate(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      cancelReason: data['cancelReason'],
    );
  }

  Map<String, dynamic> toMap() => {
        'riderId': riderId,
        'driverId': driverId,
        'pickupLocation':
            GeoPoint(pickupLocation.latitude, pickupLocation.longitude),
        'pickupAddress': pickupAddress,
        'destinationLocation': GeoPoint(
            destinationLocation.latitude, destinationLocation.longitude),
        'destinationAddress': destinationAddress,
        'status': status.name,
        'fareNPR': fareNPR,
        'distanceKm': distanceKm,
        'durationSeconds': durationSeconds,
        'vehicleType': vehicleType,
        'paymentMethod': paymentMethod.name,
        'paymentStatus': paymentStatus.name,
        'riderRating': riderRating,
        'driverRating': driverRating,
        'createdAt': Timestamp.fromDate(createdAt),
        'acceptedAt': acceptedAt != null ? Timestamp.fromDate(acceptedAt!) : null,
        'arrivedAt': arrivedAt != null ? Timestamp.fromDate(arrivedAt!) : null,
        'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
        'completedAt':
            completedAt != null ? Timestamp.fromDate(completedAt!) : null,
        'cancelReason': cancelReason,
      };

  TripModel copyWith({
    String? driverId,
    TripStatus? status,
    double? fareNPR,
    double? distanceKm,
    int? durationSeconds,
    PaymentStatus? paymentStatus,
    double? riderRating,
    double? driverRating,
    DateTime? acceptedAt,
    DateTime? arrivedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    String? cancelReason,
  }) =>
      TripModel(
        id: id,
        riderId: riderId,
        driverId: driverId ?? this.driverId,
        pickupLocation: pickupLocation,
        pickupAddress: pickupAddress,
        destinationLocation: destinationLocation,
        destinationAddress: destinationAddress,
        status: status ?? this.status,
        fareNPR: fareNPR ?? this.fareNPR,
        distanceKm: distanceKm ?? this.distanceKm,
        durationSeconds: durationSeconds ?? this.durationSeconds,
        vehicleType: vehicleType,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        riderRating: riderRating ?? this.riderRating,
        driverRating: driverRating ?? this.driverRating,
        createdAt: createdAt,
        acceptedAt: acceptedAt ?? this.acceptedAt,
        arrivedAt: arrivedAt ?? this.arrivedAt,
        startedAt: startedAt ?? this.startedAt,
        completedAt: completedAt ?? this.completedAt,
        cancelReason: cancelReason ?? this.cancelReason,
      );

  bool get isActive =>
      status == TripStatus.accepted ||
      status == TripStatus.driverArrived ||
      status == TripStatus.inProgress;

  @override
  List<Object?> get props => [id, riderId, driverId, status, fareNPR];
}
