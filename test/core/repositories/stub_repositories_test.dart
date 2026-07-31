import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/names_repository.dart';
import 'package:noor/core/repositories/refrains_repository.dart';
import 'package:noor/core/repositories/surahs_repository.dart';

/// Trivial coverage for the stub repositories — real implementations and
/// real tests arrive with content seeding (TRACKER Sprint 4).
void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('NamesRepository.getAllNames stub returns empty list', () async {
    expect(await NamesRepository(db).getAllNames(), isEmpty);
  });

  test('RefrainsRepository.getRefrainsByGroup stub returns empty list',
      () async {
    expect(await RefrainsRepository(db).getRefrainsByGroup(1), isEmpty);
  });

  test('SurahsRepository.getSurahById stub returns null', () async {
    expect(await SurahsRepository(db).getSurahById(1), isNull);
  });
}
