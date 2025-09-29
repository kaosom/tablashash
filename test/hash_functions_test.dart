import 'package:flutter_test/flutter_test.dart';
import 'package:tablashash/models/hash_table.dart';
import 'package:tablashash/services/hash_service.dart';

void main() {
  group('Hash functions', () {
    test('ASCII sum hash reproduces colisión omar/ramo con M=10', () {
      const m = 10;
      final h1Omar = HashService.calculateHash('omar', m, HashFunction.asciiSum);
      final h1Ramo = HashService.calculateHash('ramo', m, HashFunction.asciiSum);
      expect(h1Omar.sum, 431);
      expect(h1Omar.index, 1);
      expect(h1Ramo.sum, 431);
      expect(h1Ramo.index, 1);
    });

    test('Hash ponderado reduce colisiones para omar/ramo/arom', () {
      const m = 10;
      final o = HashService.calculateHash('omar', m, HashFunction.positionWeighted);
      final r = HashService.calculateHash('ramo', m, HashFunction.positionWeighted);
      final a = HashService.calculateHash('arom', m, HashFunction.positionWeighted);
      // Índices esperados con ponderado: 9, 6, 1
      expect(o.index, 9);
      expect(r.index, 6);
      expect(a.index, 1);
      // Deben diferir del hash simple que colisionaba en 1 (excepto arom que daba 1 también en ponderado)
      expect(o.index != 1, true);
      expect(r.index != 1, true);
    });

    test('Determinismo y rango', () {
      const m = 15;
      final a1 = HashService.calculateHash('sosa', m, HashFunction.asciiSum);
      final a2 = HashService.calculateHash('sosa', m, HashFunction.asciiSum);
      expect(a1.index, a2.index);
      expect(a1.index >= 0 && a1.index < m, true);
      final b = HashService.calculateHash('Sosa'.toLowerCase(), m, HashFunction.positionWeighted);
      expect(b.index >= 0 && b.index < m, true);
    });
  });
}


