import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../common/widgets/basic_request_card_widget.dart';
import '../../../../core/constants/data.dart';
import '../../providers/visible_places_provider.dart';
import '../../providers/bottom_sheet_provider.dart';
import '../../../common/widgets/museum_finder_card.dart';
import '../../providers/selected_place_provider.dart';
import '../../../../gen/assets.gen.dart';

/// 지도 하단에 표시되는 장소 목록 바텀시트
/// 두 가지 상태(최소, 최대)를 갖고 드래그로 크기를 조절할 수 있음
class PlaceListBottomSheet extends ConsumerStatefulWidget {
  const PlaceListBottomSheet({super.key});

  @override
  ConsumerState<PlaceListBottomSheet> createState() =>
      _PlaceListBottomSheetState();
}

class _PlaceListBottomSheetState extends ConsumerState<PlaceListBottomSheet> {
  // 시트 크기 상수
  static const double _minSize = 0.10; // 최소 크기: 접었을 때 더 아래로 숨기기 위해 작게 설정
  static const double _maxSize = 0.8; // 완전히 펼쳐진 상태

  // 애니메이션 설정
  static const _animDuration = Duration(milliseconds: 150);
  static const _animCurve = Curves.fastOutSlowIn;
  static const _shortDelay = Duration(milliseconds: 50);

  // 컨트롤러
  late final DraggableScrollableController _controller;

  // 상태 변수
  bool _isExpanding = false; // 확장 중 여부
  bool _isShrinking = false; // 축소 중 여부
  // final double _lastExtent = 0.0; // 마지막 시트 크기 (사용하지 않음)
  double _dragStartY = 0; // 드래그 시작 Y 좌표
  bool _isDraggingDown = false; // 아래로 드래그 중 여부

  @override
  void initState() {
    super.initState();
    _controller = DraggableScrollableController();

    // 초기화 후 최소 크기로 설정
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _snapToMin();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 시트가 현재 최대 크기인지 확인
  bool get _isFullSize {
    if (!_controller.isAttached) return false;
    return _controller.size >= _maxSize - 0.1;
  }

  /// 현재 위치에서 가장 가까운 스냅 위치로 이동
  void _snapToNearestSize() {
    if (!mounted || !_controller.isAttached) return;

    // 간단하게 - 중간값 기준으로 최소/최대 결정
    const threshold = (_minSize + _maxSize) / 2;
    if (_controller.size > threshold) {
      _expandSheet();
    } else {
      _snapToMin();
    }
  }

  /// 시트를 최대 크기로 확장
  void _expandSheet() {
    if (!mounted || !_controller.isAttached) return;

    setState(() {
      _isExpanding = true;
      _isShrinking = false;
    });

    // 애니메이션으로 최대 크기로 확장
    _controller
        .animateTo(_maxSize, duration: _animDuration, curve: _animCurve)
        .then((_) {
          // 애니메이션 완료 후 상태 업데이트
          if (mounted) {
            setState(() {
              _isExpanding = false;
            });
          }
        });

    // 약간의 지연 후 최대 크기 유지 확인
    Future.delayed(_shortDelay, () {
      if (mounted && _controller.isAttached) {
        // 확실하게 최대 크기로 고정 (필요한 경우에만)
        if (_controller.size < _maxSize - 0.05) {
          _controller.jumpTo(_maxSize);
        }
      }
    });
  }

  /// 시트를 최소 크기로 축소
  void _snapToMin() {
    if (!mounted || !_controller.isAttached) return;

    setState(() {
      _isShrinking = true;
      _isExpanding = false;
    });

    _controller
        .animateTo(_minSize, duration: _animDuration, curve: _animCurve)
        .then((_) {
          if (mounted) {
            setState(() {
              _isShrinking = false;
            });
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final visiblePlacesState = ref.watch(visiblePlacesProvider);
    final isFullSize = _isFullSize;

    // bottomSheetProvider 상태를 watch로 읽고, 변경 시 애니메이션 실행
    final bottomSheetState = ref.watch(bottomSheetProvider);

    // 상태 변화에 따라 애니메이션 실행 (build 중에는 안전하게 실행됨)
    if (bottomSheetState.lastAction != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        switch (bottomSheetState.lastAction!) {
          case BottomSheetAction.minimize:
            if (!_isShrinking) _snapToMin();
            break;
          case BottomSheetAction.expand:
            if (!_isExpanding) _expandSheet();
            break;
        }

        // 액션 처리 후 상태 초기화 (중복 실행 방지)
        ref.read(bottomSheetProvider.notifier).clearAction();
      });
    }

    return _buildDraggableScrollableSheet(
      theme: theme,
      visiblePlacesState: visiblePlacesState,
      isFullSize: isFullSize,
    );
  }

  /// 드래그 가능한 스크롤 시트 구성
  Widget _buildDraggableScrollableSheet({
    required AppTheme theme,
    required VisiblePlacesState visiblePlacesState,
    required bool isFullSize,
  }) {
    return DraggableScrollableSheet(
      controller: _controller,
      initialChildSize: _minSize,
      minChildSize: _minSize,
      maxChildSize: _maxSize,
      snapSizes: const [_minSize, _maxSize],
      snap: true,
      snapAnimationDuration: _animDuration,
      builder: (context, sheetScrollController) {
        return _buildSheetContainer(
          theme: theme,
          sheetScrollController: sheetScrollController,
          visiblePlacesState: visiblePlacesState,
          isFullSize: isFullSize,
        );
      },
    );
  }

  /// 시트 컨테이너 위젯 구성
  Widget _buildSheetContainer({
    required AppTheme theme,
    required ScrollController sheetScrollController,
    required VisiblePlacesState visiblePlacesState,
    required bool isFullSize,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: theme.color.onSurface,
        borderRadius: BorderRadius.only(
          topLeft: theme.shape.lg.topLeft,
          topRight: theme.shape.lg.topRight,
        ),
        boxShadow: theme.deco.cardShadow,
      ),
      child: Column(
        children: [
          _buildDragHandle(theme),
          Expanded(
            child: Stack(
              children: [
                _buildListView(
                  isFullSize: isFullSize,
                  sheetScrollController: sheetScrollController,
                  visiblePlacesState: visiblePlacesState,
                ),
                if (!isFullSize) _buildExpandGestureOverlay(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 드래그 핸들 위젯 생성
  Widget _buildDragHandle(AppTheme theme) {
    return GestureDetector(
      onVerticalDragStart: (details) {
        _dragStartY = details.globalPosition.dy;
      },
      onVerticalDragUpdate: (details) {
        if (!_controller.isAttached) return;

        final currentY = details.globalPosition.dy;
        final deltaY = currentY - _dragStartY;
        _dragStartY = currentY;

        // 드래그 방향에 따라 상태 업데이트
        if (deltaY < 0) {
          // 위로 드래그하면 즉시 확장
          if (!_isFullSize && !_isExpanding) {
            _expandSheet();
            return;
          }
        } else if (deltaY > 0) {
          // 아래로 드래그하면 축소
          if (_isFullSize && !_isShrinking) {
            _snapToMin();
            return;
          }
        }
      },
      onVerticalDragEnd: (details) {
        if (!_controller.isAttached) return;

        // 스와이프 속도 감지
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! < -100) {
            // 위로 빠르게 스와이프
            _expandSheet();
            return;
          } else if (details.primaryVelocity! > 100) {
            // 아래로 빠르게 스와이프
            _snapToMin();
            return;
          }
        }

        // 가장 가까운 크기로 스냅
        _snapToNearestSize();
      },
      onTap: () {
        if (!_isFullSize) {
          _expandSheet();
        } else {
          _snapToMin();
        }
      },
      child: Column(
        children: [
          Container(
            height: 28,
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: theme.spacing.xSmall),
            color: Colors.transparent,
            child: Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.color.disabledBackground,
                  borderRadius: theme.shape.sm,
                ),
              ),
            ),
          ),
          // 필터 바는 이제 지도 오버레이로 이동됨
          // _buildFilterBar(theme, selectedFilters),
        ],
      ),
    );
  }

  /// 리스트뷰 위젯 생성
  Widget _buildListView({
    required bool isFullSize,
    required ScrollController sheetScrollController,
    required VisiblePlacesState visiblePlacesState,
  }) {
    return GestureDetector(
      // 드래그 시작 좌표 저장
      onVerticalDragStart: (details) {
        if (!isFullSize) return;

        // 스크롤 위치가 맨 위인지 체크
        if (sheetScrollController.positions.isNotEmpty &&
            sheetScrollController.position.pixels <= 0) {
          _dragStartY = details.globalPosition.dy;
          _isDraggingDown = false;
        }
      },
      // 드래그 방향 감지
      onVerticalDragUpdate: (details) {
        if (!isFullSize) {
          // 축소된 상태에서 위로 드래그하면 확장
          if (details.primaryDelta! < -5 && !_isExpanding) {
            _expandSheet();
          }
          return;
        }

        // 스크롤 위치가 맨 위이고 아래로 드래그하는 경우
        if (sheetScrollController.positions.isNotEmpty &&
            sheetScrollController.position.pixels <= 0) {
          final currentY = details.globalPosition.dy;
          final deltaY = currentY - _dragStartY;

          // 아래로 드래그할 때 축소
          if (deltaY > 20 && !_isDraggingDown && !_isShrinking) {
            _isDraggingDown = true;
            _snapToMin();
          }
        }
      },
      // 탭으로 확장
      onTap: () {
        if (!isFullSize && !_isExpanding) {
          _expandSheet();
        }
      },
      behavior: HitTestBehavior.translucent,
      child: _buildListContent(
        isFullSize: isFullSize,
        sheetScrollController: sheetScrollController,
        visiblePlacesState: visiblePlacesState,
      ),
    );
  }

  /// 리스트 내용 위젯 생성
  Widget _buildListContent({
    required bool isFullSize,
    required ScrollController sheetScrollController,
    required VisiblePlacesState visiblePlacesState,
  }) {
    final theme = ref.watch(themeServiceProvider);
    // 디버깅을 위한 로그 추가
    print('=== Places Debug Info ===');
    print('Total places in view: ${visiblePlacesState.placesInView.length}');
    print('Selected filters: ${visiblePlacesState.selectedFilters}');
    print('Visible region: ${visiblePlacesState.visibleRegion}');

    // 지도 가시영역 + 카테고리 필터가 적용된 목록 사용 (도서관 제외)
    final filteredPlaces = visiblePlacesState.placesInView
        .where((place) => place.placeType != 7) // 도서관(placeType 7) 제외
        .toList();

    // 디버깅을 위한 선택된 필터 확인
    final hasAnyFilterSelected = visiblePlacesState.selectedFilters.values.any(
      (selected) => selected,
    );
    if (!hasAnyFilterSelected) {
      print('No filters selected, showing all places');
    } else {
      print(
        'Filters selected: ${visiblePlacesState.selectedFilters.entries.where((e) => e.value).map((e) => e.key).toList()}',
      );
    }

    print('Filtered places count: ${filteredPlaces.length}');
    print('=======================');

    // 표시할 장소가 없는 경우
    if (filteredPlaces.isEmpty) {
      return ListView(
        controller: sheetScrollController,
        physics: isFullSize
            ? const AlwaysScrollableScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: theme.spacing.large),
            child: BasicRequestCardWidget(
              imageAssetPath: Assets.images.states.notFound.path,
              title: '찾고 있는 곳이 없으신가요?',
              subtitle: '장소 추가를 요청해보세요!',
              urlToGo: REQUEST_ADD_NEW_PLACE_URL,
              buttonText: '장소 추가 요청하기',
            ),
          ),
        ],
      );
    }

    // 장소 목록이 있는 경우
    return ListView.builder(
      physics: isFullSize
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      controller: sheetScrollController,
      itemCount: filteredPlaces.length + 1,
      itemBuilder: (context, index) {
        // 마지막 항목은 장소 추가 요청 위젯
        if (index == filteredPlaces.length) {
          return Column(
            children: [
              // SizedBox(height: theme.spacing.medium),
              AppCard(
                type: AppCardType.primary,
                child: BasicRequestCardWidget(
                  imageAssetPath: Assets.images.states.notFound.path,
                  title: '찾고 있는 곳이 없으신가요?',
                  subtitle: '장소 추가를 요청해보세요!',
                  urlToGo: REQUEST_ADD_NEW_PLACE_URL,
                  buttonText: '장소 추가 요청하기',
                ),
              ),
              SizedBox(height: theme.spacing.large),
            ],
          );
        }

        // 장소 카드 표시
        final place = filteredPlaces[index];
        print('Building card for place: ${place.placeName}');
        return Column(
          children: [
            MuseumFinderCard(
              imageUrl: place.imageUrl ?? '',
              placeName: place.placeName,
              shortAddress: place.shortAddress,
              distance: place.distance?.toString() ?? '거리 정보 없음',
              placeType: place.placeType,
              isForFree: place.isForFree,
              placeNo: place.placeNo,
              oneWord: place.aiAnalysis?.oneWord ?? '',
              isFavorite: place.isFavorite,
              aiAnalysis: place.aiAnalysis,
              recommendationScores: place.recommendationScores,
              isReservationRequired: place.isReservationRequired,
              isVisited: place.isVisited,
              onTap: () async {
                // 장소 선택하여 지도 카메라 이동
                ref.read(selectedPlaceProvider.notifier).selectPlace(place);
              },
            ),
          ],
        );
      },
    );
  }

  /// 확장 제스처 오버레이 위젯 생성
  Widget _buildExpandGestureOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () {
          if (!_isExpanding) {
            _expandSheet();
          }
        },
        onVerticalDragUpdate: (details) {
          if (details.primaryDelta! < -5 && !_isExpanding) {
            _expandSheet();
          }
        },
        behavior: HitTestBehavior.translucent,
      ),
    );
  }
}
