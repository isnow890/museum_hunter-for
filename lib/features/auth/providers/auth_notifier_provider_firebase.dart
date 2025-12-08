part of 'auth_notifier_provider.dart';

extension AuthNotifierFirebaseX on AuthNotifier {
  Future<bool> _checkCurrentFirebaseUser() async {
    try {
      final currentUser = _firebaseAuthService.currentUser;
      if (currentUser != null) {
        final idToken = await _firebaseAuthService.getIdToken();
        return idToken != null && idToken.isNotEmpty;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> _checkFirebaseAuthValidity() async {
    try {
      final currentUser = _firebaseAuthService.currentUser;
      if (currentUser == null) return false;

      final idToken = await _firebaseAuthService.getIdToken(forceRefresh: true);
      return idToken != null && idToken.isNotEmpty;
    } catch (e, st) {
      debugPrint('Firebase Auth validity check failed: $e\n$st');
      return false;
    }
  }

  void _onFirebaseAuthStateChanged() {
    _authStateSubscription?.cancel();

    _authStateSubscription = _firebaseAuthService.authStateChanges.listen((
      user,
    ) async {
      if (user != null) {
        if (_isProcessingLogin || _lastProcessedUid == user.uid) return;

        _isProcessingLogin = true;
        state = const AsyncValue.loading();

        try {
          final idToken = await _firebaseAuthService.getIdToken();
          if (idToken != null && idToken.isNotEmpty) {
            await _firebaseLogin(user: user);
            _lastProcessedUid = user.uid;
            state = const AsyncValue.data(true);
          } else {
            state = const AsyncValue.data(false);
          }
        } catch (e) {
          state = AsyncValue.error(e, StackTrace.current);
        } finally {
          _isProcessingLogin = false;
        }
      } else {
        _lastProcessedUid = null;
        _isProcessingLogin = false;
        final hasGlobal = ref.read(globalNotifierProvider) != null;
        state = AsyncValue.data(hasGlobal);
      }
    });
  }

  Future<void> checkAuthState() async {
    state = const AsyncValue.loading();
    try {
      final currentUser = _firebaseAuthService.currentUser;

      if (currentUser != null) {
        try {
          final idToken = await _firebaseAuthService.getIdToken(
            forceRefresh: true,
          );
          if (idToken != null && idToken.isNotEmpty) {
            state = const AsyncValue.data(true);
          } else {
            await signOut();
            state = const AsyncValue.data(false);
          }
        } catch (e) {
          await signOut();
          state = const AsyncValue.data(false);
        }
      } else {
        final hasGlobal = ref.read(globalNotifierProvider) != null;
        state = AsyncValue.data(hasGlobal);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      await _firebaseAuthService.signInWithGoogle();
      showToast('구글로 로그인하였습니다');

      // signInWithGoogle() 성공 후에는 이미 globalNotifierProvider와 childProfileNotifier가 설정되어 있음
      // (socialLogin 응답에 children 포함)
    } catch (e) {
      debugPrint('❌ [Auth] Google 로그인 실패: $e');
      if (e is AppException) {
        showToast(e.message);
      } else {
        showToast('구글 로그인 중 오류가 발생했습니다');
      }
      rethrow;
    }
  }

  Future<void> signInWithApple() async {
    try {
      await _firebaseAuthService.signInWithApple();
      showToast('Apple로 로그인하였습니다');

      // signInWithApple() 성공 후에는 이미 globalNotifierProvider와 childProfileNotifier가 설정되어 있음
      // (socialLogin 응답에 children 포함)
    } catch (e) {
      debugPrint('❌ [Auth] Apple 로그인 실패: $e');
      if (e is AppException) {
        showToast(e.message);
      } else {
        showToast('Apple 로그인 중 오류가 발생했습니다');
      }
      rethrow;
    }
  }

  Future<void> signInForReview() async {
    try {
      await _firebaseAuthService.signInWithEmailAndPassword(
        email: 'testme@hotmail.com',
        password: 'hahaha',
      );
      showToast('심사용 계정으로 로그인이 완료되었습니다');
      state = const AsyncValue.data(true);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    debugPrint('🚨 [AUTH] signOut() method called!');
    try {
      _lastProcessedUid = null;
      _isProcessingLogin = false;

      // 1. 인증/프로필 관련 초기화
      ref.read(globalNotifierProvider.notifier).clearUser();
      ref.read(childProfileNotifierProvider.notifier).reset();

      // 2. 사용자 데이터 초기화
      // 방문 기록 초기화
      try {
        ref.read(visitedPlacesProvider.notifier).reset();
      } catch (_) {}

      // 즐겨찾기 초기화
      try {
        ref.read(favoriteListProvider.notifier).clear();
      } catch (_) {}

      // 검색 기록 초기화
      try {
        ref.read(searchHistoryProvider.notifier).clearSearchHistory();
      } catch (_) {}

      // 3. 추천 시스템 초기화
      try {
        ref.invalidate(dashboardRecommendationProvider);
      } catch (_) {}

      // 4. 알림 설정 초기화
      try {
        ref.read(notificationSettingsNotifierProvider.notifier).reset();
      } catch (_) {}

      // 5. 앱 상태 초기화
      try {
        ref.read(splashCompletedProvider.notifier).reset();
      } catch (_) {}

      state = const AsyncValue.data(false);

      final app_auth.AuthService appAuth = app_auth.AuthService(ref);
      await appAuth.signOut();
    } catch (e) {
      _lastProcessedUid = null;
      _isProcessingLogin = false;
      state = const AsyncValue.data(false);
    }
  }

  Future<bool> _firebaseLogin({required firebase_auth.User user}) async {
    if (_isProcessingLogin && _lastProcessedUid == user.uid) {
      return true;
    }

    final _user = await _createCreateUserRequestFromFirebaseUser(user);
    state = const AsyncValue.loading();
    final repo = ref.read(authRepositoryProvider);

    try {
      final response = await repo.socialLogin(model: _user);
      if (!response.isSuccess || response.data == null) {
        throw AppException(response.message ?? 'Firebase 소셜 로그인 실패');
      }

      // 🔄 순서 중요: 이전 계정 자녀 정보 제거 후 새 계정 자녀 정보 주입 → User 설정 (Router redirect 트리거)
      await _finalizeLogin(
        user: response.data!.user,
        children: response.data!.children,
        provider: 'Firebase',
      );

      state = const AsyncValue.data(true);
      return true;
    } catch (e) {
      final isTypeError =
          (e is TypeError &&
              e.toString().contains(
                'List<dynamic>" is not a subtype of type \'Map<String, dynamic>',
              )) ||
          e.toString().contains(
            'List<dynamic>" is not a subtype of type \'Map<String, dynamic>',
          );

      if (isTypeError) {
        final provider = _getProviderFromFirebaseUser(user);
        final tempUser = User(
          uid: user.uid,
          nickname:
              user.displayName ??
              (user.email?.isNotEmpty == true
                  ? user.email!.split('@')[0]
                  : '${provider.toUpperCase()} 사용자'),
          email: user.email ?? '',
          imageUrl: user.photoURL ?? '',
          provider: provider,
        );

        // 🔄 TypeError 처리: children 정보는 비어있음 (fallback)
        await _finalizeLogin(
          user: tempUser,
          children: [],
          provider: 'Firebase(Fallback)',
        );

        state = const AsyncValue.data(true);
        return true;
      }

      final isReviewEmail = (user.email?.toLowerCase() == 'testme@hotmail.com');
      if (isReviewEmail) {
        final tempUser = User(
          uid: user.uid,
          nickname: '심사용 계정',
          email: user.email ?? 'testme@hotmail.com',
          imageUrl: user.photoURL ?? '',
          provider: _getProviderFromFirebaseUser(user),
        );

        await _finalizeLogin(
          user: tempUser,
          children: [],
          provider: 'Firebase(Review)',
        );

        state = const AsyncValue.data(true);
        return true;
      }

      if (e is AppException) rethrow;
      throw AppException('소셜 로그인 처리 중 오류가 발생하였어요.잠시 후 다시 시도해주세요.', error: e);
    }
  }

  Future<bool> deleteUser() async {
    debugPrint('🚨 [AUTH] deleteUser() method called!');
    state = const AsyncValue.loading();
    final repo = ref.read(authRepositoryProvider);
    final global = ref.read(globalNotifierProvider.notifier).user;

    if (global == null) {
      throw const AppException('사용자 정보를 찾을 수 없습니다.');
    }

    if (global.email.toLowerCase() == 'testme@hotmail.com' ||
        global.nickname == '심사용 계정') {
      state = const AsyncValue.data(true);
      showToast('심사용 계정은 삭제할 수 없습니다');
      return false;
    }

    try {
      final currentUser = _firebaseAuthService.currentUser;
      if (currentUser != null) {
        try {
          await currentUser.delete();
        } catch (_) {}
      }
    } catch (_) {}

    try {
      final response = await repo.deleteUser(uid: global.uid);
      if (!response.isSuccess) {
        throw AppException(response.message ?? '계정 삭제 중 오류가 발생했습니다.');
      }

      await signOut();
      state = const AsyncValue.data(false);
      showToast('계정이 안전하게 삭제되었습니다');
      return true;
    } catch (e) {
      showToast('계정 삭제 중 오류가 발생했습니다');
      state = const AsyncValue.data(true);
      throw AppException('계정 삭제 중 오류 발생', error: e);
    }
  }

  Future<bool> updateUser({required UpdateUserRequest model}) async {
    state = const AsyncValue.loading();
    final repo = ref.read(authRepositoryProvider);
    final global = ref.read(globalNotifierProvider.notifier).user;

    if (global == null) {
      state = const AsyncValue.data(false);
      throw const AppException('사용자 정보를 찾을 수 없습니다.');
    }

    try {
      debugPrint('🔄 [Auth] updateUser 요청 시작');
      debugPrint('   - UID: ${global.uid}');
      debugPrint('   - Request Model: ${model.toJson()}');

      final response = await repo.updateUser(model: model, uid: global.uid);

      debugPrint('📥 [Auth] updateUser 응답 받음');
      debugPrint('   - isSuccess: ${response.isSuccess}');
      debugPrint('   - message: ${response.message}');
      debugPrint('   - data: ${response.data}');

      if (!response.isSuccess) {
        throw AppException(response.message ?? '유저 정보 업데이트 중 오류가 발생했습니다');
      }

      final refreshed = await repo.getUser(uid: global.uid);
      if (refreshed.isSuccess && refreshed.data != null) {
        ref.read(globalNotifierProvider.notifier).setUser(refreshed.data!);
        debugPrint('✅ [Auth] 사용자 정보 갱신 완료');
      }
      state = const AsyncValue.data(true);
      return true;
    } catch (e) {
      debugPrint('❌ [Auth] updateUser 실패: $e');
      state = const AsyncValue.data(false);
      throw AppException('유저 정보 업데이트 중 오류 발생', error: e);
    }
  }

  Future<CreateUserRequest> _createCreateUserRequestFromFirebaseUser(
    firebase_auth.User user,
  ) async {
    final provider = _getProviderFromFirebaseUser(user);
    final email = user.email ?? '';
    final isReviewEmail = email.toLowerCase() == 'testme@hotmail.com';

    double? latitude;
    double? longitude;
    try {
      final locationState = await ref.read(myLocationNotifierProvider.future);
      if (locationState.isLocationReady) {
        latitude = locationState.position.latitude;
        longitude = locationState.position.longitude;
        debugPrint('✅ Firebase 로그인 위치 정보 확보: 위도 $latitude, 경도 $longitude');
      }
    } catch (e) {
      debugPrint('⚠️ Firebase 로그인 중 위치 정보 가져오기 실패: $e');
    }

    return CreateUserRequest(
      uid: user.uid,
      nickname: isReviewEmail
          ? '심사용 계정'
          : (user.displayName ??
                (email.isNotEmpty ? email.split('@')[0] : 'Museum Hunter')),
      email: email,
      imageUrl: user.photoURL ?? '',
      provider: provider,
      latitude: latitude,
      longitude: longitude,
      deviceToken: PushNotificationHandler.fcmToken,
      reservationAlerts: true,
      promotionAlerts: false,
      recommendationAlerts: true,
      noticeAlerts: true,
    );
  }

  String _getProviderFromFirebaseUser(firebase_auth.User user) {
    if (user.providerData.isNotEmpty) {
      final providerId = user.providerData.first.providerId;
      switch (providerId) {
        case 'google.com':
          return 'google';
        case 'apple.com':
          return 'apple';
        case 'password':
          if (user.email?.contains('@kakao.museumhunter.local') == true) {
            return 'kakao';
          }
          return 'email';
        default:
          return providerId;
      }
    }
    return 'firebase';
  }
}
