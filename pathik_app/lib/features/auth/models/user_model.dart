import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum UserRole { rider, driver, both }

class UserModel extends Equatable {
  final String uid;
  final String name;
  final String phone;
  final UserRole role;
  final String? photoUrl;
  final double rating;
  final int totalTrips;
  final String? fcmToken;
  final DateTime createdAt;
  final bool isActive;

  const UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.role,
    this.photoUrl,
    this.rating = 5.0,
    this.totalTrips = 0,
    this.fcmToken,
    required this.createdAt,
    this.isActive = true,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == data['role'],
        orElse: () => UserRole.rider,
      ),
      photoUrl: data['photoUrl'],
      rating: (data['rating'] ?? 5.0).toDouble(),
      totalTrips: data['totalTrips'] ?? 0,
      fcmToken: data['fcmToken'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'phone': phone,
        'role': role.name,
        'photoUrl': photoUrl,
        'rating': rating,
        'totalTrips': totalTrips,
        'fcmToken': fcmToken,
        'createdAt': Timestamp.fromDate(createdAt),
        'isActive': isActive,
      };

  UserModel copyWith({
    String? name,
    UserRole? role,
    String? photoUrl,
    double? rating,
    int? totalTrips,
    String? fcmToken,
    bool? isActive,
  }) =>
      UserModel(
        uid: uid,
        name: name ?? this.name,
        phone: phone,
        role: role ?? this.role,
        photoUrl: photoUrl ?? this.photoUrl,
        rating: rating ?? this.rating,
        totalTrips: totalTrips ?? this.totalTrips,
        fcmToken: fcmToken ?? this.fcmToken,
        createdAt: createdAt,
        isActive: isActive ?? this.isActive,
      );

  @override
  List<Object?> get props =>
      [uid, name, phone, role, photoUrl, rating, totalTrips, isActive];
}
