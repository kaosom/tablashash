import 'package:flutter_test/flutter_test.dart';
import 'package:tablashash/models/hash_table.dart';
import 'package:tablashash/services/probing_service.dart';
import 'package:tablashash/services/hash_service.dart';

void main() {
  group('Linear Probing', () {
    HashTable table() => HashTable(
          size: 10,
          hashFunction: HashFunction.asciiSum,
          collisionMethod: CollisionMethod.linearProbing,
        );

    test('Inserción con colisión no sobrescribe, usa siguiente slot', () {
      final t = table();
      final iO = HashService.calculateHash('omar', t.size, t.hashFunction).index; // 1
      final iR = HashService.calculateHash('ramo', t.size, t.hashFunction).index; // 1
      expect(iO, iR);

      final r1 = ProbingService.insert(t, 'omar', '5529842106');
      final r2 = ProbingService.insert(t, 'ramo', '4400012345');
      expect(r1.finalIndex, iO);
      expect(r2.finalIndex, (iO + 1) % t.size);
    });

    test('Search sondea detrás de tombstone', () {
      final t = table();
      ProbingService.insert(t, 'omar', '5529842106');
      ProbingService.insert(t, 'ramo', '4400012345');
      // delete omar -> tombstone en índice base
      ProbingService.delete(t, 'omar');
      final res = ProbingService.search(t, 'ramo');
      expect(res.found, true);
    });

    test('Wrap-around ((i+1) % M)', () {
      final t = table();
      // Fuerza a llenar cerca del final para envolver
      for (final k in ['a','b','c','d','e']) {
        ProbingService.insert(t, k, k);
      }
      // Claves que colisionan y empujan a envolver
      ProbingService.insert(t, 'omar', '1');
      ProbingService.insert(t, 'ramo', '2');
      final r2 = ProbingService.search(t, 'ramo');
      expect(r2.found, true);
      expect(r2.finalIndex >= 0 && r2.finalIndex < t.size, true);
    });

    test('Duplicados actualizan valor', () {
      final t = table();
      ProbingService.insert(t, 'omar', '1');
      ProbingService.insert(t, 'omar', '2');
      final r = ProbingService.search(t, 'omar');
      expect(r.found, true);
      expect(r.entry!.value, '2');
    });

    test('Tabla llena lanza excepción', () {
      final t = table();
      for (int i = 0; i < t.size; i++) {
        ProbingService.insert(t, 'k$i', '$i');
      }
      expect(() => ProbingService.insert(t, 'extra', 'x'), throwsException);
    });
  });
}


