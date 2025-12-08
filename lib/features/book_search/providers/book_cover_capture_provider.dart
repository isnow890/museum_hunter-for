import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/exceptions/app_exception.dart';
import '../../../core/services/gemini_service.dart';
import '../data/models/book_cover_data.dart';

part 'book_cover_capture_provider.g.dart';

enum BookCoverCaptureStatus { idle, processing, success, failure }

enum BookCoverCaptureFailureReason {
  none,
  recognitionFailed,
  missingSearchQuery,
  rateLimited,
  unknown,
}

class BookCoverCaptureState {
  const BookCoverCaptureState({
    this.status = BookCoverCaptureStatus.idle,
    this.progress = 0.0,
    this.loadingMessage,
    this.searchQuery,
    this.error,
    this.failureReason = BookCoverCaptureFailureReason.none,
    this.result,
  });

  final BookCoverCaptureStatus status;
  final double progress;
  final String? loadingMessage;
  final String? searchQuery;
  final AppException? error;
  final BookCoverCaptureFailureReason failureReason;
  final BookCoverData? result;

  bool get isProcessing => status == BookCoverCaptureStatus.processing;

  BookCoverCaptureState copyWith({
    BookCoverCaptureStatus? status,
    double? progress,
    String? loadingMessage,
    String? searchQuery,
    AppException? error,
    BookCoverCaptureFailureReason? failureReason,
    BookCoverData? result,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return BookCoverCaptureState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
      loadingMessage: loadingMessage ?? this.loadingMessage,
      searchQuery: searchQuery ?? this.searchQuery,
      error: clearError ? null : error ?? this.error,
      failureReason: failureReason ?? this.failureReason,
      result: clearResult ? null : result ?? this.result,
    );
  }
}

@riverpod
class BookCoverCapture extends _$BookCoverCapture {
  Timer? _progressTimer;
  final Random _random = Random();

  static const List<String> _loadingMessages = [
    '책 속 지식이 깨어나고 있어요 📚',
    '페이지를 넘기며 정보를 찾고 있어요 📖',
    '책장을 탐색하는 중이에요 🔍',
    '제목과 저자를 확인하고 있어요 ✍️',
    'ISBN을 읽어내고 있어요 🔢',
    '책의 정체를 파악하는 중이에요 🎯',
    '표지 디자인을 분석하고 있어요 🎨',
    '거의 다 됐어요! 조금만 기다려주세요 ⏳',
    '책 정보를 정리하고 있어요 📝',
    '마지막 확인 중이에요 ✅',
  ];

  @override
  BookCoverCaptureState build() {
    ref.onDispose(() {
      _progressTimer?.cancel();
    });
    return const BookCoverCaptureState();
  }

  Future<void> recognize(File imageFile) async {
    _startProcessing();

    try {
      final geminiService = ref.read(geminiServiceProvider);
      final result = await geminiService.recognizeBookCover(imageFile);
      _stopProgressTimer();

      final searchQuery = result.getSearchQuery();
      if (result.success && result.hasValidData && searchQuery != null) {
        state = state.copyWith(
          status: BookCoverCaptureStatus.success,
          progress: 1.0,
          loadingMessage: null,
          searchQuery: searchQuery,
          result: result,
          failureReason: BookCoverCaptureFailureReason.none,
          clearError: true,
        );
        return;
      }

      final failureReason = searchQuery == null
          ? BookCoverCaptureFailureReason.missingSearchQuery
          : BookCoverCaptureFailureReason.recognitionFailed;

      state = state.copyWith(
        status: BookCoverCaptureStatus.failure,
        progress: 0.0,
        loadingMessage: null,
        failureReason: failureReason,
        error: const AppException('책 인식에 실패했습니다'),
        result: result,
      );
    } on RateLimitException catch (error) {
      _stopProgressTimer();
      state = state.copyWith(
        status: BookCoverCaptureStatus.failure,
        progress: 0.0,
        loadingMessage: null,
        failureReason: BookCoverCaptureFailureReason.rateLimited,
        error: error,
        clearResult: true,
      );
    } on AppException catch (error) {
      _stopProgressTimer();
      state = state.copyWith(
        status: BookCoverCaptureStatus.failure,
        progress: 0.0,
        loadingMessage: null,
        failureReason: BookCoverCaptureFailureReason.unknown,
        error: error,
        clearResult: true,
      );
    } catch (error, stackTrace) {
      _stopProgressTimer();
      state = state.copyWith(
        status: BookCoverCaptureStatus.failure,
        progress: 0.0,
        loadingMessage: null,
        failureReason: BookCoverCaptureFailureReason.unknown,
        error: AppException(
          '책 인식 중 오류가 발생했습니다',
          error: error,
          stackTrace: stackTrace,
        ),
        clearResult: true,
      );
    }
  }

  void reset() {
    _stopProgressTimer();
    state = const BookCoverCaptureState();
  }

  void _startProcessing() {
    _stopProgressTimer();
    state = BookCoverCaptureState(
      status: BookCoverCaptureStatus.processing,
      progress: 0.0,
      loadingMessage: _randomLoadingMessage(),
      failureReason: BookCoverCaptureFailureReason.none,
    );

    _progressTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!state.isProcessing) {
        timer.cancel();
        return;
      }
      final nextProgress = (state.progress + 0.01).clamp(0.0, 0.95);
      state = state.copyWith(progress: nextProgress);
    });
  }

  void _stopProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  String _randomLoadingMessage() {
    if (_loadingMessages.isEmpty) {
      return '책 정보를 정리하고 있어요';
    }
    final index = _random.nextInt(_loadingMessages.length);
    return _loadingMessages[index];
  }
}
