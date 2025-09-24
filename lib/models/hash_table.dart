import 'bucket.dart';

enum HashFunction {
  asciiSum,
  positionWeighted,
}

enum CollisionMethod {
  linearProbing,
  chaining,
}

class HashTable {
  final List<Bucket> buckets;
  final int size;
  final HashFunction hashFunction;
  final CollisionMethod collisionMethod;
  final double loadFactorThreshold;
  final int collisionThreshold; // Nuevo: umbral de colisiones para rehashing automático

  HashTable({
    required this.size,
    required this.hashFunction,
    required this.collisionMethod,
    this.loadFactorThreshold = 0.7,
    this.collisionThreshold = 3, // Rehashing automático después de 3 colisiones en el mismo índice
  }) : buckets = List.generate(size, (index) => Bucket(index: index));

  int get itemCount {
    int count = 0;
    for (final bucket in buckets) {
      if (collisionMethod == CollisionMethod.linearProbing) {
        for (final entry in bucket.entries) {
          if (!entry.isTombstone) count++;
        }
      } else {
        count += bucket.length;
      }
    }
    return count;
  }

  double get loadFactor => itemCount / size;

  bool get shouldRehash => loadFactor > loadFactorThreshold;

  // Nuevo: detecta si hay colisiones repetidas que requieren rehashing
  bool get shouldRehashByCollisions {
    if (collisionMethod == CollisionMethod.linearProbing) {
      // Para linear probing, contar elementos que no están en su índice original
      int displacedElements = 0;
      for (int i = 0; i < buckets.length; i++) {
        final bucket = buckets[i];
        if (bucket.isNotEmpty) {
          final entry = bucket.entries.first;
          if (!entry.isTombstone) {
            // Calcular el índice original de este elemento
            final originalIndex = _calculateOriginalIndex(entry.key);
            if (originalIndex != i) {
              displacedElements++;
            }
          }
        }
      }
      return displacedElements >= collisionThreshold;
    } else {
      // Para chaining, verificar si alguna cadena es muy larga
      return maxChainLength >= collisionThreshold;
    }
  }

  // Método auxiliar para calcular el índice original de una clave
  int _calculateOriginalIndex(String key) {
    final asciiValues = key.codeUnits;
    int sum;
    
    if (hashFunction == HashFunction.asciiSum) {
      sum = asciiValues.fold(0, (a, b) => a + b);
    } else {
      // Position weighted
      final weightedValues = <int>[];
      for (int i = 0; i < asciiValues.length; i++) {
        final weight = asciiValues.length - i;
        weightedValues.add(asciiValues[i] * weight);
      }
      sum = weightedValues.fold(0, (a, b) => a + b);
    }
    
    return sum % size;
  }

  int get maxChainLength {
    if (collisionMethod == CollisionMethod.linearProbing) return 1;
    return buckets.map((bucket) => bucket.length).fold(0, (a, b) => a > b ? a : b);
  }

  void clear() {
    for (final bucket in buckets) {
      bucket.clear();
    }
  }

  @override
  String toString() {
    return 'HashTable(size: $size, items: $itemCount, loadFactor: ${loadFactor.toStringAsFixed(2)})';
  }
}
