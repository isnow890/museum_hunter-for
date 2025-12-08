import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';

import '../../../../core/theme/theme_provider.dart';
import '../../../../gen/assets.gen.dart';

/// 책 검색 로딩 위젯 - Lottie 애니메이션 사용
class BookSearchLoadingWidget extends ConsumerWidget {
  final String? message;

  const BookSearchLoadingWidget({super.key, this.message});

  // 랜덤 로딩 메시지 목록
  static const List<String> _loadingMessages = [
    '📚 멋진 책들을 찾고 있어요...',
    '✨ 인기 도서를 불러오는 중이에요!',
    '🔍 도서관의 보물을 발굴하고 있어요...',
    '📖 어떤 책이 기다리고 있을까요?',
    '🎯 최고의 책들을 선별하고 있어요!',
    '💫 곧 만나실 수 있어요, 조금만 기다려주세요!',
    '📚 도서관 서가를 탐색하는 중...',
    '🌟 인기 많은 책들을 모으고 있어요!',
    '📕 재미있는 이야기가 곧 펼쳐집니다...',
    '🎨 알록달록한 책들이 기다리고 있어요!',
  ];

  String _getRandomMessage() {
    if (message != null) return message!;
    final random = Random();
    return _loadingMessages[random.nextInt(_loadingMessages.length)];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final displayMessage = _getRandomMessage();

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Lottie 애니메이션
          Lottie.asset(
            Assets.animations.bookLoader.path,
            width: 200,
            height: 200,
            fit: BoxFit.contain,
          ),
          SizedBox(height: theme.spacing.large),
          // 로딩 메시지
          Padding(
            padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
            child: Text(
              displayMessage,
              style: theme.typo.body1.copyWith(
                color: theme.color.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
