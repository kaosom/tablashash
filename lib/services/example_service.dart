import '../models/entry.dart';

class ExampleService {
  static const List<Map<String, String>> predefinedExamples = [
    {'key': 'omar', 'value': '5529842106'},
    {'key': 'ramo', 'value': '4400012345'},
    {'key': 'arom', 'value': '3301951500'},
  ];

  static List<Entry> getExampleEntries() {
    return predefinedExamples.map((example) => Entry(
      key: example['key']!,
      value: example['value']!,
    )).toList();
  }

  static List<Map<String, String>> generateRandomExamples(int count) {
    final random = DateTime.now().millisecondsSinceEpoch;
    final examples = <Map<String, String>>[];
    
    for (int i = 0; i < count; i++) {
      final key = _generateRandomKey(random + i);
      final value = _generateRandomValue(random + i);
      examples.add({'key': key, 'value': value});
    }
    
    return examples;
  }

  static String _generateRandomKey(int seed) {
    final random = seed % 1000000;
    final length = 3 + (random % 4);
    final chars = 'abcdefghijklmnopqrstuvwxyz';
    final key = StringBuffer();
    
    for (int i = 0; i < length; i++) {
      final charIndex = (random + i) % chars.length;
      key.write(chars[charIndex]);
    }
    
    return key.toString();
  }

  static String _generateRandomValue(int seed) {
    final random = seed % 10000000000;
    return random.toString().padLeft(10, '0');
  }

  static Map<String, String> getHashCalculationExplanation(String key, int tableSize) {
    final asciiValues = key.codeUnits;
    final sum = asciiValues.fold(0, (a, b) => a + b);
    final index = sum % tableSize;

    return {
      'key': key,
      'asciiValues': asciiValues.join(', '),
      'sum': sum.toString(),
      'index': index.toString(),
      'explanation': '${key}: ${asciiValues.join(' + ')} = $sum; $sum % $tableSize = $index',
    };
  }

  static Map<String, String> getPositionWeightedExplanation(String key, int tableSize) {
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

    return {
      'key': key,
      'asciiValues': asciiValues.join(', '),
      'positionWeights': positionWeights.join(', '),
      'weightedValues': weightedValues.join(', '),
      'sum': sum.toString(),
      'index': index.toString(),
      'explanation': '${key}: ${weightedValues.join(' + ')} = $sum; $sum % $tableSize = $index',
    };
  }
}
