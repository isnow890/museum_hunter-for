/// 이미지의 저장 유형을 정의하는 열거형(enum)입니다.
enum StoredType {
  /// 이미지가 서버에 업로드되어 있음을 나타냅니다.
  uploaded,
  /// 이미지가 기기의 로컬 저장소에 있음을 나타냅니다.
  local,
}

/// 사용자가 선택한 이미지의 경로와 저장 유형을 관리하는 모델 클래스입니다.
///
/// 이미지가 네트워크에서 가져온 것인지, 아니면 기기에서 직접 선택한 로컬 이미지인지
/// 구분하여 처리할 수 있도록 돕습니다.
class SelectedImagesModel {
  /// 이미지의 경로 (네트워크 URL 또는 로컬 파일 경로)
  final String? imagePath;
  /// 이미지의 저장 유형 (`StoredType` 열거형 사용)
  final StoredType storedType;

  /// `SelectedImagesModel`의 새 인스턴스를 생성합니다.
  SelectedImagesModel({required this.imagePath, required this.storedType});

  /// 네트워크 URL로부터 `SelectedImagesModel` 인스턴스를 생성하는 팩토리 생성자입니다.
  ///
  /// [imageUrl]은 서버에 업로드된 이미지의 URL입니다.
  factory SelectedImagesModel.fromNetwork({required String imageUrl}) {
    return SelectedImagesModel(
      imagePath: imageUrl,
      storedType: StoredType.uploaded,
    );
  }

  /// 로컬 파일 경로로부터 `SelectedImagesModel` 인스턴스를 생성하는 팩토리 생성자입니다.
  ///
  /// [imagePath]는 기기 내의 이미지 파일 경로입니다.
  factory SelectedImagesModel.fromLocal({required String imagePath}) {
    return SelectedImagesModel(
      imagePath: imagePath,
      storedType: StoredType.local,
    );
  }
}

