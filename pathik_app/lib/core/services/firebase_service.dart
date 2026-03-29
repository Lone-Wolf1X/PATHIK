import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseService {
  FirebaseService._();

  static final FirebaseAuth auth = FirebaseAuth.instance;
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;
  static final FirebaseDatabase database = FirebaseDatabase.instance;
  static final FirebaseMessaging messaging = FirebaseMessaging.instance;

  static User? get currentUser => auth.currentUser;
  static String? get currentUid => auth.currentUser?.uid;

  static bool get isLoggedIn => auth.currentUser != null;

  // Firestore references
  static CollectionReference get usersRef => firestore.collection('users');
  static CollectionReference get driversRef => firestore.collection('drivers');
  static CollectionReference get tripsRef => firestore.collection('trips');
  static CollectionReference get ratingsRef => firestore.collection('ratings');

  // Realtime DB references
  static DatabaseReference get locationsRef =>
      database.ref('locations');
  static DatabaseReference get driverLocationsRef =>
      database.ref('driver_locations');

  static DatabaseReference driverLocationRef(String uid) =>
      driverLocationsRef.child(uid);

  static Future<String?> getFcmToken() async {
    try {
      return await messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  static Future<void> requestNotificationPermission() async {
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }
}
