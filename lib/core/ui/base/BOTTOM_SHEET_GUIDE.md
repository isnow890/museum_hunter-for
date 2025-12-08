# Bottom Sheet 패턴 가이드

## ✅ 올바른 사용법

### 1. BaseBottomSheet 사용 (권장)

```dart
import '../../../core/ui/base/base_bottom_sheet.dart';

void showMyBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent, // BaseBottomSheet가 배경색 처리
    builder: (context) => BaseBottomSheet(
      title: '제목',
      showCloseButton: true,  // 닫기 버튼 표시
      titleAction: MyActionWidget(),  // 타이틀 옆 액션 위젯 (선택)
      padding: EdgeInsets.all(16),  // 커스텀 패딩 (선택)
      child: MyContent(),
    ),
  );
}
```

### 2. BaseBottomSheet 파라미터

| 파라미터 | 타입 | 기본값 | 설명 |
|---------|------|--------|------|
| `child` | Widget | required | 메인 컨텐츠 |
| `title` | String? | null | 제목 텍스트 |
| `titleAction` | Widget? | null | 제목 옆 액션 버튼/위젯 |
| `showCloseButton` | bool | false | X 닫기 버튼 표시 |
| `padding` | EdgeInsets? | null | 커스텀 패딩 |
| `constraints` | BoxConstraints? | null | 높이 제약 |
| `isDraggable` | bool | false | 드래그 가능 (DraggableScrollableSheet) |

### 3. 자동 제공되는 기능

- ✅ 드래그 핸들 (상단 회색 바)
- ✅ 둥근 모서리 (상단)
- ✅ 배경색 (theme.color.onSurface)
- ✅ 일관된 패딩
- ✅ SafeArea 처리

## 📚 실제 사용 예시

### 예시 1: 간단한 선택 시트

```dart
// calendar_bottom_sheet.dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (context) => BaseBottomSheet(
    child: Column(
      children: [
        ReservationCalendar(...),
        Button(text: '오늘', ...),
      ],
    ),
  ),
);
```

### 예시 2: 제목 + 닫기 버튼

```dart
BaseBottomSheet(
  title: '날짜 선택',
  showCloseButton: true,
  child: MyCalendar(),
)
```

### 예시 3: 제목 + 액션 버튼

```dart
// region_bottom_sheet.dart
BaseBottomSheet(
  title: '지역 선택',
  titleAction: RegionCurrentLocationButton(),  // 현재위치 버튼
  padding: EdgeInsets.zero,
  child: RegionDistrictSelectionPanel(...),
)
```

### 예시 4: 높이 제약

```dart
BaseBottomSheet(
  constraints: BoxConstraints(
    maxHeight: MediaQuery.of(context).size.height * 0.7,
    minHeight: MediaQuery.of(context).size.height * 0.7,
  ),
  child: MyContent(),
)
```

## ❌ 피해야 할 패턴

### 잘못된 예시 1: 직접 UI 구현

```dart
// ❌ 나쁜 예
Container(
  decoration: BoxDecoration(
    color: theme.color.onSurface,
    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  ),
  child: Column(
    children: [
      // 드래그 핸들 직접 구현
      Container(
        margin: EdgeInsets.only(top: 8, bottom: 8),
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: theme.color.disabledBackground,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      // ...
    ],
  ),
)
```

```dart
// ✅ 좋은 예
BaseBottomSheet(
  child: MyContent(),
)
```

### 잘못된 예시 2: showModalBottomSheet에서 배경/모양 직접 설정

```dart
// ❌ 나쁜 예
showModalBottomSheet(
  backgroundColor: theme.color.onSurface,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  ),
  builder: (context) => MyContent(),
)
```

```dart
// ✅ 좋은 예
showModalBottomSheet(
  backgroundColor: Colors.transparent,  // BaseBottomSheet가 처리
  builder: (context) => BaseBottomSheet(
    child: MyContent(),
  ),
)
```

## 🔄 마이그레이션 체크리스트

기존 Bottom Sheet를 BaseBottomSheet로 전환할 때:

- [ ] `import '../../../core/ui/base/base_bottom_sheet.dart';` 추가
- [ ] `showModalBottomSheet`의 `backgroundColor`를 `Colors.transparent`로 변경
- [ ] `shape` 파라미터 제거 (BaseBottomSheet가 처리)
- [ ] 직접 구현한 드래그 핸들 제거
- [ ] 직접 구현한 헤더를 `title`, `titleAction` 파라미터로 대체
- [ ] `Container` → `BaseBottomSheet`로 변경
- [ ] 기능 테스트

## 📊 현재 사용 현황

### ✅ BaseBottomSheet 사용 중 (7개)

1. `calendar_bottom_sheet.dart`
2. `korean_date_picker.dart`
3. `child_profile_section.dart`
4. `ai_analysis_dialogs.dart`
5. `price_filter_bottom_sheet.dart`
6. `time_slot_bottom_sheet.dart`
7. `region_bottom_sheet.dart` ← 최근 리팩토링 완료

### ⚠️ 직접 구현 (1개)

1. `reservation_calendar_sheet.dart` - 복잡한 로직으로 보류

## 🎯 리팩토링 성과

- **절감된 중복 코드**: ~30 lines/파일
- **일관성 향상**: 모든 Bottom Sheet가 동일한 UI/UX 제공
- **유지보수성**: 중앙 집중식 스타일 관리

