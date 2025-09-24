import 'package:flutter_test/flutter_test.dart';
import 'package:tablashash/services/rehash_service.dart';
import 'package:tablashash/models/hash_table.dart';
import 'package:tablashash/services/probing_service.dart';
import 'package:tablashash/services/chaining_service.dart';

void main() {
  group('RehashService Tests', () {
    late HashTable table;

    setUp(() {
      table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.linearProbing,
      );
    });

    test('Rehash empty table should create new empty table', () {
      final result = RehashService.rehash(table, newSize: 15);
      
      expect(result.oldSize, 10);
      expect(result.newSize, 15);
      expect(result.newTable.size, 15);
      expect(result.newTable.itemCount, 0);
      expect(result.steps.length, 0);
    });

    test('Rehash with elements should preserve all data', () {
      ProbingService.insert(table, 'omar', '5529842106');
      ProbingService.insert(table, 'ramo', '4400012345');
      ProbingService.insert(table, 'arom', '3301951500');
      
      final result = RehashService.rehash(table, newSize: 15);
      
      expect(result.oldSize, 10);
      expect(result.newSize, 15);
      expect(result.newTable.size, 15);
      expect(result.newTable.itemCount, 3);
      expect(result.steps.length, 3);
    });

    test('Rehash should recalculate indices with new table size', () {
      ProbingService.insert(table, 'omar', '5529842106');
      
      final result = RehashService.rehash(table, newSize: 15);
      
      expect(result.steps.length, 1);
      final step = result.steps[0];
      expect(step.entry.key, 'omar');
      expect(step.oldIndex, 1);
      expect(step.newIndex, 11);
    });

    test('Rehash with linear probing should maintain probing behavior', () {
      table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.linearProbing,
      );
      
      ProbingService.insert(table, 'omar', '5529842106');
      ProbingService.insert(table, 'ramo', '4400012345');
      
      final result = RehashService.rehash(table, newSize: 15);
      
      expect(result.newTable.collisionMethod, CollisionMethod.linearProbing);
      expect(result.newTable.itemCount, 2);
    });

    test('Rehash with chaining should maintain chaining behavior', () {
      table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.chaining,
      );
      
      ChainingService.insert(table, 'omar', '5529842106');
      ChainingService.insert(table, 'ramo', '4400012345');
      
      final result = RehashService.rehash(table, newSize: 15);
      
      expect(result.newTable.collisionMethod, CollisionMethod.chaining);
      expect(result.newTable.itemCount, 2);
    });

    test('Rehash should preserve hash function', () {
      table = HashTable(
        size: 10,
        hashFunction: HashFunction.positionWeighted,
        collisionMethod: CollisionMethod.linearProbing,
      );
      
      ProbingService.insert(table, 'omar', '5529842106');
      
      final result = RehashService.rehash(table, newSize: 15);
      
      expect(result.newTable.hashFunction, HashFunction.positionWeighted);
    });

    test('Rehash with default size increase should add 5', () {
      ProbingService.insert(table, 'omar', '5529842106');
      
      final result = RehashService.rehash(table);
      
      expect(result.newSize, 15);
      expect(result.oldSize, 10);
    });

    test('Rehash should handle multiple elements correctly', () {
      for (int i = 0; i < 5; i++) {
        ProbingService.insert(table, 'key$i', 'value$i');
      }
      
      final result = RehashService.rehash(table, newSize: 20);
      
      expect(result.newTable.itemCount, 5);
      expect(result.steps.length, 5);
      
      for (final step in result.steps) {
        expect(step.entry.key.startsWith('key'), true);
        expect(step.entry.value.startsWith('value'), true);
      }
    });

    test('Rehash should maintain load factor threshold', () {
      final result = RehashService.rehash(table, newSize: 15);
      
      expect(result.newTable.loadFactorThreshold, table.loadFactorThreshold);
    });
  });
}
