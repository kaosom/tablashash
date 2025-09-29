import 'package:flutter/material.dart';

enum TimelineEventType {
  insert,
  search,
  delete,
  collision,
  rehash,
  clear,
}

class TimelineEvent {
  final String id;
  final TimelineEventType type;
  final String title;
  final String description;
  final String key;
  final String? value;
  final int? index;
  final int? finalIndex;
  final List<int>? probeSequence;
  final bool success;
  final DateTime timestamp;
  final Color color;

  TimelineEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.key,
    this.value,
    this.index,
    this.finalIndex,
    this.probeSequence,
    required this.success,
    required this.timestamp,
    required this.color,
  });

  TimelineEvent copyWith({
    String? id,
    TimelineEventType? type,
    String? title,
    String? description,
    String? key,
    String? value,
    int? index,
    int? finalIndex,
    List<int>? probeSequence,
    bool? success,
    DateTime? timestamp,
    Color? color,
  }) {
    return TimelineEvent(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      key: key ?? this.key,
      value: value ?? this.value,
      index: index ?? this.index,
      finalIndex: finalIndex ?? this.finalIndex,
      probeSequence: probeSequence ?? this.probeSequence,
      success: success ?? this.success,
      timestamp: timestamp ?? this.timestamp,
      color: color ?? this.color,
    );
  }

  IconData get icon {
    switch (type) {
      case TimelineEventType.insert:
        return Icons.add_circle_outline;
      case TimelineEventType.search:
        return Icons.search_outlined;
      case TimelineEventType.delete:
        return Icons.delete_outline;
      case TimelineEventType.collision:
        return Icons.warning_outlined;
      case TimelineEventType.rehash:
        return Icons.refresh_outlined;
      case TimelineEventType.clear:
        return Icons.clear_outlined;
    }
  }

  String get timeString {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
  }
}
