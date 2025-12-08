import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/models/api_response_model.dart';
import '../data/models/library_book_info_model.dart';
import '../data/repositories/nearby_library_repository.dart';

part 'nearby_library_providers.g.dart';

/// ISBN 기반으로 주변 도서관을 조회하는 Provider.
@riverpod
class NearbyLibraries extends _$NearbyLibraries {
  static const Duration _cacheDuration = Duration(minutes: 10);

  @override
  Future<List<LibraryBookInfoModel>> build({
    required String isbn,
    required double lat,
    required double lng,
    int? libraryCount,
  }) async {
    Timer? cacheTimer;
    var isLinkClosed = false;
    final link = ref.keepAlive();

    void closeLink() {
      if (isLinkClosed) return;
      isLinkClosed = true;
      link.close();
    }

    ref
      ..onDispose(() {
        cacheTimer?.cancel();
        closeLink();
      })
      ..onCancel(() {
        cacheTimer = Timer(_cacheDuration, closeLink);
      })
      ..onResume(() {
        cacheTimer?.cancel();
      });

    final repository = ref.watch(nearbyLibraryApiRepositoryProvider);
    final ApiResponseModel<List<LibraryBookInfoModel>> response =
        await repository.findLibrariesByIsbn(
          isbn: isbn,
          lat: lat,
          lng: lng,
          libraryCount: libraryCount,
        );

    if (!response.isSuccess || response.data == null) {
      throw Exception(response.message ?? '주변 도서관을 불러오는 데 실패했습니다.');
    }

    return response.data!;
  }
}
