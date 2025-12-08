import 'package:drift/drift.dart';

import '../local/library_database.dart';
import 'library_response.dart';

/// LibraryResponse를 Drift companion으로 변환하는 확장
extension LibraryResponseExtension on LibraryResponse {
  /// API 응답을 Drift companion으로 변환
  LibrariesCompanion toCompanion() {
    return LibrariesCompanion(
      serverId: Value(id),
      name: Value(name),
      code: Value(code),
      address: address != null ? Value(address!) : const Value.absent(),
      tel: tel != null ? Value(tel!) : const Value.absent(),
      fax: fax != null ? Value(fax!) : const Value.absent(),
      latitude: latitude != null ? Value(latitude!) : const Value.absent(),
      longitude: longitude != null ? Value(longitude!) : const Value.absent(),
      homepage: homepage != null ? Value(homepage!) : const Value.absent(),
      openHours: openHours != null ? Value(openHours!) : const Value.absent(),
      closedInfo:
          closedInfo != null ? Value(closedInfo!) : const Value.absent(),
      updatedAt: updatedAt != null ? Value(updatedAt!) : const Value.absent(),
    );
  }
}
