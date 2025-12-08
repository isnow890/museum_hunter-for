import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'library_database.g.dart';

/// 도서관 테이블 정의
class Libraries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get serverId => integer().unique()(); // 서버 원본 ID
  TextColumn get name => text()();
  TextColumn get code => text()();
  TextColumn get address => text().nullable()();
  TextColumn get tel => text().nullable()();
  TextColumn get fax => text().nullable()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get homepage => text().nullable()();
  TextColumn get openHours => text().nullable()();
  TextColumn get closedInfo => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

@DriftDatabase(tables: [Libraries])
class LibraryDatabase extends _$LibraryDatabase {
  LibraryDatabase._() : super(_openConnection());

  static LibraryDatabase? _instance;
  static LibraryDatabase get instance {
    _instance ??= LibraryDatabase._();
    return _instance!;
  }

  factory LibraryDatabase() => instance;

  @override
  int get schemaVersion => 1;

  /// 모든 도서관 조회
  Future<List<Library>> getAllLibraries() => select(libraries).get();

  /// 모든 도서관 실시간 조회 (Stream)
  Stream<List<Library>> watchAllLibraries() => select(libraries).watch();

  /// 마지막 업데이트 날짜 조회
  Future<DateTime?> getLastUpdatedDate() async {
    final query = selectOnly(libraries)
      ..addColumns([libraries.updatedAt])
      ..orderBy([OrderingTerm.desc(libraries.updatedAt)])
      ..limit(1);

    final result = await query.getSingleOrNull();
    return result?.read(libraries.updatedAt);
  }

  /// 도서관 전체 저장 (초기 동기화)
  Future<void> saveAllLibraries(List<LibrariesCompanion> companions) async {
    await batch((batch) {
      batch.insertAll(libraries, companions, mode: InsertMode.insertOrReplace);
    });
  }

  /// 도서관 업데이트 또는 삽입 (증분 동기화)
  Future<void> upsertLibraries(List<LibrariesCompanion> companions) async {
    await batch((batch) {
      batch.insertAll(libraries, companions, mode: InsertMode.insertOrReplace);
    });
  }

  /// 도서관 이름으로 검색
  Future<List<Library>> searchLibraries(String query) async {
    return (select(libraries)..where(
          (tbl) => tbl.name.like('%$query%') | tbl.address.like('%$query%'),
        ))
        .get();
  }

  /// 근처 도서관 검색 (위도/경도 기반)
  Future<List<Library>> searchNearbyLibraries({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  }) async {
    // 간단한 바운딩 박스 방식 (정확한 거리는 앱에서 계산)
    final latDelta = radiusKm / 111.0; // 대략 1도 = 111km
    final lonDelta = radiusKm / (111.0 * 0.9); // 한국 위도 기준 보정

    return (select(libraries)..where(
          (tbl) =>
              tbl.latitude.isBetweenValues(
                latitude - latDelta,
                latitude + latDelta,
              ) &
              tbl.longitude.isBetweenValues(
                longitude - lonDelta,
                longitude + lonDelta,
              ),
        ))
        .get();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'libraries.sqlite'));
    return NativeDatabase(file);
  });
}
