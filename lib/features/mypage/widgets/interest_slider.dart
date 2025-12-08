import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';

/// 관심사별 점수 조절 슬라이더 컴포넌트
class InterestSlider extends ConsumerWidget {
  /// 관심사 카테고리 키 (예: 'dinosaur', 'space')
  final String category;
  
  /// 화면에 표시할 관심사 이름 (예: '공룡/화석', '우주/천문')
  final String displayName;
  
  /// 관심사를 나타내는 아이콘 경로
  final String? imagePath;
  
  /// 현재 관심사 점수 (0.0 ~ 10.0)
  final double value;
  
  /// 점수 변경 콜백
  final ValueChanged<double> onChanged;
  
  const InterestSlider({
    super.key,
    required this.category,
    required this.displayName,
    this.imagePath,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.medium,
        vertical: theme.spacing.small,
      ),
      margin: EdgeInsets.only(bottom: theme.spacing.small),
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.color.borderColor.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // 상단: 아이콘, 이름, 점수 레이블
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.color.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: imagePath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.asset(
                          imagePath!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.help_outline,
                              size: 16,
                              color: theme.color.textSecondary,
                            );
                          },
                        ),
                      )
                    : Icon(
                        Icons.star,
                        color: theme.color.primary,
                        size: 20,
                      ),
              ),
              SizedBox(width: theme.spacing.medium),
              Expanded(
                child: Text(
                  displayName,
                  style: theme.typo.body1.copyWith(
                    color: theme.color.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: theme.spacing.small,
                  vertical: theme.spacing.extraSmall,
                ),
                decoration: BoxDecoration(
                  color: theme.color.hintBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getScoreLabel(value),
                  style: theme.typo.body2.copyWith(
                    color: theme.color.textSecondary,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: theme.spacing.small),
          
          // 하단: 배터리 스타일 커스텀 슬라이더
          _BatteryStyleSlider(
            value: value,
            onChanged: onChanged,
            theme: theme,
          ),
          
          // 점수 눈금 표시
          Padding(
            padding: EdgeInsets.symmetric(horizontal: theme.spacing.extraSmall),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '없음',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.textTertiary,
                    fontSize: 10,
                  ),
                ),
                Text(
                  '보통',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.textTertiary,
                    fontSize: 10,
                  ),
                ),
                Text(
                  '매우많음',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.textTertiary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  /// 점수에 따른 레이블 텍스트 반환
  String _getScoreLabel(double value) {
    if (value == 0) return '없음';
    if (value <= 2) return '조금';
    if (value <= 4) return '보통';  
    if (value <= 7) return '많음';
    if (value <= 9) return '매우많음';
    return '최고';
  }
}

/// 관심사 정보를 담는 데이터 클래스
class InterestInfo {
  final String category;
  final String displayName;
  final IconData icon;
  
  const InterestInfo({
    required this.category,
    required this.displayName,
    required this.icon,
  });
}

/// 9개 관심사 정보 상수
class InterestConstants {
  static const List<InterestInfo> allInterests = [
    InterestInfo(
      category: 'dinosaur',
      displayName: '공룡/화석',
      icon: Icons.psychology_outlined, // 공룡 대신 과학적 관심을 나타내는 아이콘
    ),
    InterestInfo(
      category: 'space',
      displayName: '우주/천문',
      icon: Icons.rocket_launch_outlined,
    ),
    InterestInfo(
      category: 'animals',
      displayName: '동물/동물원',
      icon: Icons.pets_outlined,
    ),
    InterestInfo(
      category: 'marine',
      displayName: '바다/수족관',
      icon: Icons.waves_outlined,
    ),
    InterestInfo(
      category: 'art',
      displayName: '미술/전시',
      icon: Icons.palette_outlined,
    ),
    InterestInfo(
      category: 'crafts',
      displayName: '만들기/공예',
      icon: Icons.handyman_outlined,
    ),
    InterestInfo(
      category: 'history',
      displayName: '역사/문화재',
      icon: Icons.account_balance_outlined,
    ),
    InterestInfo(
      category: 'science',
      displayName: '실험/과학',
      icon: Icons.science_outlined,
    ),
    InterestInfo(
      category: 'sports',
      displayName: '운동/체험활동',
      icon: Icons.sports_soccer_outlined,
    ),
  ];
  
  /// 카테고리로 관심사 정보 찾기
  static InterestInfo? findByCategory(String category) {
    return allInterests.firstWhere(
      (interest) => interest.category == category,
    );
  }
}

/// 배터리 스타일 슬라이더 위젯
class _BatteryStyleSlider extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final AppTheme theme;
  
  const _BatteryStyleSlider({
    required this.value,
    required this.onChanged,
    required this.theme,
  });
  
  @override
  State<_BatteryStyleSlider> createState() => _BatteryStyleSliderState();
}

class _BatteryStyleSliderState extends State<_BatteryStyleSlider> 
    with TickerProviderStateMixin {
  late AnimationController _fillController;
  late Animation<double> _fillAnimation;
  double _dragValue = 0.0;
  bool _isDragging = false;
  
  @override
  void initState() {
    super.initState();
    _dragValue = widget.value;
    
    // 채워지는 애니메이션 컨트롤러
    _fillController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _fillAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fillController,
      curve: Curves.easeInOut,
    ));
    
    // 초기 애니메이션 실행
    _fillController.animateTo(widget.value / 10.0);
  }
  
  @override
  void didUpdateWidget(_BatteryStyleSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_isDragging) {
      _dragValue = widget.value;
      _fillController.animateTo(widget.value / 10.0);
    }
  }
  
  @override
  void dispose() {
    _fillController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) {
        _isDragging = true;
      },
      onPanUpdate: (details) {
        final RenderBox box = context.findRenderObject() as RenderBox;
        final double localX = details.localPosition.dx;
        final double width = box.size.width;
        
        // 0.0 ~ 10.0 범위로 계산
        double newValue = (localX / width) * 10.0;
        newValue = newValue.clamp(0.0, 10.0);
        
        // 0.5 단위로 반올림
        newValue = (newValue * 2).round() / 2.0;
        
        if (newValue != _dragValue) {
          setState(() {
            _dragValue = newValue;
          });
          
          _fillController.animateTo(_dragValue / 10.0);
          widget.onChanged(_dragValue);
        }
      },
      onPanEnd: (details) {
        _isDragging = false;
      },
      child: Container(
        height: 50,
        width: double.infinity,
        margin: EdgeInsets.symmetric(vertical: widget.theme.spacing.small),
        child: AnimatedBuilder(
          animation: _fillAnimation,
          builder: (context, child) {
            return CustomPaint(
              size: Size.infinite,
              painter: _BatterySliderPainter(
                fillRatio: _fillAnimation.value,
                value: _dragValue,
                theme: widget.theme,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 배터리 스타일 슬라이더 페인터
class _BatterySliderPainter extends CustomPainter {
  final double fillRatio;
  final double value;
  final AppTheme theme;
  
  _BatterySliderPainter({
    required this.fillRatio,
    required this.value,
    required this.theme,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    final Paint backgroundPaint = Paint()
      ..color = theme.color.hintBackground
      ..style = PaintingStyle.fill;
    
    final Paint fillPaint = Paint()
      ..style = PaintingStyle.fill;
    
    // 배터리 외곽 (둥근 사각형)
    final RRect batteryRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(25), // 둥근 모서리
    );
    
    // 배경 그리기
    canvas.drawRRect(batteryRect, backgroundPaint);
    
    // 채워지는 부분의 색상 결정 (관심도에 따라 - 추천 점수 구조와 동일)
    Color fillColor;
    if (value == 0) {
      fillColor = theme.color.textTertiary; // 없음: 회색
    } else if (value <= 3) {
      fillColor = Colors.orange; // 조금: 주황색/경고색
    } else if (value <= 6) {
      fillColor = Colors.blue; // 보통: 파란색  
    } else {
      fillColor = theme.color.primary; // 많음/최고: 메인 색상 (보통 초록색)
    }
    
    fillPaint.color = fillColor;
    
    // 채워지는 부분 계산 (양쪽에 4px 여백)
    const double margin = 4.0;
    final double fillWidth = (size.width - margin * 2) * fillRatio;
    
    if (fillWidth > 0) {
      final RRect fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          margin, 
          margin, 
          fillWidth, 
          size.height - margin * 2
        ),
        const Radius.circular(21), // 배경보다 약간 작은 반지름
      );
      
      canvas.drawRRect(fillRect, fillPaint);
    }
    
    // 중앙 텍스트 그리기
    final String text = _getScoreText(value);
    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: fillRatio > 0.5 ? theme.color.onPrimary : theme.color.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    
    // 텍스트를 중앙에 위치
    final Offset textOffset = Offset(
      (size.width - textPainter.width) / 2,
      (size.height - textPainter.height) / 2,
    );
    
    textPainter.paint(canvas, textOffset);
  }
  
  String _getScoreText(double value) {
    if (value == 0) return '없음';
    if (value <= 2) return '조금';
    if (value <= 4) return '보통';
    if (value <= 7) return '많음';
    if (value <= 9) return '매우많음';
    return '최고';
  }
  
  @override
  bool shouldRepaint(covariant _BatterySliderPainter oldDelegate) {
    return oldDelegate.fillRatio != fillRatio || 
           oldDelegate.value != value;
  }
}