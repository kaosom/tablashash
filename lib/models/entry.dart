class Entry {
  final String key;
  final String value;
  final bool isTombstone;

  Entry({
    required this.key,
    required this.value,
    this.isTombstone = false,
  });

  Entry copyWith({
    String? key,
    String? value,
    bool? isTombstone,
  }) {
    return Entry(
      key: key ?? this.key,
      value: value ?? this.value,
      isTombstone: isTombstone ?? this.isTombstone,
    );
  }

  @override
  String toString() {
    return isTombstone ? 'TOMBSTONE' : '$key: $value';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Entry &&
        other.key == key &&
        other.value == value &&
        other.isTombstone == isTombstone;
  }

  @override
  int get hashCode {
    return key.hashCode ^ value.hashCode ^ isTombstone.hashCode;
  }
}
