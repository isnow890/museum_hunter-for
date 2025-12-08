# Museum Hunter

박물관사냥꾼 - 아이들을 위한 맞춤형 문화시설 추천 애플리케이션

## 개요

Museum Hunter는 아이들의 나이, 성별, 관심사를 기반으로 개인화된 문화시설을 추천하는 Flutter 애플리케이션입니다. AI 기반 분석을 통해 자녀에게 가장 적합한 박물관, 미술관, 과학관 등을 추천해 드립니다.

## 주요 기능

- 🎯 **개인화 추천**: 아이 프로필 기반 맞춤형 문화시설 추천
- 🤖 **AI 분석**: Google Gemini를 활용한 성향 및 학습 스타일 분석
- 📍 **지도 기능**: 주변 문화시설 위치 확인 및 내비게이션
- ⭐ **즐겨찾기**: 관심 있는 장소 저장 및 관리
- 📚 **방문 기록**: 방문한 장소 기록 및 관리
- 🔔 **알림**: 맞춤형 문화시설 정보 알림

## 기술 스택

- **Frontend**: Flutter, Dart
- **상태 관리**: Riverpod
- **라우팅**: GoRouter
- **UI**: Material Design 3, Design Token System
- **API 통신**: Dio, Retrofit
- **인증**: Firebase Authentication (Google, Apple, Kakao)
- **데이터베이스**: Supabase
- **AI**: Google Gemini API
- **지도**: Google Maps
- **푸시 알림**: Firebase Cloud Messaging

## 설치 및 실행

### 사전 요구사항

- Flutter SDK (>=3.0.0)
- Dart SDK (>=2.17.0)
- Android Studio / Xcode
- Firebase 프로젝트
- Supabase 프로젝트

### 설정 방법

1. **리포지토리 클론**
   ```bash
   git clone https://github.com/your-username/museum-hunter.git
   cd museum-hunter
   ```

2. **의존성 설치**
   ```bash
   flutter pub get
   ```

3. **환경 설정**

   `assets/config/.env.example` 파일을 참고하여 `assets/config/.env` 파일을 생성하세요:

   ```bash
   cp assets/config/.env.example assets/config/.env
   ```

   `.env` 파일에 다음 키들을 설정하세요:
   ```
   NAVER_CLIENT_ID=your_naver_client_id_here
   NAVER_CLIENT_SECRET=your_naver_client_secret_here
   NAVER_MAP_SDK_KEY=your_naver_map_sdk_key_here
   SUPABASE_URL=your_supabase_url_here
   SUPABASE_ANON_KEY=your_supabase_anon_key_here
   ANDROID_IP=https://your-api-endpoint.com/museum
   IOS_IP=https://your-api-endpoint.com/museum
   ```

4. **Firebase 설정**

   Firebase 프로젝트에서 다음 파일들을 다운로드하세요:

   - Android: `android/app/google-services.json` (google-services.json.example 참고)
   - iOS: `ios/Runner/GoogleService-Info.plist` (GoogleService-Info.plist.example 참고)

5. **Android 설정**

   `android/app/build.gradle`에서 필요한 설정들을 확인하고 자신의 키로 교체하세요:
   - AdMob 앱 ID
   - Google Maps API 키
   - Kakao 네이티브 앱 키

6. **iOS 설정**

   Xcode에서 프로젝트를 열고 Bundle ID를 자신의 앱 ID로 변경하세요.

7. **코드 생성**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

8. **앱 실행**
   ```bash
   flutter run
   ```

## API 키 및 서비스 설정

### 필수 API 키

1. **Naver API**
   - 네이버 개발자 센터에서 애플리케이션 등록
   - Client ID, Client Secret, Maps SDK Key 발급

2. **Google Firebase**
   - Firebase 프로젝트 생성
   - Authentication, Firestore, Storage, Messaging 활성화
   - Android/iOS 앱 등록 및 설정 파일 다운로드

3. **Google Maps API**
   - Google Cloud Console에서 Maps SDK for Android/iOS 활성화
   - API 키 발급

4. **Google Gemini API**
   - Gemini API 키 발급 (Firebase Remote Config에 설정)

5. **Kakao Developers**
   - 카카오 로그인 앱 등록
   - 네이티브 앱 키 발급

### 권장 설정

- Google Analytics 활성화 (사용자 행동 분석)
- Firebase Crashlytics 활성화 (오류 보고)
- Firebase Remote Config 활성화 (동적 설정)

## 프로젝트 구조

```
lib/
├── core/                      # 공통 기능 및 인프라
│   ├── auth/                  # 인증 서비스
│   ├── constants/             # 상수 정의
│   ├── dio/                   # HTTP 클라이언트
│   ├── theme/                 # 디자인 토큰 시스템
│   └── utils/                 # 유틸리티 함수
├── features/                  # 기능별 모듈
│   ├── auth/                  # 로그인/회원가입
│   ├── home/                  # 메인 대시보드
│   ├── curation/              # AI 기반 추천
│   ├── map/                   # 지도 기능
│   └── mypage/                # 마이페이지
└── main.dart                  # 앱 진입점
```

## 개발 가이드

### 코드 스타일

- `flutter analyze` 실행으로 린트 검사
- Design Token System을 통한 일관된 UI/UX
- Riverpod Provider를 통한 상태 관리
- Freezed를 통한 불변 데이터 모델

### 테스트

```bash
# 단위 테스트
flutter test

# 통합 테스트
flutter test integration_test

# 테스트 커버리지
flutter test --coverage
```

### 빌드

```bash
# Android APK
flutter build apk

# Android App Bundle
flutter build appbundle

# iOS
flutter build ios
```

## 라이선스

이 프로젝트는 MIT 라이선스 하에 제공됩니다.

## 기여

버그 리포트나 기능 요청은 Issues를 통해 제출해 주세요. Pull Request는 환영합니다.

## 문의

프로젝트에 대한 문의사항은 이슈 트래커를 통해 남겨주세요.

---

**참고**: 이 리포지토리는 공개용입니다. 실제 앱 배포 시에는 자신의 API 키와 서비스 설정을 반드시 사용하세요.