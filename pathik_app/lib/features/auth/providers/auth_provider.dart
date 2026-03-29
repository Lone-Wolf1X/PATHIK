import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../../../core/services/firebase_service.dart';

// Repository provider
final authRepositoryProvider = Provider<AuthRepository>((_) => AuthRepository());

// Auth state stream
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

// Current user profile stream
final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final uid = FirebaseService.currentUid;
  if (uid == null) return Stream.value(null);
  return ref.watch(authRepositoryProvider).userStream(uid);
});

// OTP state
class OtpState {
  final String? verificationId;
  final bool isLoading;
  final String? error;
  final bool codeSent;

  const OtpState({
    this.verificationId,
    this.isLoading = false,
    this.error,
    this.codeSent = false,
  });

  OtpState copyWith({
    String? verificationId,
    bool? isLoading,
    String? error,
    bool? codeSent,
  }) =>
      OtpState(
        verificationId: verificationId ?? this.verificationId,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        codeSent: codeSent ?? this.codeSent,
      );
}

class OtpNotifier extends StateNotifier<OtpState> {
  final AuthRepository _repo;

  OtpNotifier(this._repo) : super(const OtpState());

  Future<void> sendOtp(String phoneNumber) async {
    state = state.copyWith(isLoading: true, error: null);

    await _repo.sendOtp(
      phoneNumber: phoneNumber,
      onCodeSent: (verificationId) {
        state = state.copyWith(
          verificationId: verificationId,
          isLoading: false,
          codeSent: true,
        );
      },
      onError: (e) {
        state = state.copyWith(
          isLoading: false,
          error: _mapError(e.code),
        );
      },
    );
  }

  Future<String?> verifyOtp(String otp) async {
    if (state.verificationId == null) return 'Session expired';
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repo.verifyOtp(
      verificationId: state.verificationId!,
      smsCode: otp,
    );

    return result.fold(
      (error) {
        state = state.copyWith(isLoading: false, error: error);
        return error;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return null;
      },
    );
  }

  void reset() => state = const OtpState();

  String _mapError(String code) {
    switch (code) {
      case 'invalid-phone-number':
        return 'Invalid phone number format.';
      case 'too-many-requests':
        return 'Too many requests. Try again later.';
      default:
        return 'Failed to send OTP. Please try again.';
    }
  }
}

final otpProvider = StateNotifierProvider<OtpNotifier, OtpState>((ref) {
  return OtpNotifier(ref.watch(authRepositoryProvider));
});

// Auth actions
class AuthActionsNotifier extends StateNotifier<AsyncValue<void>> {
  final AuthRepository _repo;

  AuthActionsNotifier(this._repo) : super(const AsyncValue.data(null));

  Future<bool> saveProfile(UserModel user) async {
    state = const AsyncValue.loading();
    final result = await _repo.saveUser(user);
    return result.fold(
      (error) {
        state = AsyncValue.error(error, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncValue.data(null);
        return true;
      },
    );
  }

  Future<void> signOut() async {
    await _repo.signOut();
  }
}

final authActionsProvider =
    StateNotifierProvider<AuthActionsNotifier, AsyncValue<void>>((ref) {
  return AuthActionsNotifier(ref.watch(authRepositoryProvider));
});
