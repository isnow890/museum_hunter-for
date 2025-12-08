import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../models/regions.dart';

part 'region_database.g.dart';

/// 지역 테이블 정의
class Regions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get regionNo => integer()();
  TextColumn get description => text()();
}

/// 구/군 테이블 정의
class Districts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get regionNo => integer()();
  IntColumn get districtNo => integer()();
  TextColumn get districtName => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  DateTimeColumn get createdAt => dateTime()();
}

/// 지역 데이터 모델 (로컬 DB용)
class RegionData {
  final int id;
  final int regionNo;
  final String description;

  const RegionData({
    required this.id,
    required this.regionNo,
    required this.description,
  });
}

/// 구/군 데이터 모델 (로컬 DB용)
class DistrictData {
  final int id;
  final int regionNo;
  final int districtNo;
  final String districtName;
  final double latitude;
  final double longitude;
  final DateTime createdAt;

  const DistrictData({
    required this.id,
    required this.regionNo,
    required this.districtNo,
    required this.districtName,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
  });
}

@DriftDatabase(tables: [Regions, Districts])
class RegionDatabase extends _$RegionDatabase {
  RegionDatabase._() : super(_openConnection());

  static RegionDatabase? _instance;
  static RegionDatabase get instance {
    _instance ??= RegionDatabase._();
    return _instance!;
  }

  factory RegionDatabase() => instance;

  @override
  int get schemaVersion => 1;

  /// 모든 지역 조회
  Future<List<RegionData>> getAllRegions() async {
    final results = await select(regions).get();
    return results
        .map(
          (row) => RegionData(
            id: row.id,
            regionNo: row.regionNo,
            description: row.description,
          ),
        )
        .toList();
  }

  /// 모든 지역 실시간 조회 (Stream)
  Stream<List<RegionData>> watchAllRegions() {
    return select(regions).watch().map(
      (rows) => rows
          .map(
            (row) => RegionData(
              id: row.id,
              regionNo: row.regionNo,
              description: row.description,
            ),
          )
          .toList(),
    );
  }

  /// 지역 번호로 지역 조회
  Future<RegionData?> getRegionByNo(int regionNo) async {
    final query = select(regions)
      ..where((tbl) => tbl.regionNo.equals(regionNo));
    final result = await query.getSingleOrNull();
    if (result == null) return null;

    return RegionData(
      id: result.id,
      regionNo: result.regionNo,
      description: result.description,
    );
  }

  /// 지역에 속한 모든 구/군 조회
  Future<List<DistrictData>> getDistrictsByRegionNo(int regionNo) async {
    final query = select(districts)
      ..where((tbl) => tbl.regionNo.equals(regionNo));
    final results = await query.get();
    return results
        .map(
          (row) => DistrictData(
            id: row.id,
            regionNo: row.regionNo,
            districtNo: row.districtNo,
            districtName: row.districtName,
            latitude: row.latitude,
            longitude: row.longitude,
            createdAt: row.createdAt,
          ),
        )
        .toList();
  }

  /// 구/군 번호로 구/군 조회
  Future<DistrictData?> getDistrictByNo(int districtNo) async {
    final query = select(districts)
      ..where((tbl) => tbl.districtNo.equals(districtNo));
    final result = await query.getSingleOrNull();
    if (result == null) return null;

    return DistrictData(
      id: result.id,
      regionNo: result.regionNo,
      districtNo: result.districtNo,
      districtName: result.districtName,
      latitude: result.latitude,
      longitude: result.longitude,
      createdAt: result.createdAt,
    );
  }

  /// 마지막 업데이트 날짜 조회 (구/군 기준)
  Future<DateTime?> getLastUpdatedDate() async {
    final query = selectOnly(districts)
      ..addColumns([districts.createdAt])
      ..orderBy([OrderingTerm.desc(districts.createdAt)])
      ..limit(1);

    final result = await query.getSingleOrNull();
    return result?.read(districts.createdAt);
  }

  /// 지역 전체 저장 (초기 동기화)
  Future<void> saveAllRegions(List<FetchRegionResponse> regionData) async {
    await transaction(() async {
      // 기존 데이터 삭제
      await delete(regions).go();
      await delete(districts).go();

      // 새로운 지역 데이터 저장
      for (final region in regionData) {
        await into(regions).insert(
          RegionsCompanion.insert(
            regionNo: region.regionNo,
            description: region.description,
          ),
        );

        // 해당 지역의 구/군 데이터 저장
        for (final district in region.districts) {
          await into(districts).insert(
            DistrictsCompanion.insert(
              regionNo: region.regionNo,
              districtNo: district.districtNo,
              districtName: district.districtName,
              latitude: district.latitude,
              longitude: district.longitude,
              createdAt: DateTime.now(),
            ),
          );
        }
      }
    });
  }

  /// 지역 업데이트 또는 삽입 (증분 동기화)
  Future<void> upsertRegions(List<FetchRegionResponse> regionData) async {
    await transaction(() async {
      for (final region in regionData) {
        // 지역 정보 저장
        await into(regions).insertOnConflictUpdate(
          RegionsCompanion.insert(
            regionNo: region.regionNo,
            description: region.description,
          ),
        );

        // 해당 지역의 구/군 데이터 저장
        for (final district in region.districts) {
          await into(districts).insertOnConflictUpdate(
            DistrictsCompanion.insert(
              regionNo: region.regionNo,
              districtNo: district.districtNo,
              districtName: district.districtName,
              latitude: district.latitude,
              longitude: district.longitude,
              createdAt: DateTime.now(),
            ),
          );
        }
      }
    });
  }

  /// 2개월 이전 데이터가 있는지 또는 데이터가 없는지 확인
  Future<bool> shouldFetchRegions() async {
    final lastUpdated = await getLastUpdatedDate();
    if (lastUpdated == null) {
      return true; // 데이터가 없으면 무조건 가져오기
    }

    final twoMonthsAgo = DateTime.now().subtract(const Duration(days: 60));
    return lastUpdated.isBefore(twoMonthsAgo);
  }

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'regions.sqlite'));
      return NativeDatabase(file);
    });
  }
}
