import '../models/entry.dart';
import '../models/hash_table.dart';
import 'hash_service.dart';

class ProbingResult {
  final int finalIndex;
  final List<int> probeSequence;
  final bool found;
  final Entry? entry;
  final int probes;

  ProbingResult({
    required this.finalIndex,
    required this.probeSequence,
    required this.found,
    this.entry,
    required this.probes,
  });
}

class ProbingService {
  static ProbingResult insert(HashTable table, String key, String value) {
    final calculation = HashService.calculateHash(key, table.size, table.hashFunction);
    final probeSequence = <int>[];
    int currentIndex = calculation.index;
    int probes = 0;

    while (probes < table.size) {
      probeSequence.add(currentIndex);
      final bucket = table.buckets[currentIndex];

      if (bucket.isEmpty) {
        bucket.addEntry(Entry(key: key, value: value));
        return ProbingResult(
          finalIndex: currentIndex,
          probeSequence: probeSequence,
          found: true,
          entry: Entry(key: key, value: value),
          probes: probes + 1,
        );
      }

      final existingEntry = bucket.entries.first;
      if (existingEntry.key == key) {
        bucket.entries[0] = Entry(key: key, value: value);
        return ProbingResult(
          finalIndex: currentIndex,
          probeSequence: probeSequence,
          found: true,
          entry: Entry(key: key, value: value),
          probes: probes + 1,
        );
      }

      if (existingEntry.isTombstone) {
        bucket.entries[0] = Entry(key: key, value: value);
        return ProbingResult(
          finalIndex: currentIndex,
          probeSequence: probeSequence,
          found: true,
          entry: Entry(key: key, value: value),
          probes: probes + 1,
        );
      }

      currentIndex = (currentIndex + 1) % table.size;
      probes++;
    }

    throw Exception('Tabla llena');
  }

  static ProbingResult search(HashTable table, String key) {
    final calculation = HashService.calculateHash(key, table.size, table.hashFunction);
    final probeSequence = <int>[];
    int currentIndex = calculation.index;
    int probes = 0;

    while (probes < table.size) {
      probeSequence.add(currentIndex);
      final bucket = table.buckets[currentIndex];

      if (bucket.isEmpty) {
        return ProbingResult(
          finalIndex: currentIndex,
          probeSequence: probeSequence,
          found: false,
          probes: probes + 1,
        );
      }

      final entry = bucket.entries.first;
      if (entry.key == key && !entry.isTombstone) {
        return ProbingResult(
          finalIndex: currentIndex,
          probeSequence: probeSequence,
          found: true,
          entry: entry,
          probes: probes + 1,
        );
      }

      // FIX: si es tombstone, no cortamos la búsqueda; continuamos sondeando
      if (entry.isTombstone) {
        currentIndex = (currentIndex + 1) % table.size;
        probes++;
        continue;
      }

      currentIndex = (currentIndex + 1) % table.size;
      probes++;
    }

    return ProbingResult(
      finalIndex: currentIndex,
      probeSequence: probeSequence,
      found: false,
      probes: probes,
    );
  }

  static ProbingResult delete(HashTable table, String key) {
    final searchResult = search(table, key);
    
    if (searchResult.found && searchResult.entry != null) {
      final bucket = table.buckets[searchResult.finalIndex];
      bucket.entries[0] = Entry(
        key: key,
        value: searchResult.entry!.value,
        isTombstone: true,
      );
    }

    return searchResult;
  }
}
