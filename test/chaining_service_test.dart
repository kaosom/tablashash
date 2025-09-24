import 'package:flutter_test/flutter_test.dart';
import 'package:tablashash/services/chaining_service.dart';
import 'package:tablashash/models/hash_table.dart';

void main() {
  group('ChainingService Tests', () {
    late HashTable table;

    setUp(() {
      table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.chaining,
      );
    });

    test('Insert single element should succeed', () {
      final result = ChainingService.insert(table, 'omar', '5529842106');
      
      expect(result.found, true);
      expect(result.bucketIndex, 1);
      expect(result.steps, 1);
      expect(result.entry?.key, 'omar');
      expect(result.entry?.value, '5529842106');
    });

    test('Insert collision should add to chain', () {
      ChainingService.insert(table, 'omar', '5529842106');
      final result = ChainingService.insert(table, 'ramo', '4400012345');
      
      expect(result.found, true);
      expect(result.bucketIndex, 1);
      expect(result.steps, 2);
      expect(result.entry?.key, 'ramo');
      expect(result.entry?.value, '4400012345');
      
      final bucket = table.buckets[1];
      expect(bucket.length, 2);
      expect(bucket.entries[0].key, 'omar');
      expect(bucket.entries[1].key, 'ramo');
    });

    test('Search existing element should find it', () {
      ChainingService.insert(table, 'omar', '5529842106');
      final result = ChainingService.search(table, 'omar');
      
      expect(result.found, true);
      expect(result.bucketIndex, 1);
      expect(result.steps, 1);
      expect(result.entry?.key, 'omar');
      expect(result.entry?.value, '5529842106');
    });

    test('Search non-existing element should not find it', () {
      final result = ChainingService.search(table, 'nonexistent');
      
      expect(result.found, false);
      expect(result.steps, 0);
      expect(result.entry, null);
    });

    test('Search in chain should find correct element', () {
      ChainingService.insert(table, 'omar', '5529842106');
      ChainingService.insert(table, 'ramo', '4400012345');
      
      final result1 = ChainingService.search(table, 'omar');
      final result2 = ChainingService.search(table, 'ramo');
      
      expect(result1.found, true);
      expect(result1.bucketIndex, 1);
      expect(result1.steps, 1);
      expect(result1.entry?.key, 'omar');
      
      expect(result2.found, true);
      expect(result2.bucketIndex, 1);
      expect(result2.steps, 2);
      expect(result2.entry?.key, 'ramo');
    });

    test('Delete existing element should succeed', () {
      ChainingService.insert(table, 'omar', '5529842106');
      final result = ChainingService.delete(table, 'omar');
      
      expect(result.found, true);
      expect(result.bucketIndex, 1);
      expect(result.steps, 1);
      
      final bucket = table.buckets[1];
      expect(bucket.length, 0);
    });

    test('Delete non-existing element should not find it', () {
      final result = ChainingService.delete(table, 'nonexistent');
      
      expect(result.found, false);
      expect(result.steps, 0);
    });

    test('Delete from chain should remove correct element', () {
      ChainingService.insert(table, 'omar', '5529842106');
      ChainingService.insert(table, 'ramo', '4400012345');
      
      final result = ChainingService.delete(table, 'omar');
      
      expect(result.found, true);
      expect(result.bucketIndex, 1);
      expect(result.steps, 1);
      
      final bucket = table.buckets[1];
      expect(bucket.length, 1);
      expect(bucket.entries[0].key, 'ramo');
    });

    test('Update existing element should succeed', () {
      ChainingService.insert(table, 'omar', '5529842106');
      final result = ChainingService.insert(table, 'omar', '9999999999');
      
      expect(result.found, true);
      expect(result.bucketIndex, 1);
      expect(result.steps, 1);
      expect(result.entry?.value, '9999999999');
      
      final bucket = table.buckets[1];
      expect(bucket.length, 1);
      expect(bucket.entries[0].value, '9999999999');
    });

    test('Multiple collisions should create longer chains', () {
      ChainingService.insert(table, 'omar', '5529842106');
      ChainingService.insert(table, 'ramo', '4400012345');
      ChainingService.insert(table, 'arom', '3301951500');
      
      final bucket = table.buckets[1];
      expect(bucket.length, 2);
      
      final bucket7 = table.buckets[7];
      expect(bucket7.length, 1);
      expect(bucket7.entries[0].key, 'arom');
    });

    test('Search in long chain should count steps correctly', () {
      for (int i = 0; i < 5; i++) {
        ChainingService.insert(table, 'key$i', 'value$i');
      }
      
      final result = ChainingService.search(table, 'key4');
      
      expect(result.found, true);
      expect(result.steps, 5);
    });
  });
}
