import '../models/entry.dart';
import '../models/hash_table.dart';
import 'hash_service.dart';

class RehashResult {
  final HashTable newTable;
  final List<RehashStep> steps;
  final int oldSize;
  final int newSize;

  RehashResult({
    required this.newTable,
    required this.steps,
    required this.oldSize,
    required this.newSize,
  });
}

class RehashStep {
  final Entry entry;
  final int oldIndex;
  final int newIndex;

  RehashStep({
    required this.entry,
    required this.oldIndex,
    required this.newIndex,
  });
}

class RehashService {
  static RehashResult rehash(HashTable table, {int? newSize}) {
    final targetSize = newSize ?? table.size + 5;
    final newTable = HashTable(
      size: targetSize,
      hashFunction: table.hashFunction,
      collisionMethod: table.collisionMethod,
      loadFactorThreshold: table.loadFactorThreshold,
      collisionThreshold: table.collisionThreshold,
    );

    final steps = <RehashStep>[];
    final allEntries = <Entry>[];

    for (final bucket in table.buckets) {
      for (final entry in bucket.entries) {
        if (!entry.isTombstone) {
          allEntries.add(entry);
        }
      }
    }

    for (final entry in allEntries) {
      final oldCalculation = HashService.calculateHash(entry.key, table.size, table.hashFunction);
      final newCalculation = HashService.calculateHash(entry.key, targetSize, table.hashFunction);
      
      steps.add(RehashStep(
        entry: entry,
        oldIndex: oldCalculation.index,
        newIndex: newCalculation.index,
      ));

      if (newTable.collisionMethod == CollisionMethod.linearProbing) {
        _insertWithProbing(newTable, entry);
      } else {
        _insertWithChaining(newTable, entry);
      }
    }

    return RehashResult(
      newTable: newTable,
      steps: steps,
      oldSize: table.size,
      newSize: targetSize,
    );
  }

  static void _insertWithProbing(HashTable table, Entry entry) {
    final calculation = HashService.calculateHash(entry.key, table.size, table.hashFunction);
    int currentIndex = calculation.index;
    int probes = 0;

    while (probes < table.size) {
      final bucket = table.buckets[currentIndex];
      
      if (bucket.isEmpty) {
        bucket.addEntry(entry);
        return;
      }

      final existingEntry = bucket.entries.first;
      if (existingEntry.key == entry.key || existingEntry.isTombstone) {
        bucket.entries[0] = entry;
        return;
      }

      currentIndex = (currentIndex + 1) % table.size;
      probes++;
    }
  }

  static void _insertWithChaining(HashTable table, Entry entry) {
    final calculation = HashService.calculateHash(entry.key, table.size, table.hashFunction);
    final bucket = table.buckets[calculation.index];
    
    for (int i = 0; i < bucket.entries.length; i++) {
      if (bucket.entries[i].key == entry.key) {
        bucket.entries[i] = entry;
        return;
      }
    }
    
    bucket.addEntry(entry);
  }
}
