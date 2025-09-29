import 'entry.dart';
import 'hash_calculation.dart';

class OperationDetails {
  final String operation;
  final String key;
  final String? value;
  final HashCalculation calculation;
  final List<CollisionStep> collisionSteps;
  final int totalSteps;
  final bool success;
  final String? errorMessage;

  OperationDetails({
    required this.operation,
    required this.key,
    this.value,
    required this.calculation,
    required this.collisionSteps,
    required this.totalSteps,
    required this.success,
    this.errorMessage,
  });
}

class CollisionStep {
  final int stepNumber;
  final int index;
  final String action;
  final String description;
  final bool isCollision;
  final String? existingKey;
  final String? existingValue;
  final bool isTombstone;

  CollisionStep({
    required this.stepNumber,
    required this.index,
    required this.action,
    required this.description,
    required this.isCollision,
    this.existingKey,
    this.existingValue,
    required this.isTombstone,
  });
}

class ProbingDetails extends OperationDetails {
  final List<int> probeSequence;
  final int finalIndex;

  ProbingDetails({
    required super.operation,
    required super.key,
    super.value,
    required super.calculation,
    required super.collisionSteps,
    required super.totalSteps,
    required super.success,
    super.errorMessage,
    required this.probeSequence,
    required this.finalIndex,
  });
}

class ChainingDetails extends OperationDetails {
  final int bucketIndex;
  final List<int> traversalPath;
  final int chainLength;

  ChainingDetails({
    required super.operation,
    required super.key,
    super.value,
    required super.calculation,
    required super.collisionSteps,
    required super.totalSteps,
    required super.success,
    super.errorMessage,
    required this.bucketIndex,
    required this.traversalPath,
    required this.chainLength,
  });
}

class RehashDetails extends OperationDetails {
  final int oldSize;
  final int newSize;
  final List<RehashStep> rehashSteps;

  RehashDetails({
    required super.operation,
    required super.key,
    super.value,
    required super.calculation,
    required super.collisionSteps,
    required super.totalSteps,
    required super.success,
    super.errorMessage,
    required this.oldSize,
    required this.newSize,
    required this.rehashSteps,
  });
}

class RehashStep {
  final Entry entry;
  final int oldIndex;
  final int newIndex;
  final String reason;

  RehashStep({
    required this.entry,
    required this.oldIndex,
    required this.newIndex,
    required this.reason,
  });
}
