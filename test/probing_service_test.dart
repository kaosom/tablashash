import 'package:flutter_test/flutter_test.dart';
import 'package:tablashash/services/probing_service.dart';
import 'package:tablashash/models/hash_table.dart';

void main() {
  group('ProbingService Tests', () {
    late HashTable table;

    setUp(() {
      table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.linearProbing,
      );
    });

    test('Insert single element should succeed', () {
      final result = ProbingService.insert(table, 'omar', '5529842106');
      
      expect(result.found, true);
      expect(result.finalIndex, 1);
      expect(result.probes, 1);
      expect(result.entry?.key, 'omar');
      expect(result.entry?.value, '5529842106');
    });

    test('Insert collision should use linear probing', () {
      ProbingService.insert(table, 'omar', '5529842106');
      final result = ProbingService.insert(table, 'ramo', '4400012345');
      
      expect(result.found, true);
      expect(result.finalIndex, 2);
      expect(result.probes, 2);
      expect(result.entry?.key, 'ramo');
      expect(result.entry?.value, '4400012345');
    });

    test('Search existing element should find it', () {
      ProbingService.insert(table, 'omar', '5529842106');
      final result = ProbingService.search(table, 'omar');
      
      expect(result.found, true);
      expect(result.finalIndex, 1);
      expect(result.probes, 1);
      expect(result.entry?.key, 'omar');
      expect(result.entry?.value, '5529842106');
    });

    test('Search non-existing element should not find it', () {
      final result = ProbingService.search(table, 'nonexistent');
      
      expect(result.found, false);
      expect(result.probes, 1);
      expect(result.entry, null);
    });

    test('Search after collision should find correct element', () {
      ProbingService.insert(table, 'omar', '5529842106');
      ProbingService.insert(table, 'ramo', '4400012345');
      
      final result1 = ProbingService.search(table, 'omar');
      final result2 = ProbingService.search(table, 'ramo');
      
      expect(result1.found, true);
      expect(result1.finalIndex, 1);
      expect(result1.entry?.key, 'omar');
      
      expect(result2.found, true);
      expect(result2.finalIndex, 2);
      expect(result2.entry?.key, 'ramo');
    });

    test('Delete existing element should succeed', () {
      ProbingService.insert(table, 'omar', '5529842106');
      final result = ProbingService.delete(table, 'omar');
      
      expect(result.found, true);
      expect(result.finalIndex, 1);
      expect(result.probes, 1);
    });

    test('Delete non-existing element should not find it', () {
      final result = ProbingService.delete(table, 'nonexistent');
      
      expect(result.found, false);
      expect(result.probes, 1);
    });

    test('Insert after delete should use tombstone slot', () {
      ProbingService.insert(table, 'omar', '5529842106');
      ProbingService.delete(table, 'omar');
      
      final result = ProbingService.insert(table, 'newkey', '1234567890');
      
      expect(result.found, true);
      expect(result.finalIndex, 1);
      expect(result.probes, 1);
      expect(result.entry?.key, 'newkey');
    });

    test('Update existing element should succeed', () {
      ProbingService.insert(table, 'omar', '5529842106');
      final result = ProbingService.insert(table, 'omar', '9999999999');
      
      expect(result.found, true);
      expect(result.finalIndex, 1);
      expect(result.probes, 1);
      expect(result.entry?.value, '9999999999');
    });

    test('Linear probing should wrap around table', () {
      for (int i = 0; i < 9; i++) {
        ProbingService.insert(table, 'key$i', 'value$i');
      }
      
      final result = ProbingService.insert(table, 'lastkey', 'lastvalue');
      
      expect(result.found, true);
      expect(result.finalIndex, 9);
    });

    test('Full table should throw exception', () {
      for (int i = 0; i < 10; i++) {
        ProbingService.insert(table, 'key$i', 'value$i');
      }
      
      expect(
        () => ProbingService.insert(table, 'overflow', 'value'),
        throwsException,
      );
    });
  });
}
