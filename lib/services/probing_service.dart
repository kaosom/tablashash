import '../models/entry.dart';
import '../models/hash_table.dart';
import '../models/operation_details.dart';
import 'hash_service.dart';

class ProbingResult {
  final int finalIndex;
  final List<int> probeSequence;
  final bool found;
  final Entry? entry;
  final int probes;
  final List<CollisionStep> collisionSteps;

  ProbingResult({
    required this.finalIndex,
    required this.probeSequence,
    required this.found,
    this.entry,
    required this.probes,
    required this.collisionSteps,
  });
}

class ProbingService {
  static ProbingResult insert(HashTable table, String key, String value) {
    final calculation = HashService.calculateHash(key, table.size, table.hashFunction);
    final probeSequence = <int>[];
    final collisionSteps = <CollisionStep>[];
    int currentIndex = calculation.index;
    int probes = 0;

    while (probes < table.size) {
      probeSequence.add(currentIndex);
      final bucket = table.buckets[currentIndex];

      if (bucket.isEmpty) {
        collisionSteps.add(CollisionStep(
          stepNumber: probes + 1,
          index: currentIndex,
          action: 'INSERTAR',
          description: '¡Perfecto! La posición ${currentIndex} está libre. Insertando "${key}" aquí.',
          isCollision: false,
          isTombstone: false,
        ));
        bucket.addEntry(Entry(key: key, value: value));
        return ProbingResult(
          finalIndex: currentIndex,
          probeSequence: probeSequence,
          found: true,
          entry: Entry(key: key, value: value),
          probes: probes + 1,
          collisionSteps: collisionSteps,
        );
      }

      final existingEntry = bucket.entries.first;
      if (existingEntry.key == key) {
        collisionSteps.add(CollisionStep(
          stepNumber: probes + 1,
          index: currentIndex,
          action: 'ACTUALIZAR',
          description: 'Clave existente encontrada',
          isCollision: false,
          existingKey: existingEntry.key,
          existingValue: existingEntry.value,
          isTombstone: false,
        ));
        bucket.entries[0] = Entry(key: key, value: value);
        return ProbingResult(
          finalIndex: currentIndex,
          probeSequence: probeSequence,
          found: true,
          entry: Entry(key: key, value: value),
          probes: probes + 1,
          collisionSteps: collisionSteps,
        );
      }

      if (existingEntry.isTombstone) {
        collisionSteps.add(CollisionStep(
          stepNumber: probes + 1,
          index: currentIndex,
          action: 'REUTILIZAR',
          description: '¡Encontrada una tumba! La posición ${currentIndex} tiene un elemento eliminado. Reutilizando esta posición para "${key}".',
          isCollision: true,
          existingKey: existingEntry.key,
          existingValue: existingEntry.value,
          isTombstone: true,
        ));
        bucket.entries[0] = Entry(key: key, value: value);
        return ProbingResult(
          finalIndex: currentIndex,
          probeSequence: probeSequence,
          found: true,
          entry: Entry(key: key, value: value),
          probes: probes + 1,
          collisionSteps: collisionSteps,
        );
      }

      collisionSteps.add(CollisionStep(
        stepNumber: probes + 1,
        index: currentIndex,
        action: 'COLISIÓN',
        description: '¡COLISIÓN! La posición ${currentIndex} está ocupada por "${existingEntry.key}". Probando siguiente posición...',
        isCollision: true,
        existingKey: existingEntry.key,
        existingValue: existingEntry.value,
        isTombstone: false,
      ));

      currentIndex = (currentIndex + 1) % table.size;
      probes++;
    }

    throw Exception('Tabla llena');
  }

  static ProbingResult search(HashTable table, String key) {
    final calculation = HashService.calculateHash(key, table.size, table.hashFunction);
    final probeSequence = <int>[];
    final collisionSteps = <CollisionStep>[];
    int currentIndex = calculation.index;
    int probes = 0;

    while (probes < table.size) {
      probeSequence.add(currentIndex);
      final bucket = table.buckets[currentIndex];

      if (bucket.isEmpty) {
      collisionSteps.add(CollisionStep(
        stepNumber: probes + 1,
        index: currentIndex,
        action: 'VACÍO',
        description: 'La posición ${currentIndex} está vacía. El elemento "${key}" no se encontró en la tabla.',
        isCollision: false,
        isTombstone: false,
      ));
        return ProbingResult(
          finalIndex: currentIndex,
          probeSequence: probeSequence,
          found: false,
          probes: probes + 1,
          collisionSteps: collisionSteps,
        );
      }

      final entry = bucket.entries.first;
      if (entry.key == key && !entry.isTombstone) {
        collisionSteps.add(CollisionStep(
          stepNumber: probes + 1,
          index: currentIndex,
          action: 'ENCONTRADO',
          description: '¡Encontrado! El elemento "${key}" está en la posición ${currentIndex}.',
          isCollision: false,
          existingKey: entry.key,
          existingValue: entry.value,
          isTombstone: false,
        ));
        return ProbingResult(
          finalIndex: currentIndex,
          probeSequence: probeSequence,
          found: true,
          entry: entry,
          probes: probes + 1,
          collisionSteps: collisionSteps,
        );
      }

      if (entry.isTombstone) {
        collisionSteps.add(CollisionStep(
          stepNumber: probes + 1,
          index: currentIndex,
          action: 'TUMBA',
          description: 'Tumba encontrada en posición ${currentIndex}. Continuando búsqueda...',
          isCollision: true,
          existingKey: entry.key,
          existingValue: entry.value,
          isTombstone: true,
        ));
        currentIndex = (currentIndex + 1) % table.size;
        probes++;
        continue;
      }

      collisionSteps.add(CollisionStep(
        stepNumber: probes + 1,
        index: currentIndex,
        action: 'DIFERENTE',
        description: 'La posición ${currentIndex} tiene "${entry.key}" (no es "${key}"). Continuando búsqueda...',
        isCollision: true,
        existingKey: entry.key,
        existingValue: entry.value,
        isTombstone: false,
      ));

      currentIndex = (currentIndex + 1) % table.size;
      probes++;
    }

    return ProbingResult(
      finalIndex: currentIndex,
      probeSequence: probeSequence,
      found: false,
      probes: probes,
      collisionSteps: collisionSteps,
    );
  }

  static ProbingResult delete(HashTable table, String key) {
    final searchResult = search(table, key);
    
    if (searchResult.found && searchResult.entry != null) {
      final bucket = table.buckets[searchResult.finalIndex];
      bucket.entries[0] = Entry(
        key: key,
        value: searchResult.entry!.value,
        isTombstone: true,
      );
      
      final updatedSteps = List<CollisionStep>.from(searchResult.collisionSteps);
      updatedSteps.add(CollisionStep(
        stepNumber: updatedSteps.length + 1,
        index: searchResult.finalIndex,
        action: 'ELIMINAR',
        description: 'Elemento marcado como tumba',
        isCollision: false,
        existingKey: key,
        existingValue: searchResult.entry!.value,
        isTombstone: true,
      ));
      
      return ProbingResult(
        finalIndex: searchResult.finalIndex,
        probeSequence: searchResult.probeSequence,
        found: searchResult.found,
        entry: searchResult.entry,
        probes: searchResult.probes,
        collisionSteps: updatedSteps,
      );
    }

    return searchResult;
  }
}
