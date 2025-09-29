import 'package:flutter_test/flutter_test.dart';
import 'package:tablashash/models/hash_table.dart';
import 'package:tablashash/services/chaining_service.dart';
import 'package:tablashash/services/hash_service.dart';

void main() {
  group('Separate Chaining', () {
    HashTable table() => HashTable(
          size: 10,
          hashFunction: HashFunction.asciiSum,
          collisionMethod: CollisionMethod.chaining,
        );

    test('Inserción con colisión agrega dos nodos en el mismo bucket', () {
      final t = table();
      final idx = HashService.calculateHash('omar', t.size, t.hashFunction).index; // 1
      ChainingService.insert(t, 'omar', '5529842106');
      ChainingService.insert(t, 'ramo', '4400012345');
      expect(t.buckets[idx].entries.length, 2);
    });

    test('Search y delete dentro del bucket', () {
      final t = table();
      final idx = HashService.calculateHash('omar', t.size, t.hashFunction).index;
      ChainingService.insert(t, 'omar', '1');
      ChainingService.insert(t, 'ramo', '2');
      final found = ChainingService.search(t, 'ramo');
      expect(found.found, true);
      expect(found.entry!.value, '2');
      final del = ChainingService.delete(t, 'omar');
      expect(del.found, true);
      expect(t.buckets[idx].entries.any((e) => e.key == 'omar'), false);
      expect(t.buckets[idx].entries.any((e) => e.key == 'ramo'), true);
    });

    test('Actualizar valor si la key ya existe', () {
      final t = table();
      final idx = HashService.calculateHash('omar', t.size, t.hashFunction).index;
      ChainingService.insert(t, 'omar', '1');
      ChainingService.insert(t, 'omar', '2');
      expect(t.buckets[idx].entries.length, 1);
      expect(t.buckets[idx].entries.first.value, '2');
    });
  });
}


