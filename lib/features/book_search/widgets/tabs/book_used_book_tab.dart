import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../data/models/naver_book_models.dart';

class BookUsedBookTab extends ConsumerWidget {
  const BookUsedBookTab({super.key, required this.book});

  final NaverBookItemModel book;

  String getSearchKeyword(NaverBookItemModel book) {
    // 한글 자소 분리 문제만 해결
    final keyword = '${book.title} ${book.author}'
        .trim()
        .replaceAll(RegExp(r'[ㄱ-ㅎㅏ-ㅣ]'), '') // 분리된 자음, 모음만 제거
        .replaceAll(RegExp(r'\s+'), ' '); // 중복 공백 제거
    return keyword;
  }

  // 공백을 +로, 특수문자만 퍼센트 인코딩하는 방식 (URL query parameter 표준)
  String encodeForUrl(String text) {
    return text
        .replaceAll(' ', '+') // 공백을 + 로 변환
        .replaceAllMapped(
          RegExp(r'[^\w+가-힣]'), // 영문, 숫자, +, 한글을 제외한 특수문자만
          (match) => Uri.encodeComponent(match.group(0)!),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final randomMent =
        _headlineMessages[_random.nextInt(_headlineMessages.length)];
    final randomSubMent = _subMessages[_random.nextInt(_subMessages.length)];

    final keyword = getSearchKeyword(book);
    final encodedKeyword = encodeForUrl(keyword);

    // final remoteConfig = RemoteConfigService.instance;

    return Padding(
      padding: EdgeInsets.all(theme.spacing.extraLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 30),
            child: Text(
              randomMent,
              style: theme.typo.body1.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: theme.typo.body1.fontSize,
                color: theme.color.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Text(
            randomSubMent,
            style: theme.typo.body2.copyWith(
              fontSize: theme.typo.body2.fontSize,
              color: theme.color.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: theme.spacing.large),
          _AladinGradientButton(
            text: '알라딘 중고 온라인 찾아보기',
            onPressed: () async {
              // 알라딘 중고 매장 모바일 URL 사용 (더 안정적)
              // 모바일 URL 사용 (더 안정적)
              final url =
                  'https://www.aladin.co.kr/m/msearch.aspx?SearchWord=${book.isbn}&SearchTarget=used';

              debugPrint('Store Keyword: ${book.isbn}');
              debugPrint('Store URL: $url');

              // url_launcher로 외부 브라우저에서 열기
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
          SizedBox(height: theme.spacing.large),
          _AladinGradientButton(
            text: '알라딘 중고 매장 찾아보기',
            onPressed: () async {
              // YES24 중고 온라인 모바일 URL 사용
              final url =
                  'https://www.aladin.co.kr/m/msearch.aspx?SearchWord=${book.isbn}&SearchTarget=usedstore';
              debugPrint('Store Keyword: ${book.isbn}');

              // url_launcher로 외부 브라우저에서 열기
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
          SizedBox(height: theme.spacing.large),
          _Yes24Button(
            text: 'YES24 중고 온라인 찾아보기',
            onPressed: () async {
              // YES24 중고 온라인 모바일 URL 사용
              final url =
                  'https://m.yes24.com/search?domain=USED_GOODS&query=$encodedKeyword';

              debugPrint('YES24 Keyword: $keyword');
              debugPrint('YES24 Encoded: $encodedKeyword');
              debugPrint('YES24 URL: $url');

              // url_launcher로 외부 브라우저에서 열기
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
          SizedBox(height: theme.spacing.large),
          _Yes24Button(
            text: 'YES24 중고 매장 찾아보기',
            onPressed: () async {
              // YES24 중고 매장 모바일 URL 사용
              final url =
                  'https://m.yes24.com/search?domain=STORE&query=$encodedKeyword';

              debugPrint('YES24 Store Keyword: $keyword');
              debugPrint('YES24 Store Encoded: $encodedKeyword');
              debugPrint('YES24 Store URL: $url');

              // url_launcher로 외부 브라우저에서 열기
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _AladinGradientButton extends ConsumerWidget {
  const _AladinGradientButton({required this.text, required this.onPressed});

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return GestureDetector(
      onTap: onPressed,
      child: Opacity(
        opacity: 1,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFC20E), Color(0xFF2A4CA9), Color(0xFFF94D91)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          alignment: Alignment.center,
          child: Text(
            text,
            style: theme.typo.body1.copyWith(
              color: theme.color.onPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _Yes24Button extends ConsumerWidget {
  const _Yes24Button({required this.text, required this.onPressed});

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return GestureDetector(
      onTap: onPressed,
      child: Opacity(
        opacity: 1,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0098F0),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '"',
                style: theme.typo.body1.copyWith(
                  color: theme.color.onPrimary,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                text,
                style: theme.typo.body1.copyWith(
                  color: theme.color.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _headlineMessages = [
  '중고 책구입으로 알뜰살림 차립시다! 📚💸',
  '지구도 지키고 지갑도 지키는 중고책! 🌏💚',
  '책값 아끼고 커피 한 잔 더! ☕️📖',
  '중고책 득템, 오늘은 내가 절약왕! 👑📚',
  '새 책 냄새 대신 새 기분! ✨📘',
  '지구를 위한 작은 실천, 중고책부터! 🌱📚',
  '책장에 새 친구 들이기, 부담 없이! 🧑‍🤝‍🧑📚',
  '알뜰하게 읽고, 똑똑하게 소비하자! 🧠💸',
  '중고책, 가성비 끝판왕! 🏆📚',
  '절약은 미덕, 중고책은 선택! 😎📖',
];

const _subMessages = [
  '작은 실천이 큰 변화를 만듭니다.',
  '당신의 선택이 지구를 지켜요.',
  '한 권의 책, 두 번의 행복.',
  '절약은 미덕, 나눔은 기쁨!',
  '중고책, 새로운 주인을 기다려요.',
  '지갑도 환경도 모두 챙기세요!',
];

final _random = Random();
