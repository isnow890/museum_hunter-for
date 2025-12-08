import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_storage_provider.dart';
import '../../../core/storage/storage_keys.dart';

/// 바코드 스캔 안내 다이얼로그 표시 여부를 관리하는 서비스
class BarcodeInstructionService {
  final Ref ref;

  BarcodeInstructionService(this.ref);

  /// 바코드 안내 다이얼로그를 표시해야 하는지 확인
  Future<bool> shouldShowInstruction() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    return !(prefs.getBool(StorageKeys.barcodeInstructionDontShow) ?? false);
  }

  /// 바코드 안내 다이얼로그를 다시 보지 않도록 설정
  Future<void> setDontShowAgain(bool value) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(StorageKeys.barcodeInstructionDontShow, value);
  }
}

/// 바코드 스캔 안내 다이얼로그 서비스 Provider
final barcodeInstructionServiceProvider = Provider<BarcodeInstructionService>((ref) {
  return BarcodeInstructionService(ref);
});
