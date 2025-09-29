import 'package:flutter_test/flutter_test.dart';
import 'package:tablashash/models/hash_table.dart';
import 'package:tablashash/services/probing_service.dart';
import 'package:tablashash/services/chaining_service.dart';
import 'package:tablashash/services/hash_service.dart';

void main() {
  test('Probing: claves distintas nunca se sobrescriben, ocupan slots distintos', () {
    final t = HashTable(size: 10, hashFunction: HashFunction.asciiSum, collisionMethod: CollisionMethod.linearProbing);
    final base = HashService.calculateHash('omar', t.size, t.hashFunction).index; // 1
    ProbingService.insert(t, 'omar', '5529842106');
    ProbingService.insert(t, 'ramo', '4400012345');
    expect(t.buckets[base].entries.first.key, 'omar');
    expect(t.buckets[(base + 1) % t.size].isNotEmpty, true);
    expect(t.buckets[(base + 1) % t.size].entries.first.key, isNot('omar'));
  });

  test('Chaining: claves distintas coexisten en la lista del mismo bucket', () {
    final t = HashTable(size: 10, hashFunction: HashFunction.asciiSum, collisionMethod: CollisionMethod.chaining);
    final base = HashService.calculateHash('omar', t.size, t.hashFunction).index; // 1
    ChainingService.insert(t, 'omar', '5529842106');
    ChainingService.insert(t, 'ramo', '4400012345');
    expect(t.buckets[base].entries.length, 2);
    expect(t.buckets[base].entries.any((e) => e.key == 'omar'), true);
    expect(t.buckets[base].entries.any((e) => e.key == 'ramo'), true);
  });
}


