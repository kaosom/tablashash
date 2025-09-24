import '../models/hash_calculation.dart';
import '../models/hash_table.dart';

class HashService {
  static HashCalculation calculateHash(String key, int tableSize, HashFunction hashFunction) {
    if (hashFunction == HashFunction.asciiSum) {
      return _calculateAsciiSumHash(key, tableSize);
    } else {
      return _calculatePositionWeightedHash(key, tableSize);
    }
  }

  static HashCalculation _calculateAsciiSumHash(String key, int tableSize) {
    final asciiValues = key.codeUnits;
    final sum = asciiValues.fold(0, (a, b) => a + b);
    final index = sum % tableSize;

    return HashCalculation(
      key: key,
      asciiValues: asciiValues,
      sum: sum,
      index: index,
      hashFunction: HashFunction.asciiSum,
    );
  }

  static HashCalculation _calculatePositionWeightedHash(String key, int tableSize) {
    final asciiValues = key.codeUnits;
    final positionWeights = <int>[];
    final weightedValues = <int>[];

    for (int i = 0; i < asciiValues.length; i++) {
      final weight = asciiValues.length - i;
      positionWeights.add(weight);
      weightedValues.add(asciiValues[i] * weight);
    }

    final sum = weightedValues.fold(0, (a, b) => a + b);
    final index = sum % tableSize;

    return HashCalculation(
      key: key,
      asciiValues: asciiValues,
      sum: sum,
      index: index,
      hashFunction: HashFunction.positionWeighted,
      positionWeights: positionWeights,
      weightedValues: weightedValues,
    );
  }
}
