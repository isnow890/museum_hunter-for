import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/ui/common/empty_state_card.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';

/// Riverpod AsyncValue를 일관되게 처리하는 공통 위젯입니다.
///
/// - 데이터, 로딩, 에러, 빈 상태를 일관된 UX로 처리합니다.
/// - 에러 발생 시 CustomErrorWidget을 통해 AppException 메시지 분기 및 fallback 메시지를 제공합니다.
///
/// 예시:
/// ```dart
/// AsyncValueWidget<List<User>>(
///   value: ref.watch(usersProvider),
///   dataBuilder: (users) => UserList(users: users),
///   emptyBuilder: () => EmptyUsersWidget(),
///   loadingType: LoadingType.skeleton,
/// )
/// ```
class AsyncValueWidget<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) dataBuilder;
  final Widget? loading;
  final Widget? error;
  final Widget? empty;
  final bool Function(T data)? isEmpty;
  final LoadingType loadingType;
  final String? loadingMessage;
  final String? emptyMessage;
  final VoidCallback? onRetry;
  final bool enableFadeTransition;
  final Duration transitionDuration;

  const AsyncValueWidget({
    Key? key,
    required this.value,
    required this.dataBuilder,
    this.loading,
    this.error,
    this.empty,
    this.isEmpty,
    this.loadingType = LoadingType.circular,
    this.loadingMessage,
    this.emptyMessage,
    this.onRetry,
    this.enableFadeTransition = true,
    this.transitionDuration = const Duration(milliseconds: 250),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 위젯 인스턴스마다 고유한 키를 생성하기 위해 hashCode 사용
    String stateKey = 'loading_${hashCode}';

    final currentChild = value.when(
      data: (data) {
        final isDataEmpty = isEmpty?.call(data) == true;
        stateKey = isDataEmpty ? 'empty_${hashCode}' : 'data_${hashCode}';
        if (isDataEmpty) {
          return empty ?? _buildEmptyState(context);
        }
        return dataBuilder(data);
      },
      loading: () {
        stateKey = 'loading_${hashCode}';
        return loading ?? _buildLoadingState(context);
      },
      error: (e, st) {
        stateKey = 'error_${hashCode}';
        return error ?? _buildErrorState(context, e, st);
      },
    );

    if (!enableFadeTransition) {
      return currentChild;
    }

    return AnimatedSwitcher(
      duration: transitionDuration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: KeyedSubtree(
        key: ValueKey(stateKey),
        child: currentChild,
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    switch (loadingType) {
      case LoadingType.circular:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLoadingIndicator(type: AppLoadingType.circular),
              if (loadingMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  loadingMessage!,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        );
      case LoadingType.linear:
        return Center(
          child: AppSkeletonizer(
            enabled: true,
            child: SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        );
      case LoadingType.minimal:
        return const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: AppLoadingIndicator(
              type: AppLoadingType.minimal,
              size: 24,
              strokeWidth: 2,
              center: false,
            ),
          ),
        );
    }
  }

  Widget _buildErrorState(
    BuildContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    return CustomErrorWidget(error, stackTrace, onPressed: onRetry);
  }

  Widget _buildEmptyState(BuildContext context) {
    return EmptyStateCards.noData(message: emptyMessage);
  }
}

/// Sliver 전용 AsyncValue 위젯
class SliverAsyncValueWidget<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) dataBuilder;
  final Widget? loading;
  final Widget? error;
  final Widget? empty;
  final bool Function(T data)? isEmpty;
  final LoadingType loadingType;
  final String? loadingMessage;
  final String? emptyMessage;
  final VoidCallback? onRetry;

  const SliverAsyncValueWidget({
    Key? key,
    required this.value,
    required this.dataBuilder,
    this.loading,
    this.error,
    this.empty,
    this.isEmpty,
    this.loadingType = LoadingType.circular,
    this.loadingMessage,
    this.emptyMessage,
    this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (data) {
        // 빈 상태 체크
        if (isEmpty?.call(data) == true) {
          // empty가 이미 Sliver 위젯인지 확인
          if (empty != null) {
            return empty!;
          }
          return SliverToBoxAdapter(child: _buildEmptyState(context));
        }
        return dataBuilder(data);
      },
      loading: () {
        // loading이 이미 Sliver 위젯인지 확인
        if (loading != null) {
          return loading!;
        }
        return SliverToBoxAdapter(child: _buildLoadingState(context));
      },
      error: (e, st) {
        // error가 이미 Sliver 위젯인지 확인
        if (error != null) {
          return error!;
        }
        return SliverToBoxAdapter(child: _buildErrorState(context, e, st));
      },
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    switch (loadingType) {
      case LoadingType.circular:
        return SizedBox(
          height: 200,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLoadingIndicator(type: AppLoadingType.circular),
                if (loadingMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    loadingMessage!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        );
      case LoadingType.linear:
        return SizedBox(
          height: 100,
          child: Center(
            child: AppSkeletonizer(
              enabled: true,
              child: SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
        );
      case LoadingType.minimal:
        return const SizedBox(
          height: 100,
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: AppLoadingIndicator(
                type: AppLoadingType.minimal,
                size: 24,
                strokeWidth: 2,
                center: false,
              ),
            ),
          ),
        );
    }
  }

  Widget _buildErrorState(
    BuildContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    return SizedBox(
      height: 200,
      child: CustomErrorWidget(error, stackTrace, onPressed: onRetry),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return SizedBox(
      height: 200,
      child: EmptyStateCards.noData(message: emptyMessage),
    );
  }
}

/// 로딩 타입 열거형
enum LoadingType {
  /// 기본 원형 로딩 (AppLoadingIndicator 사용)
  circular,

  /// 선형 프로그레스바
  linear,

  /// 최소한의 작은 로딩
  minimal,
}
