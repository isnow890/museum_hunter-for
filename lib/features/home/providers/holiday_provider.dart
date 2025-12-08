import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../common/models/common.dart';
import '../repositories/holiday_repository.dart';
import '../../../core/exceptions/app_exception.dart';

part 'holiday_provider.g.dart';

/// 휴일 정보와 관련된 비즈니스 로직을 처리하는 서비스 클래스입니다.
///
/// `HolidayRepository`를 통해 데이터를 가져오고, 필요한 경우 데이터를 가공하거나
/// 에러 처리를 수행하는 역할을 합니다. UI와 데이터 소스를 분리하는 역할을 합니다.
class HolidayService {
  final HolidayRepository _repository;

  HolidayService(this._repository);

  /// `HolidayRepository`를 호출하여 휴일 목록을 가져옵니다.
  ///
  /// 데이터 조회 시작, 성공, 실패, 오류 등 각 단계에서 디버그 로그를 출력하여
  /// 개발 중 데이터 흐름을 쉽게 추적할 수 있도록 돕습니다.
  /// API 응답이 실패하거나 예외가 발생하면 `AppException`을 던져 일관된 에러 처리를 지원합니다.
  Future<List<HolidayResponse>> getHolidays() async {
    try {
      debugPrint('HolidayService: 휴일 데이터 조회 시작');

      final response = await _repository.getHolidays();

      if (!response.isSuccess) {
        debugPrint('HolidayService: 휴일 데이터 로드 실패 - ${response.message}');
        throw AppException(response.message ?? '휴일 정보를 불러오는데 실패했습니다.');
      }

      final data = response.data ?? [];
      if (data.isEmpty) {
        debugPrint('HolidayService: 휴일 데이터가 비어있습니다.');
      } else {
        debugPrint('HolidayService: 휴일 데이터 조회 완료 (${data.length}개)');
      }

      return data;
    } catch (e) {
      debugPrint('HolidayService: 휴일 데이터 조회 중 오류 발생 - $e');
      if (e is AppException) rethrow;
      throw AppException('휴일 데이터 조회 중 오류 발생', error: e);
    }
  }
}

/// `HolidayService`의 인스턴스를 제공하는 `Provider`입니다.
///
/// `holidayRepositoryProvider`를 주입받아 `HolidayService`를 생성합니다.
/// 이를 통해 서비스와 리포지토리 간의 의존성 주입(DI)을 관리합니다.
@riverpod
HolidayService holidayService(Ref ref) {
  final repository = ref.watch(holidayRepositoryProvider);
  return HolidayService(repository);
}

/// 휴일 데이터를 비동기적으로 가져와 UI에 제공하는 `FutureProvider`입니다.
///
/// `holidayServiceProvider`를 사용하여 `getHolidays` 메서드를 호출하고 그 결과를 반환합니다.
/// `FutureProvider`는 내부적으로 결과를 캐싱하므로, 동일한 데이터에 대한 중복 네트워크 요청을 방지합니다.
/// 데이터가 성공적으로 로드되면 `AsyncData`, 로딩 중이면 `AsyncLoading`, 에러 발생 시 `AsyncError` 상태를 가집니다.
@riverpod
Future<List<HolidayResponse>> holidayData(Ref ref) {
  final service = ref.watch(holidayServiceProvider);
  return service.getHolidays();
}
