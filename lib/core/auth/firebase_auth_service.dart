import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../exceptions/app_exception.dart';

/// Firebase Authentication Service
///
/// Provides unified authentication interface for multiple providers:
/// - Google (Firebase native)
/// - Apple (Firebase native)
abstract class AuthService {
  /// Authentication state stream
  Stream<User?> get authStateChanges;

  /// Current authenticated user
  User? get currentUser;

  /// Sign in with Google
  Future<UserCredential?> signInWithGoogle();

  /// Sign in with Apple
  Future<UserCredential?> signInWithApple();

  /// Sign in with Email & Password
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Sign out from all providers
  Future<void> signOut();

  /// Get current Firebase ID token
  Future<String?> getIdToken({bool forceRefresh = false});

  /// Check if user is authenticated
  bool get isAuthenticated;
}

/// Firebase Authentication Service Implementation
class FirebaseAuthService implements AuthService {
  static final FirebaseAuthService _instance = FirebaseAuthService._internal();
  factory FirebaseAuthService() => _instance;
  FirebaseAuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  User? get currentUser => _auth.currentUser;

  @override
  bool get isAuthenticated => currentUser != null;

  @override
  Future<UserCredential?> signInWithGoogle() async {
    try {
      debugPrint('🔵 Starting Google Sign-In process...');

      // Trigger Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        debugPrint('⚠️ Google Sign-In cancelled by user');
        return null;
      }

      debugPrint('✅ Google Sign-In successful: ${googleUser.email}');

      // Obtain authentication details from Google
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        throw const AppException('Google authentication tokens are null');
      }

      // Create Firebase credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with Google credential
      final userCredential = await _auth.signInWithCredential(credential);
      debugPrint(
        '✅ Firebase Google authentication successful: ${userCredential.user?.uid}',
      );

      return userCredential;
    } catch (e, stackTrace) {
      debugPrint('❌ Google Sign-In failed: $e');
      if (e is FirebaseAuthException) {
        throw AppException(
          'Google 로그인 실패: ${_getFirebaseAuthErrorMessage(e.code)}',
          error: e,
          stackTrace: stackTrace,
        );
      }
      throw AppException(
        'Google 로그인 중 오류가 발생했습니다.',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<UserCredential?> signInWithApple() async {
    try {
      debugPrint('🍎 Starting Apple Sign-In process...');

      // Check if Apple Sign-In is available
      if (defaultTargetPlatform != TargetPlatform.iOS && !kIsWeb) {
        throw const AppException(
          'Apple Sign-In is only available on iOS and Web',
        );
      }

      // Create Apple OAuth provider
      final appleProvider = OAuthProvider('apple.com');
      appleProvider.addScope('email');
      appleProvider.addScope('name');

      // Sign in with Apple using Firebase Auth
      UserCredential userCredential;

      // For iOS, use signInWithProvider
      userCredential = await _auth.signInWithProvider(appleProvider);

      debugPrint(
        '✅ Firebase Apple authentication successful: ${userCredential.user?.uid}',
      );
      return userCredential;
    } catch (e, stackTrace) {
      debugPrint('❌ Apple Sign-In failed: $e');
      if (e is FirebaseAuthException) {
        throw AppException(
          'Apple 로그인 실패: ${_getFirebaseAuthErrorMessage(e.code)}',
          error: e,
          stackTrace: stackTrace,
        );
      }
      throw AppException(
        'Apple 로그인 중 오류가 발생했습니다.',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint('📧 Starting Email/Password Sign-In process for $email ...');

      // Try sign-in first
      try {
        final cred = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        debugPrint(
          '✅ Firebase Email authentication successful: ${cred.user?.uid}',
        );
        return cred;
      } on FirebaseAuthException catch (e) {
        if (e.code != 'user-not-found') rethrow;

        debugPrint(
          'ℹ️ User not found for $email. Attempting to create user...',
        );
        // As a fallback for review accounts, create then sign-in
        try {
          await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          final cred = await _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
          debugPrint(
            '✅ Firebase Email account created and signed in: ${cred.user?.uid}',
          );
          return cred;
        } on FirebaseAuthException catch (ce) {
          throw AppException(
            '이메일 로그인 실패: ${_getFirebaseAuthErrorMessage(ce.code)}',
            error: ce,
          );
        }
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Email/Password Sign-In failed: $e');
      if (e is FirebaseAuthException) {
        throw AppException(
          '이메일 로그인 실패: ${_getFirebaseAuthErrorMessage(e.code)}',
          error: e,
          stackTrace: stackTrace,
        );
      }
      throw AppException(
        '이메일 로그인 중 오류가 발생했습니다.',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      debugPrint('🚪 Starting sign out process...');

      // Sign out from all providers
      await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);

      debugPrint('✅ Sign out successful');
    } catch (e, stackTrace) {
      debugPrint('❌ Sign out failed: $e');
      throw AppException(
        '로그아웃 중 오류가 발생했습니다.',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    try {
      final user = currentUser;
      if (user == null) {
        debugPrint('⚠️ No authenticated user for token retrieval');
        return null;
      }

      final token = await user.getIdToken(forceRefresh);
      debugPrint('✅ Firebase ID token retrieved successfully');
      return token;
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to get ID token: $e');
      throw AppException(
        '인증 토큰을 가져오는 중 오류가 발생했습니다.',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Convert Firebase Auth error codes to user-friendly Korean messages
  String _getFirebaseAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return '사용자를 찾을 수 없습니다.';
      case 'wrong-password':
        return '잘못된 비밀번호입니다.';
      case 'user-disabled':
        return '비활성화된 계정입니다.';
      case 'too-many-requests':
        return '너무 많은 시도입니다. 잠시 후 다시 시도해주세요.';
      case 'operation-not-allowed':
        return '허용되지 않은 로그인 방법입니다.';
      case 'invalid-email':
        return '유효하지 않은 이메일 주소입니다.';
      case 'account-exists-with-different-credential':
        return '다른 로그인 방법으로 이미 가입된 계정입니다.';
      case 'invalid-credential':
        return '유효하지 않은 인증 정보입니다.';
      case 'network-request-failed':
        return '네트워크 연결을 확인해주세요.';
      default:
        return '로그인 중 오류가 발생했습니다. ($code)';
    }
  }
}
