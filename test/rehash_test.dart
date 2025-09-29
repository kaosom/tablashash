import 'package:flutter_test/flutter_test.dart';
import 'package:tablashash/models/hash_table.dart';
import 'package:tablashash/services/chaining_service.dart';
import 'package:tablashash/services/probing_service.dart';
import 'package:tablashash/services/rehash_service.dart';

void main() {
  group('Rehashing', () {
    test('Rehash manual +5 y redistribución con probing', () {
      var table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.linearProbing,
      );
      // Inserta pares que colisionan en M=10
      ProbingService.insert(table, 'omar', '5529842106');
      ProbingService.insert(table, 'ramo', '4400012345');
      ProbingService.insert(table, 'arom', '3301951500');

      final result = RehashService.rehash(table, newSize: 15);
      table = result.newTable;

      // Todos existen tras rehash
      expect(ProbingService.search(table, 'omar').found, true);
      expect(ProbingService.search(table, 'ramo').found, true);
      expect(ProbingService.search(table, 'arom').found, true);
    });

    test('Rehash manual +5 y redistribución con chaining', () {
      var table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.chaining,
      );
      ChainingService.insert(table, 'omar', '5529842106');
      ChainingService.insert(table, 'ramo', '4400012345');
      ChainingService.insert(table, 'arom', '3301951500');

      final result = RehashService.rehash(table, newSize: 15);
      table = result.newTable;

      // Todos existen tras rehash y, si caen juntos, comparten lista
      expect(ChainingService.search(table, 'omar').found, true);
      expect(ChainingService.search(table, 'ramo').found, true);
      expect(ChainingService.search(table, 'arom').found, true);
    });
  });
}


