import '../models/entry.dart';
import '../models/hash_table.dart';
import 'hash_service.dart';

class ChainingResult {
  final int bucketIndex;
  final List<int> traversalPath;
  final bool found;
  final Entry? entry;
  final int steps;

  ChainingResult({
    required this.bucketIndex,
    required this.traversalPath,
    required this.found,
    this.entry,
    required this.steps,
  });
}

class ChainingService {
  static ChainingResult insert(HashTable table, String key, String value) {
    final calculation = HashService.calculateHash(key, table.size, table.hashFunction);
    final bucket = table.buckets[calculation.index];
    final traversalPath = <int>[];
    int steps = 0;

    for (int i = 0; i < bucket.entries.length; i++) {
      traversalPath.add(i);
      steps++;
      if (bucket.entries[i].key == key) {
        bucket.entries[i] = Entry(key: key, value: value);
        return ChainingResult(
          bucketIndex: calculation.index,
          traversalPath: traversalPath,
          found: true,
          entry: Entry(key: key, value: value),
          steps: steps,
        );
      }
    }

    bucket.addEntry(Entry(key: key, value: value));
    traversalPath.add(bucket.entries.length - 1);
    steps++;

    return ChainingResult(
      bucketIndex: calculation.index,
      traversalPath: traversalPath,
      found: true,
      entry: Entry(key: key, value: value),
      steps: steps,
    );
  }

  static ChainingResult search(HashTable table, String key) {
    final calculation = HashService.calculateHash(key, table.size, table.hashFunction);
    final bucket = table.buckets[calculation.index];
    final traversalPath = <int>[];
    int steps = 0;

    for (int i = 0; i < bucket.entries.length; i++) {
      traversalPath.add(i);
      steps++;
      if (bucket.entries[i].key == key) {
        return ChainingResult(
          bucketIndex: calculation.index,
          traversalPath: traversalPath,
          found: true,
          entry: bucket.entries[i],
          steps: steps,
        );
      }
    }

    return ChainingResult(
      bucketIndex: calculation.index,
      traversalPath: traversalPath,
      found: false,
      steps: steps,
    );
  }

  static ChainingResult delete(HashTable table, String key) {
    final searchResult = search(table, key);
    
    if (searchResult.found) {
      final bucket = table.buckets[searchResult.bucketIndex];
      bucket.removeEntry(key);
    }

    return searchResult;
  }
}
