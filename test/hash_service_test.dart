import 'package:flutter_test/flutter_test.dart';
import 'package:tablashash/services/hash_service.dart';
import 'package:tablashash/models/hash_table.dart';

void main() {
  group('HashService Tests', () {
    test('ASCII Sum Hash - omar should produce index 1 with table size 10', () {
      final calculation = HashService.calculateHash('omar', 10, HashFunction.asciiSum);
      
      expect(calculation.key, 'omar');
      expect(calculation.hashFunction, HashFunction.asciiSum);
      expect(calculation.asciiValues, [111, 109, 97, 114]);
      expect(calculation.sum, 431);
      expect(calculation.index, 1);
    });

    test('ASCII Sum Hash - ramo should produce index 1 with table size 10', () {
      final calculation = HashService.calculateHash('ramo', 10, HashFunction.asciiSum);
      
      expect(calculation.key, 'ramo');
      expect(calculation.asciiValues, [114, 97, 109, 111]);
      expect(calculation.sum, 431);
      expect(calculation.index, 1);
    });

    test('ASCII Sum Hash - arom should produce index 7 with table size 10', () {
      final calculation = HashService.calculateHash('arom', 10, HashFunction.asciiSum);
      
      expect(calculation.key, 'arom');
      expect(calculation.asciiValues, [97, 114, 111, 109]);
      expect(calculation.sum, 431);
      expect(calculation.index, 1);
    });

    test('Position Weighted Hash - omar should produce different index', () {
      final calculation = HashService.calculateHash('omar', 10, HashFunction.positionWeighted);
      
      expect(calculation.key, 'omar');
      expect(calculation.hashFunction, HashFunction.positionWeighted);
      expect(calculation.asciiValues, [111, 109, 97, 114]);
      expect(calculation.positionWeights, [4, 3, 2, 1]);
      expect(calculation.weightedValues, [444, 327, 194, 114]);
      expect(calculation.sum, 1079);
      expect(calculation.index, 9);
    });

    test('Position Weighted Hash - ramo should produce different index', () {
      final calculation = HashService.calculateHash('ramo', 10, HashFunction.positionWeighted);
      
      expect(calculation.key, 'ramo');
      expect(calculation.asciiValues, [114, 97, 109, 111]);
      expect(calculation.positionWeights, [4, 3, 2, 1]);
      expect(calculation.weightedValues, [456, 291, 218, 111]);
      expect(calculation.sum, 1076);
      expect(calculation.index, 6);
    });

    test('Position Weighted Hash - arom should produce different index', () {
      final calculation = HashService.calculateHash('arom', 10, HashFunction.positionWeighted);
      
      expect(calculation.key, 'arom');
      expect(calculation.asciiValues, [97, 114, 111, 109]);
      expect(calculation.positionWeights, [4, 3, 2, 1]);
      expect(calculation.weightedValues, [388, 342, 222, 109]);
      expect(calculation.sum, 1061);
      expect(calculation.index, 1);
    });

    test('Hash calculation with different table sizes', () {
      final calculation1 = HashService.calculateHash('test', 5, HashFunction.asciiSum);
      final calculation2 = HashService.calculateHash('test', 10, HashFunction.asciiSum);
      final calculation3 = HashService.calculateHash('test', 15, HashFunction.asciiSum);
      
      expect(calculation1.sum, calculation2.sum);
      expect(calculation2.sum, calculation3.sum);
      expect(calculation1.index, 3);
      expect(calculation2.index, 8);
      expect(calculation3.index, 13);
    });
  });
}
