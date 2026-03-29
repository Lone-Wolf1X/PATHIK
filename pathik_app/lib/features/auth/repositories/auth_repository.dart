import 'package:firebase_auth/firebase_auth.dart';
import 'package:dartz/dartz.dart';
import '../models/user_model.dart';
import '../../../core/services/firebase_service.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseService.auth;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Send OTP to phone number
  Future<Either<String, String>> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(FirebaseAuthException) onError,
  }) async {
    try {
      String? verificationId;

      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(e);
        },
        codeSent: (String vId, int? resendToken) {
          verificationId = vId;
          onCodeSent(vId);
        },
        codeAutoRetrievalTimeout: (String vId) {
          verificationId = vId;
        },
        timeout: const Duration(seconds: 60),
      );

      return Right(verificationId ?? '');
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Verify OTP and sign in
  Future<Either<String, UserCredential>> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      return Right(userCredential);
    } on FirebaseAuthException catch (e) {
      return Left(_mapAuthError(e.code));
    } catch (e) {
      return Left('An unexpected error occurred');
    }
  }

  // Save or update user in Firestore
  Future<Either<String, UserModel>> saveUser(UserModel user) async {
    try {
      await FirebaseService.usersRef.doc(user.uid).set(user.toMap());
      return Right(user);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Get user from Firestore
  Future<Either<String, UserModel?>> getUser(String uid) async {
    try {
      final doc = await FirebaseService.usersRef.doc(uid).get();
      if (!doc.exists) return const Right(null);
      return Right(UserModel.fromFirestore(doc));
    } catch (e) {
      return Left(e.toString());
    }
  }

  // Stream user profile
  Stream<UserModel?> userStream(String uid) {
    return FirebaseService.usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Update FCM token
  Future<void> updateFcmToken(String uid, String token) async {
    await FirebaseService.usersRef.doc(uid).update({'fcmToken': token});
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-verification-code':
        return 'Invalid OTP. Please try again.';
      case 'session-expired':
        return 'OTP session expired. Please request a new one.';
      case 'too-many-requests':
        return 'Too many attempts. Please try later.';
      default:
        return 'Verification failed. Please try again.';
    }
  }
}
