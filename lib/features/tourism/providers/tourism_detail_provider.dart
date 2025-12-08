import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/exceptions/app_exception.dart';
import '../../../core/models/api_response_model.dart';
import '../models/common_tourism.dart';
import '../models/enums.dart';
import '../models/tourism_intro.dart';
import '../models/tourism_intro_detail.dart';
import '../models/tourism_repeat_info.dart';
import '../repositories/tourism_repository.dart';

part 'tourism_detail_provider.g.dart';

class TourismDetailData {
  const TourismDetailData({
    required this.common,
    required this.intro,
    required this.introDetail,
    required this.repeatItems,
  });

  final CommonTourismItem? common;
  final TourismIntroItem? intro;
  final TourismIntroDetailDto? introDetail;
  final List<TourismRepeatInfoItem> repeatItems;
}

@riverpod
Future<TourismDetailData> tourismDetail(
  Ref ref, {
  required String contentId,
  required String contentTypeId,
}) async {
  final repository = ref.watch(tourismRepositoryProvider);

  try {
    final commonFuture = repository.fetchCommon(
      mobileOs: TourismMobileOs.and.value,
      contentId: contentId,
    );

    final introFuture = repository.fetchIntro(
      mobileOs: TourismMobileOs.and.value,
      contentId: contentId,
      contentTypeId: contentTypeId,
    );

    final introDetailFuture = repository.fetchIntroDetail(
      contentId: contentId,
      contentTypeId: contentTypeId,
      mobileOS: TourismMobileOs.and.value,
    );

    final results = await Future.wait([
      commonFuture,
      introFuture,
      introDetailFuture,
    ]);

    CommonTourismItem? commonItem;
    final commonResponse =
        results[0] as ApiResponseModel<CommonTourismResponse>;
    if (commonResponse.isSuccess == true &&
        commonResponse.data?.items?.isNotEmpty == true) {
      commonItem = commonResponse.data!.items!.first;
    }

    TourismIntroItem? introItem;
    final introResponse = results[1] as ApiResponseModel<TourismIntroResponse>;
    if (introResponse.isSuccess == true &&
        introResponse.data?.items?.isNotEmpty == true) {
      introItem = introResponse.data!.items!.first;
    }

    TourismIntroDetailDto? introDetailItem;
    final introDetailResponse =
        results[2] as ApiResponseModel<TourismIntroDetailDto>;
    if (introDetailResponse.isSuccess == true &&
        introDetailResponse.data != null) {
      introDetailItem = introDetailResponse.data;
    }

    var repeatItems = <TourismRepeatInfoItem>[];

    if (contentTypeId == TourismContentType.festival.id.toString()) {
      final repeatResponse = await repository.fetchRepeatInfo(
        mobileOs: TourismMobileOs.and.value,
        contentId: contentId,
        contentTypeId: contentTypeId,
        numOfRows: 10,
      );

      if (repeatResponse.isSuccess == true &&
          repeatResponse.data?.items?.isNotEmpty == true) {
        repeatItems = repeatResponse.data!.items!;
      }
    }

    return TourismDetailData(
      common: commonItem,
      intro: introItem,
      introDetail: introDetailItem,
      repeatItems: repeatItems,
    );
  } catch (error, stackTrace) {
    if (error is AppException) {
      Error.throwWithStackTrace(error, stackTrace);
    }

    throw AppException(
      '상세 정보를 불러오지 못했습니다.',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
