import '../../../gen/assets.gen.dart';
import '../../places/models/places.dart';

/// 예약 상태를 나타내는 enum
enum ReservationStatus {
  available, // 예약 가능
  unavailable, // 예약 불가
  notCollected, // 데이터 수집 안됨
}

/// 예약 상태 관련 유틸리티 클래스
class ReservationStatusUtil {
  /// 예약 상태를 결정하는 메서드
  static ReservationStatus getReservationStatus({
    required bool canReservation,
    required List<ReservationDetail>? details,
  }) {
    // details가 null이거나 빈 리스트인 경우 - 데이터 수집 안됨
    if (details == null || details.isEmpty) {
      return ReservationStatus.notCollected;
    }

    // details의 모든 ReservationDetail의 items가 빈 리스트인 경우 - 데이터 수집 안됨
    final hasAnyItems = details.any((detail) => detail.items.isNotEmpty);
    if (!hasAnyItems) {
      return ReservationStatus.notCollected;
    }

    // 기존 로직 적용
    if (canReservation) {
      return ReservationStatus.available;
    } else {
      return ReservationStatus.unavailable;
    }
  }

  /// 예약 상태에 따른 메시지를 반환
  static String getStatusMessage(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.available:
        return '예약 가능합니다';
      case ReservationStatus.unavailable:
        return '예약이 마감되었습니다';
      case ReservationStatus.notCollected:
        return '예약 데이터를 수집하고 있습니다';
    }
  }

  /// 예약 상태에 따른 이미지 AssetGenImage를 반환
  static AssetGenImage getStatusImage(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.available:
        return Assets.images.states.nice;
      case ReservationStatus.unavailable:
        return Assets.images.states.sad;
      case ReservationStatus.notCollected:
        return Assets.images.states.cannotReservation;
    }
  }

  /// 예약 상태에 따른 서브타이틀을 반환
  static String getStatusSubtitle(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.available:
        return '바로 예약해보세요';
      case ReservationStatus.unavailable:
        return '다른 시간대를 확인해보세요';
      case ReservationStatus.notCollected:
        return '예약 가능한 자리를 찾으면 바로 알려드려요';
    }
  }

  /// 예약 상태에 따른 이미지 전체 경로를 반환
  static String getStatusImagePath(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.available:
        return 'assets/images/states/nice.png';
      case ReservationStatus.unavailable:
        return 'assets/images/states/sad.png';
      case ReservationStatus.notCollected:
        return 'assets/images/states/cannot_reservation.png';
    }
  }

  /// 예약 가능 여부에 따른 아이콘 경로를 반환 (기존 로직을 공통화)
  static String getReservationIconPath({
    required bool hasAvailableReservations,
    required bool allStatusNotCollected,
  }) {
    if (hasAvailableReservations) {
      return 'assets/images/states/nice.png';
    } else if (allStatusNotCollected) {
      return 'assets/images/states/cannot_reservation.png';
    } else {
      return 'assets/images/states/sad.png';
    }
  }

  /// 장소 목록의 종합 예약 상태를 반환
  static ReservationStatus getPlacesReservationStatus(
    List<FetchPlacesResponse> places,
  ) {
    if (places.isEmpty) {
      return ReservationStatus.notCollected;
    }

    // 모든 장소가 데이터 수집 안됨 상태인지 확인
    final allNotCollected = places.every((place) {
      if (place.reservationData == null || place.reservationData!.isEmpty) {
        return true;
      }

      return place.reservationData!.every((section) {
        return getReservationStatus(
              canReservation: section.canReservation,
              details: section.details,
            ) ==
            ReservationStatus.notCollected;
      });
    });

    if (allNotCollected) {
      return ReservationStatus.notCollected;
    }

    // 예약 가능한 장소가 있는지 확인
    final hasAvailable = places.any((place) {
      if (place.reservationData == null || place.reservationData!.isEmpty) {
        return false;
      }

      return place.reservationData!.any((section) {
        return getReservationStatus(
              canReservation: section.canReservation,
              details: section.details,
            ) ==
            ReservationStatus.available;
      });
    });

    return hasAvailable
        ? ReservationStatus.available
        : ReservationStatus.unavailable;
  }

  /// 목록에 예약 가능한 장소가 있는지 확인
  static bool hasAnyAvailablePlaces(List<FetchPlacesResponse> places) {
    return places.any((place) {
      if (place.reservationData == null || place.reservationData!.isEmpty) {
        return false;
      }

      return place.reservationData!.any((section) {
        return getReservationStatus(
              canReservation: section.canReservation,
              details: section.details,
            ) ==
            ReservationStatus.available;
      });
    });
  }

  /// 모든 장소가 데이터 수집 안됨 상태인지 확인
  static bool areAllPlacesNotCollected(List<FetchPlacesResponse> places) {
    if (places.isEmpty) {
      return true;
    }

    return places.every((place) {
      if (place.reservationData == null || place.reservationData!.isEmpty) {
        return true;
      }

      return place.reservationData!.every((section) {
        return getReservationStatus(
              canReservation: section.canReservation,
              details: section.details,
            ) ==
            ReservationStatus.notCollected;
      });
    });
  }
}
