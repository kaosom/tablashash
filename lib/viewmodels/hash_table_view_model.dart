import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/hash_table.dart';
import '../models/hash_calculation.dart';
import '../models/hash_method.dart';
import '../models/operation_details.dart';
import '../models/timeline_event.dart';
import '../services/hash_service.dart';
import '../services/probing_service.dart';
import '../services/chaining_service.dart';
import '../services/rehash_service.dart';
import '../widgets/control_panel.dart';

class HashTableViewModel extends ChangeNotifier {
  HashTable _table;
  HashCalculation? _lastCalculation;
  OperationDetails? _lastOperationDetails;
  String _keyInput = '';
  String _valueInput = '';
  bool _isAnimating = false;
  String _statusMessage = '';
  List<String> _operationHistory = [];
  List<TimelineEvent> _timelineEvents = [];
  int _totalProbes = 0;
  int _totalOperations = 0;
  OperationType _selectedOperation = OperationType.insert;
  HashMethod _selectedMethod = HashMethod.asciiSumLinearProbing;

  HashTableViewModel({
    int tableSize = 10,
    HashMethod initialMethod = HashMethod.asciiSumLinearProbing,
  }) : _table = HashTable(
          size: tableSize,
          hashFunction: initialMethod.hashFunction,
          collisionMethod: initialMethod.collisionMethod,
          collisionThreshold: 3, // Rehashing automático después de 3 colisiones
        ),
        _selectedMethod = initialMethod;

  HashTable get table => _table;
  HashCalculation? get lastCalculation => _lastCalculation;
  OperationDetails? get lastOperationDetails => _lastOperationDetails;
  String get keyInput => _keyInput;
  String get valueInput => _valueInput;
  bool get isAnimating => _isAnimating;
  String get statusMessage => _statusMessage;
  List<String> get operationHistory => _operationHistory;
  List<TimelineEvent> get timelineEvents => _timelineEvents;
  int get totalProbes => _totalProbes;
  int get totalOperations => _totalOperations;
  double get averageProbes => _totalOperations > 0 ? _totalProbes / _totalOperations : 0.0;
  OperationType get selectedOperation => _selectedOperation;
  HashMethod get selectedMethod => _selectedMethod;

  void setKeyInput(String key) {
    _keyInput = key;
    notifyListeners();
  }

  void setValueInput(String value) {
    _valueInput = value;
    notifyListeners();
  }

  void setSelectedOperation(OperationType operation) {
    _selectedOperation = operation;
    notifyListeners();
  }

  void setSelectedMethod(HashMethod method) {
    _selectedMethod = method;
    _table = HashTable(
      size: _table.size,
      hashFunction: method.hashFunction,
      collisionMethod: method.collisionMethod,
      loadFactorThreshold: _table.loadFactorThreshold,
      collisionThreshold: _table.collisionThreshold,
    );
    _lastCalculation = null;
    _keyInput = '';
    _valueInput = '';
    _statusMessage = '';
    _operationHistory.clear();
    _totalProbes = 0;
    _totalOperations = 0;
    notifyListeners();
  }

  void setTableSize(int size) {
    if (size != _table.size) {
      _table = HashTable(
        size: size,
        hashFunction: _table.hashFunction,
        collisionMethod: _table.collisionMethod,
        loadFactorThreshold: _table.loadFactorThreshold,
        collisionThreshold: _table.collisionThreshold,
      );
      _addToHistory('Tamaño de tabla cambiado a $size');
      notifyListeners();
    }
  }

  void setHashFunction(HashFunction function) {
    if (function != _table.hashFunction) {
      _table = HashTable(
        size: _table.size,
        hashFunction: function,
        collisionMethod: _table.collisionMethod,
        loadFactorThreshold: _table.loadFactorThreshold,
        collisionThreshold: _table.collisionThreshold,
      );
      _addToHistory('Función hash cambiada a ${function == HashFunction.asciiSum ? 'Suma ASCII' : 'Pesos Posicionales'}');
      notifyListeners();
    }
  }

  void setCollisionMethod(CollisionMethod method) {
    if (method != _table.collisionMethod) {
      _table = HashTable(
        size: _table.size,
        hashFunction: _table.hashFunction,
        collisionMethod: method,
        loadFactorThreshold: _table.loadFactorThreshold,
        collisionThreshold: _table.collisionThreshold,
      );
      _addToHistory('Método de colisión cambiado a ${method == CollisionMethod.linearProbing ? 'Búsqueda Lineal' : 'Listas Enlazadas'}');
      notifyListeners();
    }
  }

  Future<void> insert(String key, String value) async {
    if (key.isEmpty || value.isEmpty) {
      _setStatusMessage('Clave y valor no pueden estar vacíos');
      return;
    }

    _isAnimating = true;
    notifyListeners();

    try {
      _lastCalculation = HashService.calculateHash(key, _table.size, _table.hashFunction);
      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 1000));

      int probes = 0;

      // Solución 4 (rehashing + agrandar tabla) aplicado específicamente a "Pesos + Búsqueda Lineal + Rehashing"
      // Solo se activa cuando el factor de carga supera el umbral, no por colisiones individuales
      if (_table.collisionMethod == CollisionMethod.linearProbing && _table.hashFunction == HashFunction.positionWeighted) {
        if (_table.shouldRehash) {
          final oldSize = _table.size;
          _addToHistory('Factor de carga ${(_table.loadFactor * 100).toStringAsFixed(1)}% supera umbral → Rehash (+5)');
          _setStatusMessage('Factor de carga alto: aplicando Solución 4 (rehash +5)');
          
          _addTimelineEvent(
            TimelineEventType.rehash,
            'Rehashing por Factor de Carga',
            'Factor de carga ${(_table.loadFactor * 100).toStringAsFixed(1)}% supera umbral → Tabla redimensionada ($oldSize → ${oldSize + 5})',
            '',
            null,
            null,
            null,
            null,
            true,
          );
          
          await Future.delayed(const Duration(milliseconds: 300));
          await rehash(newSize: _table.size + 5);
          // Recalcular índice tras rehash
          _lastCalculation = HashService.calculateHash(key, _table.size, _table.hashFunction);
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 300));
        }
      }

      if (_table.collisionMethod == CollisionMethod.linearProbing) {
        final result = ProbingService.insert(_table, key, value);
        probes = result.probes;
        _lastOperationDetails = ProbingDetails(
          operation: 'INSERTAR',
          key: key,
          value: value,
          calculation: _lastCalculation!,
          collisionSteps: result.collisionSteps,
          totalSteps: result.probes,
          success: true,
          probeSequence: result.probeSequence,
          finalIndex: result.finalIndex,
        );
      } else {
        final result = ChainingService.insert(_table, key, value);
        probes = result.steps;
        _lastOperationDetails = ChainingDetails(
          operation: 'INSERTAR',
          key: key,
          value: value,
          calculation: _lastCalculation!,
          collisionSteps: result.collisionSteps,
          totalSteps: result.steps,
          success: true,
          bucketIndex: result.bucketIndex,
          traversalPath: result.traversalPath,
          chainLength: result.traversalPath.length,
        );
      }

      _totalProbes += probes;
      _totalOperations++;
      _addToHistory('Insertar: $key -> $value (${probes} pasos)');
      _setStatusMessage('Insertado: $key -> $value en ${probes} pasos');
      
      final finalIndex = _table.collisionMethod == CollisionMethod.linearProbing 
          ? (_lastOperationDetails as ProbingDetails?)?.finalIndex
          : (_lastOperationDetails as ChainingDetails?)?.bucketIndex;
      
      _addTimelineEvent(
        TimelineEventType.insert,
        'Insertar "$key"',
        'Clave "$key" insertada con valor "$value" en ${probes} pasos',
        key,
        value,
        _lastCalculation?.index,
        finalIndex,
        _table.collisionMethod == CollisionMethod.linearProbing 
            ? (_lastOperationDetails as ProbingDetails?)?.probeSequence
            : null,
        true,
      );
      
      // Rehashing automático solo para búsqueda lineal, no para chaining
      if (_table.collisionMethod == CollisionMethod.linearProbing && _table.shouldRehashByCollisions) {
        _addToHistory('Rehashing automático por colisiones repetidas en búsqueda lineal');
        _setStatusMessage('Colisiones detectadas - iniciando rehashing automático...');
        
        _addTimelineEvent(
          TimelineEventType.rehash,
          'Rehashing Automático',
          'Tabla redimensionada por colisiones repetidas (${_table.size} → ${_table.size + 5})',
          '',
          null,
          null,
          null,
          null,
          true,
        );
        
        await Future.delayed(const Duration(milliseconds: 500));
        await rehash();
      }

    } catch (e) {
      _setStatusMessage('Error: $e');
    } finally {
      _isAnimating = false;
      notifyListeners();
    }
  }

  Future<void> search(String key) async {
    if (key.isEmpty) {
      _setStatusMessage('Clave no puede estar vacía');
      return;
    }

    _isAnimating = true;
    notifyListeners();

    try {
      _lastCalculation = HashService.calculateHash(key, _table.size, _table.hashFunction);
      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 1000));

      int steps = 0;
      bool found = false;
      String? value;

      if (_table.collisionMethod == CollisionMethod.linearProbing) {
        final result = ProbingService.search(_table, key);
        steps = result.probes;
        found = result.found;
        value = result.entry?.value;
        _lastOperationDetails = ProbingDetails(
          operation: 'BUSCAR',
          key: key,
          value: value,
          calculation: _lastCalculation!,
          collisionSteps: result.collisionSteps,
          totalSteps: result.probes,
          success: result.found,
          probeSequence: result.probeSequence,
          finalIndex: result.finalIndex,
        );
      } else {
        final result = ChainingService.search(_table, key);
        steps = result.steps;
        found = result.found;
        value = result.entry?.value;
        _lastOperationDetails = ChainingDetails(
          operation: 'BUSCAR',
          key: key,
          value: value,
          calculation: _lastCalculation!,
          collisionSteps: result.collisionSteps,
          totalSteps: result.steps,
          success: result.found,
          bucketIndex: result.bucketIndex,
          traversalPath: result.traversalPath,
          chainLength: result.traversalPath.length,
        );
      }

      _totalProbes += steps;
      _totalOperations++;
      
      final finalIndex = _table.collisionMethod == CollisionMethod.linearProbing 
          ? (_lastOperationDetails as ProbingDetails?)?.finalIndex
          : (_lastOperationDetails as ChainingDetails?)?.bucketIndex;
      
      if (found) {
        _addToHistory('Buscar: $key -> $value (${steps} pasos)');
        _setStatusMessage('Encontrado: $key -> $value en ${steps} pasos');
        
        _addTimelineEvent(
          TimelineEventType.search,
          'Buscar "$key"',
          'Clave "$key" encontrada con valor "$value" en ${steps} pasos',
          key,
          value,
          _lastCalculation?.index,
          finalIndex,
          _table.collisionMethod == CollisionMethod.linearProbing 
              ? (_lastOperationDetails as ProbingDetails?)?.probeSequence
              : null,
          true,
        );
      } else {
        _addToHistory('Buscar: $key -> No encontrado (${steps} pasos)');
        _setStatusMessage('No encontrado: $key en ${steps} pasos');
        
        _addTimelineEvent(
          TimelineEventType.search,
          'Buscar "$key"',
          'Clave "$key" no encontrada en ${steps} pasos',
          key,
          null,
          _lastCalculation?.index,
          finalIndex,
          _table.collisionMethod == CollisionMethod.linearProbing 
              ? (_lastOperationDetails as ProbingDetails?)?.probeSequence
              : null,
          false,
        );
      }

    } catch (e) {
      _setStatusMessage('Error: $e');
    } finally {
      _isAnimating = false;
      notifyListeners();
    }
  }

  Future<void> delete(String key) async {
    if (key.isEmpty) {
      _setStatusMessage('Clave no puede estar vacía');
      return;
    }

    _isAnimating = true;
    notifyListeners();

    try {
      _lastCalculation = HashService.calculateHash(key, _table.size, _table.hashFunction);
      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 1000));

      int steps = 0;
      bool found = false;

      if (_table.collisionMethod == CollisionMethod.linearProbing) {
        final result = ProbingService.delete(_table, key);
        steps = result.probes;
        found = result.found;
        _lastOperationDetails = ProbingDetails(
          operation: 'ELIMINAR',
          key: key,
          value: result.entry?.value,
          calculation: _lastCalculation!,
          collisionSteps: result.collisionSteps,
          totalSteps: result.probes,
          success: result.found,
          probeSequence: result.probeSequence,
          finalIndex: result.finalIndex,
        );
      } else {
        final result = ChainingService.delete(_table, key);
        steps = result.steps;
        found = result.found;
        _lastOperationDetails = ChainingDetails(
          operation: 'ELIMINAR',
          key: key,
          value: result.entry?.value,
          calculation: _lastCalculation!,
          collisionSteps: result.collisionSteps,
          totalSteps: result.steps,
          success: result.found,
          bucketIndex: result.bucketIndex,
          traversalPath: result.traversalPath,
          chainLength: result.traversalPath.length,
        );
      }

      _totalProbes += steps;
      _totalOperations++;

      final finalIndex = _table.collisionMethod == CollisionMethod.linearProbing 
          ? (_lastOperationDetails as ProbingDetails?)?.finalIndex
          : (_lastOperationDetails as ChainingDetails?)?.bucketIndex;

      if (found) {
        _addToHistory('Eliminar: $key (${steps} pasos)');
        _setStatusMessage('Eliminado: $key en ${steps} pasos');
        
        _addTimelineEvent(
          TimelineEventType.delete,
          'Eliminar "$key"',
          'Clave "$key" eliminada exitosamente en ${steps} pasos',
          key,
          (_lastOperationDetails as ProbingDetails?)?.value ?? (_lastOperationDetails as ChainingDetails?)?.value,
          _lastCalculation?.index,
          finalIndex,
          _table.collisionMethod == CollisionMethod.linearProbing 
              ? (_lastOperationDetails as ProbingDetails?)?.probeSequence
              : null,
          true,
        );
      } else {
        _addToHistory('Eliminar: $key -> No encontrado (${steps} pasos)');
        _setStatusMessage('No encontrado para eliminar: $key en ${steps} pasos');
        
        _addTimelineEvent(
          TimelineEventType.delete,
          'Eliminar "$key"',
          'Clave "$key" no encontrada para eliminar en ${steps} pasos',
          key,
          null,
          _lastCalculation?.index,
          finalIndex,
          _table.collisionMethod == CollisionMethod.linearProbing 
              ? (_lastOperationDetails as ProbingDetails?)?.probeSequence
              : null,
          false,
        );
      }

    } catch (e) {
      _setStatusMessage('Error: $e');
    } finally {
      _isAnimating = false;
      notifyListeners();
    }
  }

  Future<void> rehash({int? newSize}) async {
    _isAnimating = true;
    notifyListeners();

    try {
      final result = RehashService.rehash(_table, newSize: newSize);
      _table = result.newTable;
      _addToHistory('Rehash: ${result.oldSize} -> ${result.newSize} elementos');
      _setStatusMessage('Rehash completado: ${result.oldSize} -> ${result.newSize} elementos');
    } catch (e) {
      _setStatusMessage('Error en rehash: $e');
    } finally {
      _isAnimating = false;
      notifyListeners();
    }
  }

  void clearTable() {
    _table.clear();
    _lastCalculation = null;
    _timelineEvents.clear();
    _addToHistory('Tabla limpiada');
    _addTimelineEvent(TimelineEventType.clear, 'Tabla Limpiada', 'Se eliminaron todos los elementos de la tabla', '', null, null, null, null, true);
    _setStatusMessage('Tabla limpiada');
    notifyListeners();
  }

  void resetMetrics() {
    _totalProbes = 0;
    _totalOperations = 0;
    _operationHistory.clear();
    _timelineEvents.clear();
    _setStatusMessage('Métricas reiniciadas');
    notifyListeners();
  }

  void _setStatusMessage(String message) {
    _statusMessage = message;
    notifyListeners();
  }

  void _addToHistory(String operation) {
    _operationHistory.insert(0, '${DateTime.now().toString().substring(11, 19)}: $operation');
    if (_operationHistory.length > 50) {
      _operationHistory.removeLast();
    }
  }

  void _addTimelineEvent(
    TimelineEventType type,
    String title,
    String description,
    String key,
    String? value,
    int? index,
    int? finalIndex,
    List<int>? probeSequence,
    bool success,
  ) {
    final event = TimelineEvent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      title: title,
      description: description,
      key: key,
      value: value,
      index: index,
      finalIndex: finalIndex,
      probeSequence: probeSequence,
      success: success,
      timestamp: DateTime.now(),
      color: _getEventColor(type, success),
    );
    
    _timelineEvents.insert(0, event);
    if (_timelineEvents.length > 100) {
      _timelineEvents.removeLast();
    }
  }

  Color _getEventColor(TimelineEventType type, bool success) {
    switch (type) {
      case TimelineEventType.insert:
        return success ? const Color(0xFF34C759) : const Color(0xFFFF3B30);
      case TimelineEventType.search:
        return success ? const Color(0xFF007AFF) : const Color(0xFFFF3B30);
      case TimelineEventType.delete:
        return success ? const Color(0xFFFF9500) : const Color(0xFFFF3B30);
      case TimelineEventType.collision:
        return const Color(0xFFFFCC00);
      case TimelineEventType.rehash:
        return const Color(0xFFAF52DE);
      case TimelineEventType.clear:
        return const Color(0xFF8E8E93);
    }
  }
}
