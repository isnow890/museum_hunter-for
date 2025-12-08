import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cooldown_manager.g.dart';

@Riverpod(keepAlive: true)
class CooldownManager extends _$CooldownManager {
  @override
  Map<String, DateTime> build() => <String, DateTime>{};

  bool isCoolingDown(String key, {Duration window = const Duration(minutes: 1)}) {
    final last = state[key];
    if (last == null) return false;
    return DateTime.now().difference(last) < window;
  }

  Duration remaining(String key, {Duration window = const Duration(minutes: 1)}) {
    final last = state[key];
    if (last == null) return Duration.zero;
    final elapsed = DateTime.now().difference(last);
    final rem = window - elapsed;
    return rem.isNegative ? Duration.zero : rem;
  }

  bool tryStart(String key, {Duration window = const Duration(minutes: 1)}) {
    if (isCoolingDown(key, window: window)) return false;
    final next = Map<String, DateTime>.from(state)..[key] = DateTime.now();
    state = next;
    return true;
  }

  void clear(String key) {
    if (!state.containsKey(key)) return;
    final next = Map<String, DateTime>.from(state)..remove(key);
    state = next;
  }

  void sweep({Duration window = const Duration(minutes: 1)}) {
    final now = DateTime.now();
    final next = <String, DateTime>{};
    for (final e in state.entries) {
      if (now.difference(e.value) < window) next[e.key] = e.value;
    }
    state = next;
  }
}

const String deepAnalysisCooldownKey = 'deep_analysis';

