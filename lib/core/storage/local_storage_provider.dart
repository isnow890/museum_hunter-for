import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'local_storage_provider.g.dart';

/// SharedPreferences 인스턴스를 제공하는 Provider
///
/// 앱 전체에서 하나의 SharedPreferences 인스턴스를 공유합니다.
/// keepAlive: true로 설정하여 앱이 실행되는 동안 계속 유지됩니다.
@Riverpod(keepAlive: true)
Future<SharedPreferences> sharedPreferences(SharedPreferencesRef ref) async {
  return await SharedPreferences.getInstance();
}
