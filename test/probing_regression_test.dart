import 'package:flutter_test/flutter_test.dart';
import 'package:tablashash/models/hash_table.dart';
import 'package:tablashash/services/probing_service.dart';

void main() {
  group('Probing regression tests', () {
    late HashTable table;

    setUp(() {
      table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.linearProbing,
      );
    });

    test('Search must skip tombstone and continue probing', () {
      ProbingService.insert(table, 'omar', '5529842106'); // index 1
      ProbingService.insert(table, 'ramo', '4400012345'); // collision -> index 2
      ProbingService.delete(table, 'omar'); // index 1 becomes tombstone

      final result = ProbingService.search(table, 'ramo');

      expect(result.found, true);
      expect(result.finalIndex, 2);
      expect(result.entry?.key, 'ramo');
    });

    test('Wrap-around probing still finds element after tombstone', () {
      // Force near-end position and wrap around
      // Keys chosen to land consecutively; ensure table size 10
      for (int i = 0; i < 9; i++) {
        ProbingService.insert(table, 'k$i', 'v$i');
      }
      // Delete one early slot to create tombstone and wrap search
      ProbingService.delete(table, 'k0');

      final result = ProbingService.search(table, 'k8');
      expect(result.found, true);
      expect(result.entry?.key, 'k8');
    });

    test('Duplicate insert updates value (no second entry)', () {
      ProbingService.insert(table, 'omar', '1');
      final upd = ProbingService.insert(table, 'omar', '2');
      expect(upd.found, true);
      expect(upd.entry?.value, '2');
    });

    test('Detect full table', () {
      for (int i = 0; i < 10; i++) {
        ProbingService.insert(table, 'key$i', 'val$i');
      }
      expect(() => ProbingService.insert(table, 'overflow', 'x'), throwsException);
    });
  });
}




