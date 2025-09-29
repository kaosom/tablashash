import 'package:flutter_test/flutter_test.dart';
import 'package:tablashash/models/hash_table.dart';
import 'package:tablashash/services/probing_service.dart';
import 'package:tablashash/services/chaining_service.dart';

void main() {
  group('Auto Rehash Tests', () {
    test('Linear Probing: Auto rehash when collision threshold reached', () {
      final table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.linearProbing,
        collisionThreshold: 3, // Rehashing después de 3 colisiones
      );

      // Insertar elementos que causen colisiones en el mismo índice
      // omar, ramo, arom todos van al índice 1 con Hash #1
      ProbingService.insert(table, 'omar', '5529842106'); // índice 1
      ProbingService.insert(table, 'ramo', '4400012345'); // colisión -> índice 2
      ProbingService.insert(table, 'arom', '3301951500'); // colisión -> índice 3
      
      // Verificar que hay 3 elementos desplazados (no en su índice original)
      expect(table.shouldRehashByCollisions, true);
      
      // Verificar que el load factor no es el que activa el rehashing
      expect(table.loadFactor, 0.3); // 3/10 = 0.3 < 0.7
      expect(table.shouldRehash, false); // No se activa por load factor
    });

    test('Chaining: Auto rehash when chain length threshold reached', () {
      final table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.chaining,
        collisionThreshold: 3, // Rehashing después de cadena de 3 elementos
      );

      // Insertar elementos que causen colisiones en el mismo bucket
      ChainingService.insert(table, 'omar', '5529842106'); // bucket 1
      ChainingService.insert(table, 'ramo', '4400012345'); // bucket 1 (colisión)
      ChainingService.insert(table, 'arom', '3301951500'); // bucket 1 (colisión)
      
      // Verificar que la cadena más larga es 3
      expect(table.maxChainLength, 3);
      expect(table.shouldRehashByCollisions, true);
    });

    test('Linear Probing: No auto rehash when threshold not reached', () {
      final table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.linearProbing,
        collisionThreshold: 3,
      );

      // Insertar solo 2 elementos que causen colisiones
      ProbingService.insert(table, 'omar', '5529842106'); // índice 1
      ProbingService.insert(table, 'ramo', '4400012345'); // colisión -> índice 2
      
      // Solo 1 elemento desplazado (ramo), no alcanza el threshold
      expect(table.shouldRehashByCollisions, false);
    });

    test('Chaining: No auto rehash when chain length below threshold', () {
      final table = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.chaining,
        collisionThreshold: 3,
      );

      // Insertar solo 2 elementos en el mismo bucket
      ChainingService.insert(table, 'omar', '5529842106'); // bucket 1
      ChainingService.insert(table, 'ramo', '4400012345'); // bucket 1 (colisión)
      
      // Cadena de longitud 2, no alcanza el threshold
      expect(table.maxChainLength, 2);
      expect(table.shouldRehashByCollisions, false);
    });

    test('Position Weighted Hash: Different collision pattern', () {
      final table = HashTable(
        size: 10,
        hashFunction: HashFunction.positionWeighted,
        collisionMethod: CollisionMethod.linearProbing,
        collisionThreshold: 3,
      );

      // Con Hash #2, omar, ramo, arom van a índices diferentes
      // omar -> índice 9, ramo -> índice 6, arom -> índice 1
      ProbingService.insert(table, 'omar', '5529842106'); // índice 9
      ProbingService.insert(table, 'ramo', '4400012345'); // índice 6
      ProbingService.insert(table, 'arom', '3301951500'); // índice 1
      
      // No hay colisiones, todos están en su índice original
      expect(table.shouldRehashByCollisions, false);
    });

    test('Collision threshold is configurable', () {
      final table1 = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.linearProbing,
        collisionThreshold: 2, // Threshold más bajo
      );

      final table2 = HashTable(
        size: 10,
        hashFunction: HashFunction.asciiSum,
        collisionMethod: CollisionMethod.linearProbing,
        collisionThreshold: 5, // Threshold más alto
      );

      // Insertar 3 elementos que causen colisiones
      ProbingService.insert(table1, 'omar', '5529842106');
      ProbingService.insert(table1, 'ramo', '4400012345');
      ProbingService.insert(table1, 'arom', '3301951500');

      ProbingService.insert(table2, 'omar', '5529842106');
      ProbingService.insert(table2, 'ramo', '4400012345');
      ProbingService.insert(table2, 'arom', '3301951500');

      // Tabla 1 debería activar rehashing (threshold 2)
      expect(table1.shouldRehashByCollisions, true);
      
      // Tabla 2 no debería activar rehashing (threshold 5)
      expect(table2.shouldRehashByCollisions, false);
    });
  });
}


