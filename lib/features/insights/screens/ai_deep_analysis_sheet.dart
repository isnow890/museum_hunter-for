import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown_widget/markdown_widget.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/services/rate_limit/cooldown_manager.dart';
import '../../places/providers/one_place_info_provider.dart';
import '../providers/ai_analysis_provider.dart';
import '../providers/deep_analysis_provider.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../../core/ui/buttons/buttons.dart';
import '../../mypage/providers/child_profile_provider.dart';
import '../../mypage/models/child_profile.dart';
import '../../common/widgets/async_value_widget.dart';
import '../models/ai_analysis.dart';
import '../../../../gen/assets.gen.dart';

// 육아 팁 리스트
const List<String> _parentingTips = [
  '아이의 작은 성공을 함께 축하해 주세요 🎉',
  '호기심을 격려하면 평생 배움을 사랑하게 됩니다 📚',
  '실패는 배움의 기회입니다. 과정을 칭찬해 주세요 ⭐',
  '규칙적인 일상은 아이에게 안정감을 줍니다 ⏰',
  '질문에 함께 답을 찾아가는 시간이 중요해요 🤔',
  '아이의 감정을 인정하고 공감해 주세요 💙',
  '매일 15분, 온전히 아이와만 보내는 시간을 가져보세요 ⏱️',
  '책은 아이의 상상력을 키우는 가장 좋은 친구예요 📖',
  '야외 활동은 창의력과 건강을 동시에 키워줍니다 🌳',
  '아이의 말을 끝까지 들어주는 것이 소통의 시작이에요 👂',
  '완벽한 부모는 없습니다. 최선을 다하는 것으로 충분해요 💪',
  '작은 칭찬이 아이의 자존감을 높입니다 🌟',
  '실수를 통해 배우는 것을 두려워하지 마세요 🎈',
  '가족만의 특별한 추억을 만들어 주세요 📸',
  '아이의 관심사를 존중하고 함께 탐구해 보세요 🔍',
  '긍정적인 말은 아이의 미래를 밝게 합니다 ☀️',
  '충분한 수면은 성장의 핵심입니다 😴',
  '창의적인 놀이 시간이 학습보다 중요할 수 있어요 🎨',
  '부모의 휴식도 중요합니다. 스스로를 돌보세요 🧘',
  '사랑한다는 말을 자주 해주세요. 백 번 들어도 좋습니다 ❤️',
];

Future<void> openDeepAnalysisBottomSheet(
  BuildContext context,
  int placeNo,
) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => AiDeepAnalysisSheet(placeNo: placeNo),
  );
}

class AiDeepAnalysisSheet extends ConsumerStatefulWidget {
  final int placeNo;
  const AiDeepAnalysisSheet({super.key, required this.placeNo});

  @override
  ConsumerState<AiDeepAnalysisSheet> createState() =>
      _AiDeepAnalysisSheetState();
}

class _AiDeepAnalysisSheetState extends ConsumerState<AiDeepAnalysisSheet> {
  final ScrollController _scroll = ScrollController();
  final MarkdownGenerator _markdownGenerator = MarkdownGenerator();
  bool _hasAutoStarted = false;
  Timer? _tipTimer;
  final ValueNotifier<int> _currentTipIndexNotifier = ValueNotifier<int>(0);
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    // 초기에는 타이머를 시작하지 않음 (스트리밍 시작 시 자동으로 시작됨)
  }

  @override
  void dispose() {
    _stopTipRotation();
    _currentTipIndexNotifier.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _startTipRotation() {
    // 이미 타이머가 실행 중이면 무시
    if (_tipTimer != null && _tipTimer!.isActive) {
      return;
    }

    _currentTipIndexNotifier.value = _random.nextInt(_parentingTips.length);
    _tipTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) {
        // ValueNotifier를 사용하여 해당 부분만 리빌드
        _currentTipIndexNotifier.value = _random.nextInt(_parentingTips.length);
      }
    });
  }

  void _stopTipRotation() {
    _tipTimer?.cancel();
    _tipTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final analysisAsync = ref.watch(aiAnalysisProvider(placeNo: widget.placeNo));

    _setupProviderListener(context, theme);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: theme.spacing.medium,
            right: theme.spacing.medium,
            bottom:
                MediaQuery.of(context).viewInsets.bottom + theme.spacing.medium,
            top: theme.spacing.small,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHandle(theme),
              SizedBox(height: theme.spacing.small),
              _buildHeader(theme),
              SizedBox(height: theme.spacing.small),
              Expanded(
                child: _buildAnalysisContent(theme, analysisAsync),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _setupProviderListener(BuildContext context, AppTheme theme) {
    ref.listen(deepAnalysisControllerProvider(widget.placeNo), (prev, next) {
      final AppException? err = next.error;
      if (err != null) {
        if (err is RateLimitException) {
          _showRateLimitDialog(context, theme);
        } else {
          showToastMessage(context, err.message);
        }
        _stopTipRotation();
        return;
      }

      if (next.isStreaming && (prev?.isStreaming != true)) {
        _startTipRotation();
      } else if (!next.isStreaming && (prev?.isStreaming == true)) {
        _stopTipRotation();
        if (next.buffer.isNotEmpty) {
          showToastMessage(context, '분석이 완료되었어요.');
        }
      }
    });
  }

  Widget _buildHandle(AppTheme theme) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: theme.color.borderColor,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader(AppTheme theme) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Assets.images.states.aiImage.image(width: 24, height: 24),
              SizedBox(width: theme.spacing.xSmall),
              Text(
                '우리 아이 맞춤 심층 분석',
                style: theme.typo.headline6.copyWith(),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: theme.spacing.xSmall),
              _buildBetaPill(theme),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close),
          color: theme.color.textSecondary,
        ),
      ],
    );
  }

  Widget _buildAnalysisContent(
    AppTheme theme,
    AsyncValue<PlaceAiAnalysis?> analysisAsync,
  ) {
    return AsyncValueWidget<PlaceAiAnalysis?>(
      value: analysisAsync,
      loading: const Center(child: CircularProgressIndicator()),
      onRetry: () => ref.invalidate(aiAnalysisProvider(placeNo: widget.placeNo)),
      dataBuilder: (analysis) {
        if (analysis == null) {
          return Center(
            child: Text(
              'AI 기본 분석 정보를 불러오지 못했습니다.',
              style: theme.typo.body1,
            ),
          );
        }
        return _buildPlaceContent(theme, analysis);
      },
    );
  }

  Widget _buildPlaceContent(AppTheme theme, PlaceAiAnalysis analysis) {
    final placeAsync = ref.watch(
      onePlaceInfoProvider(placeNo: widget.placeNo, readCount: false),
    );
    final childrenAsync = ref.watch(childProfileNotifierProvider);

    return AsyncValueWidget(
      value: placeAsync,
      loading: const Center(child: CircularProgressIndicator()),
      onRetry: () => ref.invalidate(
        onePlaceInfoProvider(placeNo: widget.placeNo, readCount: false),
      ),
      dataBuilder: (place) {
        final controller = ref.watch(
          deepAnalysisControllerProvider(widget.placeNo).notifier,
        );
        final state = ref.watch(deepAnalysisControllerProvider(widget.placeNo));
        final children = childrenAsync;
        final placeName = place?.placeName ?? '';
        final address = place?.address ?? '';

        _handleAutoStart(controller, state, placeName, address, analysis, children);

        return _buildAnalysisBody(
          theme,
          state,
          controller,
          placeName,
          address,
          analysis,
          children,
        );
      },
    );
  }

  void _handleAutoStart(
    DeepAnalysisController controller,
    DeepAnalysisState state,
    String placeName,
    String address,
    PlaceAiAnalysis analysis,
    List<ChildProfile> children,
  ) {
    if (!_hasAutoStarted && !state.isStreaming && !controller.hasCache) {
      _hasAutoStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final mgr = ref.read(cooldownManagerProvider.notifier);
        const cooldownWindow = Duration(seconds: 20);
        if (mgr.tryStart(deepAnalysisCooldownKey, window: cooldownWindow)) {
          controller.start(
            placeName: placeName,
            address: address,
            analysis: analysis,
            children: children,
          );
        }
      });
    }
  }

  Widget _buildAnalysisBody(
    AppTheme theme,
    DeepAnalysisState state,
    DeepAnalysisController controller,
    String placeName,
    String address,
    PlaceAiAnalysis analysis,
    List<ChildProfile> children,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    final config = isDark ? MarkdownConfig.darkConfig : MarkdownConfig.defaultConfig;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _buildContentContainer(theme, state, config),
        ),
        SizedBox(height: theme.spacing.medium),
        _buildActionButtons(
          theme,
          state,
          controller,
          placeName,
          address,
          analysis,
          children,
        ),
      ],
    );
  }

  Widget _buildContentContainer(
    AppTheme theme,
    DeepAnalysisState state,
    MarkdownConfig config,
  ) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.medium),
      decoration: BoxDecoration(
        color: theme.color.onSurface,
        borderRadius: theme.shape.lg,
        border: Border.all(
          color: theme.color.borderColor.withValues(alpha: 0.3),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (state.buffer.isEmpty) {
            return ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: _buildPlaceholder(theme, state.isStreaming),
            );
          }
          return _buildMarkdownContent(
            state.buffer.replaceAll('\r\n', '\n'),
            config,
          );
        },
      ),
    );
  }

  Widget _buildActionButtons(
    AppTheme theme,
    DeepAnalysisState state,
    DeepAnalysisController controller,
    String placeName,
    String address,
    PlaceAiAnalysis analysis,
    List<ChildProfile> children,
  ) {
    return Row(
      children: [
        if (state.isStreaming)
          Button(
            onPressed: () => controller.stop(),
            text: '중단',
            iconData: Icons.stop_circle_outlined,
            type: ButtonType.outline,
            size: ButtonSize.small,
          ),
        if (!state.isStreaming && controller.hasCache) ...[
          Button(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: state.buffer));
              showToastMessage(context, '분석 내용을 복사했어요.');
            },
            text: '복사',
            size: ButtonSize.small,
          ),
          const Spacer(),
          Button(
            onPressed: () => _handleReanalyze(
              controller,
              placeName,
              address,
              analysis,
              children,
            ),
            text: '다시 분석',
            size: ButtonSize.small,
          ),
        ],
      ],
    );
  }

  Future<void> _handleReanalyze(
    DeepAnalysisController controller,
    String placeName,
    String address,
    PlaceAiAnalysis analysis,
    List<ChildProfile> children,
  ) async {
    final mgr = ref.read(cooldownManagerProvider.notifier);
    const cooldownWindow = Duration(seconds: 20);
    if (!mgr.tryStart(deepAnalysisCooldownKey, window: cooldownWindow)) {
      final left = mgr.remaining(deepAnalysisCooldownKey, window: cooldownWindow);
      showToastMessage(context, '${left.inSeconds}초 후 다시 분석할 수 있어요.');
      return;
    }
    controller.reset();
    await controller.start(
      placeName: placeName,
      address: address,
      analysis: analysis,
      children: children,
    );
  }

  Widget _buildPlaceholder(AppTheme theme, bool isStreaming) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 항상 smile 이미지 표시
        Assets.images.states.smile.image(width: 56, height: 56),
        SizedBox(height: theme.spacing.medium),

        if (isStreaming) ...[
          const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          SizedBox(height: theme.spacing.medium),
          Text(
            '자녀 맞춤 분석을 생성하고 있어요...',
            style: theme.typo.subtitle1.copyWith(
              color: theme.color.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: theme.spacing.large),
          // ValueListenableBuilder로 육아 팁 부분만 리빌드
          ValueListenableBuilder<int>(
            valueListenable: _currentTipIndexNotifier,
            builder: (context, currentTipIndex, child) {
              return _ParentingTipWidget(
                currentTipIndex: currentTipIndex,
                theme: theme,
              );
            },
          ),
        ] else
          Text(
            '분석을 준비하고 있어요...',
            style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }

  Future<void> _showRateLimitDialog(
    BuildContext context,
    AppTheme theme,
  ) async {
    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: theme.shape.lg),
          contentPadding: EdgeInsets.all(theme.spacing.large),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Assets.images.states.sad.image(width: 72, height: 72),
              SizedBox(height: theme.spacing.medium),
              Text(
                '지금 AI가 인기 폭발로 잠시 바빠요!',
                style: theme.typo.subtitle1.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: theme.spacing.small),
              Text(
                '잠시 후 다시 시도해 주세요.\n조금만 기다리면 더 멋진 분석을 준비해 드릴게요 😊',
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: theme.spacing.medium),
              FilledButton(
                onPressed: () => Navigator.of(ctx).maybePop(),
                child: const Text('확인'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBetaPill(AppTheme theme) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.small,
        vertical: theme.spacing.xSmall,
      ),
      decoration: BoxDecoration(
        color: theme.color.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'beta',
        style: theme.typo.body2.copyWith(
          color: theme.color.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildMarkdownContent(String data, MarkdownConfig config) {
    final widgets = _markdownGenerator.buildWidgets(data, config: config);
    return SingleChildScrollView(
      controller: _scroll,
      child: SelectionArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: widgets,
        ),
      ),
    );
  }
}

/// 육아 팁을 표시하는 별도 위젯 (깜빡임 최소화)
class _ParentingTipWidget extends StatelessWidget {
  final int currentTipIndex;
  final AppTheme theme;

  const _ParentingTipWidget({
    required this.currentTipIndex,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 800),
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: Container(
        key: ValueKey<int>(currentTipIndex),
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.large,
          vertical: theme.spacing.medium,
        ),
        decoration: BoxDecoration(
          color: theme.color.hintBackground,
          borderRadius: theme.shape.md,
        ),
        child: Text(
          _parentingTips[currentTipIndex],
          style: theme.typo.body2.copyWith(
            color: theme.color.textPrimary,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
