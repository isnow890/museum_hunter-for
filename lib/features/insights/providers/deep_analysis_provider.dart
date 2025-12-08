import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/exceptions/app_exception.dart';
import '../../../core/services/gemini_service.dart';
import '../../mypage/models/child_profile.dart';
import '../models/ai_analysis.dart';

part 'deep_analysis_provider.g.dart';

class DeepAnalysisState {
  final String buffer; // streaming markdown
  final bool isStreaming;
  final AppException? error;
  final DateTime? startedAt;
  final DateTime? completedAt;

  const DeepAnalysisState({
    this.buffer = '',
    this.isStreaming = false,
    this.error,
    this.startedAt,
    this.completedAt,
  });

  DeepAnalysisState copyWith({
    String? buffer,
    bool? isStreaming,
    AppException? error,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return DeepAnalysisState(
      buffer: buffer ?? this.buffer,
      isStreaming: isStreaming ?? this.isStreaming,
      error: error,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

@Riverpod(keepAlive: true)
class DeepAnalysisController extends _$DeepAnalysisController {
  StreamSubscription<String>? _sub;
  bool _ignoreIncoming = false;

  @override
  DeepAnalysisState build(int placeNo) {
    ref.onDispose(() {
      _sub?.cancel();
      _sub = null;
    });
    return const DeepAnalysisState();
  }

  bool get hasCache => state.buffer.isNotEmpty && state.completedAt != null;

  Future<void> start({
    required String placeName,
    required String address,
    required PlaceAiAnalysis analysis,
    required List<ChildProfile> children,
  }) async {
    if (state.isStreaming) return;
    _ignoreIncoming = false;
    state = state.copyWith(
      buffer: hasCache ? state.buffer : '',
      isStreaming: true,
      error: null,
      startedAt: DateTime.now(),
      completedAt: null,
    );

    try {
      final gemini = ref.read(geminiServiceProvider);
      final stream = gemini.performDeepAnalysis(
        placeName: placeName,
        address: address,
        placeAnalysis: analysis,
        children: children,
      );
      await _sub?.cancel();
      _sub = stream.listen(
        (chunk) {
          if (_ignoreIncoming) return;
          // 누적. 마크다운 구조 보존
          state = state.copyWith(buffer: state.buffer + chunk);
        },
        onError: (e, st) {
          debugPrint('[DeepAnalysis] stream error: $e');
          state = state.copyWith(
            isStreaming: false,
            error: e is AppException
                ? e
                : UnknownException(
                    '알 수 없는 오류가 발생했습니다.',
                    error: e,
                    stackTrace: st,
                  ),
            completedAt: DateTime.now(),
          );
        },
        onDone: () {
          state = state.copyWith(
            isStreaming: false,
            completedAt: DateTime.now(),
          );
        },
        cancelOnError: true,
      );
    } catch (e, st) {
      state = state.copyWith(
        isStreaming: false,
        error: e is AppException
            ? e
            : UnknownException('알 수 없는 오류가 발생했습니다.', error: e, stackTrace: st),
        completedAt: DateTime.now(),
      );
    }
  }

  Future<void> stop() async {
    _ignoreIncoming = true;
    await _sub?.cancel();
    _sub = null;
    state = state.copyWith(isStreaming: false);
  }

  void reset() {
    state = const DeepAnalysisState();
  }
}
