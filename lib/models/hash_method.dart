import 'hash_table.dart';

enum HashMethod {
  asciiSumLinearProbing,
  asciiSumChaining,
  positionWeightedLinearProbing,
  positionWeightedChaining,
}

extension HashMethodExtension on HashMethod {
  String get displayName {
    switch (this) {
      case HashMethod.asciiSumLinearProbing:
        return 'Suma ASCII + Búsqueda Lineal';
      case HashMethod.asciiSumChaining:
        return 'Suma ASCII + Listas Enlazadas';
      case HashMethod.positionWeightedLinearProbing:
        return 'Pesos Posicionales + Búsqueda Lineal';
      case HashMethod.positionWeightedChaining:
        return 'Pesos Posicionales + Búsqueda Lineal + Rehashing Automático';
    }
  }

  String get shortName {
    switch (this) {
      case HashMethod.asciiSumLinearProbing:
        return 'Solución 1 - Linear Probing';
      case HashMethod.asciiSumChaining:
        return 'Solución 2 - Listas Enlazadas';
      case HashMethod.positionWeightedLinearProbing:
        return 'Solución 3 - Función Hash Mejorada';
      case HashMethod.positionWeightedChaining:
        return 'Solución 4 - Rehashing';
    }
  }

  String get description {
    switch (this) {
      case HashMethod.asciiSumLinearProbing:
        return 'Buscar la siguiente casilla disponible (evita descartar claves)';
      case HashMethod.asciiSumChaining:
        return 'Listas enlazadas por índice (agrega en la misma posición)';
      case HashMethod.positionWeightedLinearProbing:
        return 'Cambiar la función hash: pesos posicionales para mayor dispersión';
      case HashMethod.positionWeightedChaining:
        return 'Pesos posicionales + Búsqueda lineal + Rehashing automático';
    }
  }

  HashFunction get hashFunction {
    switch (this) {
      case HashMethod.asciiSumLinearProbing:
      case HashMethod.asciiSumChaining:
        return HashFunction.asciiSum;
      case HashMethod.positionWeightedLinearProbing:
      case HashMethod.positionWeightedChaining:
        return HashFunction.positionWeighted;
    }
  }

  CollisionMethod get collisionMethod {
    switch (this) {
      case HashMethod.asciiSumLinearProbing:
      case HashMethod.positionWeightedLinearProbing:
      case HashMethod.positionWeightedChaining:
        return CollisionMethod.linearProbing;
      case HashMethod.asciiSumChaining:
        return CollisionMethod.chaining;
    }
  }
}
