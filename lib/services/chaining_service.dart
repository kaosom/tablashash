import '../models/entry.dart';
import '../models/hash_table.dart';
import '../models/operation_details.dart';
import 'hash_service.dart';

class ChainingResult {
  final int bucketIndex;
  final List<int> traversalPath;
  final bool found;
  final Entry? entry;
  final int steps;
  final List<CollisionStep> collisionSteps;

  ChainingResult({
    required this.bucketIndex,
    required this.traversalPath,
    required this.found,
    this.entry,
    required this.steps,
    required this.collisionSteps,
  });
}

class ChainingService {
  static ChainingResult insert(HashTable table, String key, String value) {
    final calculation = HashService.calculateHash(key, table.size, table.hashFunction);
    final bucket = table.buckets[calculation.index];
    final traversalPath = <int>[];
    final collisionSteps = <CollisionStep>[];
    int steps = 0;

    for (int i = 0; i < bucket.entries.length; i++) {
      traversalPath.add(i);
      steps++;
      if (bucket.entries[i].key == key) {
        collisionSteps.add(CollisionStep(
          stepNumber: steps,
          index: calculation.index,
          action: 'ACTUALIZAR',
          description: '¡Clave "${key}" ya existe! Encontrada en posición $i de la cadena. Actualizando valor...',
          isCollision: false,
          existingKey: bucket.entries[i].key,
          existingValue: bucket.entries[i].value,
          isTombstone: false,
        ));
        bucket.entries[i] = Entry(key: key, value: value);
        return ChainingResult(
          bucketIndex: calculation.index,
          traversalPath: traversalPath,
          found: true,
          entry: Entry(key: key, value: value),
          steps: steps,
          collisionSteps: collisionSteps,
        );
      }
    }

    collisionSteps.add(CollisionStep(
      stepNumber: steps + 1,
      index: calculation.index,
      action: 'AGREGAR',
      description: bucket.isNotEmpty 
          ? '¡COLISIÓN! El índice ${calculation.index} ya tiene elementos. Agregando "${key}" al final de la cadena.'
          : 'Agregando "${key}" como primer elemento en el índice ${calculation.index}.',
      isCollision: bucket.isNotEmpty,
      isTombstone: false,
    ));

    bucket.addEntry(Entry(key: key, value: value));
    traversalPath.add(bucket.entries.length - 1);
    steps++;

    return ChainingResult(
      bucketIndex: calculation.index,
      traversalPath: traversalPath,
      found: true,
      entry: Entry(key: key, value: value),
      steps: steps,
      collisionSteps: collisionSteps,
    );
  }

  static ChainingResult search(HashTable table, String key) {
    final calculation = HashService.calculateHash(key, table.size, table.hashFunction);
    final bucket = table.buckets[calculation.index];
    final traversalPath = <int>[];
    final collisionSteps = <CollisionStep>[];
    int steps = 0;

    for (int i = 0; i < bucket.entries.length; i++) {
      traversalPath.add(i);
      steps++;
      if (bucket.entries[i].key == key) {
        collisionSteps.add(CollisionStep(
          stepNumber: steps,
          index: calculation.index,
          action: 'ENCONTRADO',
          description: '¡Encontrado! El elemento "${key}" está en la posición $i de la cadena del índice ${calculation.index}.',
          isCollision: false,
          existingKey: bucket.entries[i].key,
          existingValue: bucket.entries[i].value,
          isTombstone: false,
        ));
        return ChainingResult(
          bucketIndex: calculation.index,
          traversalPath: traversalPath,
          found: true,
          entry: bucket.entries[i],
          steps: steps,
          collisionSteps: collisionSteps,
        );
      }
    }

    collisionSteps.add(CollisionStep(
      stepNumber: steps,
      index: calculation.index,
      action: 'NO_ENCONTRADO',
      description: 'El elemento "${key}" no se encontró en la cadena del índice ${calculation.index}.',
      isCollision: false,
      isTombstone: false,
    ));

    return ChainingResult(
      bucketIndex: calculation.index,
      traversalPath: traversalPath,
      found: false,
      steps: steps,
      collisionSteps: collisionSteps,
    );
  }

  static ChainingResult delete(HashTable table, String key) {
    final searchResult = search(table, key);
    
    if (searchResult.found) {
      final bucket = table.buckets[searchResult.bucketIndex];
      bucket.removeEntry(key);
      
      final updatedSteps = List<CollisionStep>.from(searchResult.collisionSteps);
      updatedSteps.add(CollisionStep(
        stepNumber: updatedSteps.length + 1,
        index: searchResult.bucketIndex,
        action: 'ELIMINAR',
        description: 'Elemento eliminado de la cadena',
        isCollision: false,
        existingKey: key,
        existingValue: searchResult.entry?.value,
        isTombstone: false,
      ));
      
      return ChainingResult(
        bucketIndex: searchResult.bucketIndex,
        traversalPath: searchResult.traversalPath,
        found: searchResult.found,
        entry: searchResult.entry,
        steps: searchResult.steps,
        collisionSteps: updatedSteps,
      );
    }

    return searchResult;
  }
}
