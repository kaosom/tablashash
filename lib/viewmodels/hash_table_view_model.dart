import 'package:flutter/foundation.dart';
import '../models/hash_table.dart';
import '../models/hash_calculation.dart';
import '../models/hash_method.dart';
import '../services/hash_service.dart';
import '../services/probing_service.dart';
import '../services/chaining_service.dart';
import '../services/rehash_service.dart';
import '../widgets/control_panel.dart';

class HashTableViewModel extends ChangeNotifier {
  HashTable _table;
  HashCalculation? _lastCalculation;
  String _keyInput = '';
  String _valueInput = '';
  bool _isAnimating = false;
  String _statusMessage = '';
  List<String> _operationHistory = [];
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
  String get keyInput => _keyInput;
  String get valueInput => _valueInput;
  bool get isAnimating => _isAnimating;
  String get statusMessage => _statusMessage;
  List<String> get operationHistory => _operationHistory;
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

      // Solución 4 (rehashing + agrandar tabla) aplicado específicamente a "Pesos + Cadenas"
      if (_table.collisionMethod == CollisionMethod.chaining && _table.hashFunction == HashFunction.positionWeighted) {
        final targetIndex = _lastCalculation!.index;
        final targetBucket = _table.buckets[targetIndex];
        final existsInBucket = targetBucket.findEntry(key) != null;
        final isCollision = targetBucket.isNotEmpty && !existsInBucket;

        if (isCollision) {
          _addToHistory('Colisión en índice $targetIndex con Pesos + Cadenas → Rehash (+5)');
          _setStatusMessage('Colisión detectada: aplicando Solución 4 (rehash +5)');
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
      } else {
        final result = ChainingService.insert(_table, key, value);
        probes = result.steps;
      }

      _totalProbes += probes;
      _totalOperations++;
      _addToHistory('Insertar: $key -> $value (${probes} pasos)');
      _setStatusMessage('Insertado: $key -> $value en ${probes} pasos');
      
      // NUEVO: Verificar si se debe hacer rehashing automático por colisiones
      if (_table.shouldRehashByCollisions) {
        _addToHistory('Rehashing automático por colisiones repetidas');
        _setStatusMessage('Colisiones detectadas - iniciando rehashing automático...');
        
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
      } else {
        final result = ChainingService.search(_table, key);
        steps = result.steps;
        found = result.found;
        value = result.entry?.value;
      }

      _totalProbes += steps;
      _totalOperations++;
      
      if (found) {
        _addToHistory('Buscar: $key -> $value (${steps} pasos)');
        _setStatusMessage('Encontrado: $key -> $value en ${steps} pasos');
      } else {
        _addToHistory('Buscar: $key -> No encontrado (${steps} pasos)');
        _setStatusMessage('No encontrado: $key en ${steps} pasos');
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
      } else {
        final result = ChainingService.delete(_table, key);
        steps = result.steps;
        found = result.found;
      }

      _totalProbes += steps;
      _totalOperations++;

      if (found) {
        _addToHistory('Eliminar: $key (${steps} pasos)');
        _setStatusMessage('Eliminado: $key en ${steps} pasos');
      } else {
        _addToHistory('Eliminar: $key -> No encontrado (${steps} pasos)');
        _setStatusMessage('No encontrado para eliminar: $key en ${steps} pasos');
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
    _addToHistory('Tabla limpiada');
    _setStatusMessage('Tabla limpiada');
    notifyListeners();
  }

  void resetMetrics() {
    _totalProbes = 0;
    _totalOperations = 0;
    _operationHistory.clear();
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
}
