import 'hash_table.dart';

class HashCalculation {
  final String key;
  final List<int> asciiValues;
  final int sum;
  final int index;
  final HashFunction hashFunction;
  final List<int>? positionWeights;
  final List<int>? weightedValues;

  HashCalculation({
    required this.key,
    required this.asciiValues,
    required this.sum,
    required this.index,
    required this.hashFunction,
    this.positionWeights,
    this.weightedValues,
  });

  @override
  String toString() {
    if (hashFunction == HashFunction.asciiSum) {
      return '$key: ${asciiValues.join(' + ')} = $sum; $sum % ${asciiValues.length} = $index';
    } else {
      final weighted = weightedValues ?? [];
      return '$key: ${weighted.join(' + ')} = $sum; $sum % ${asciiValues.length} = $index';
    }
  }
}
