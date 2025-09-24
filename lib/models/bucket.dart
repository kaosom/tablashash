import 'entry.dart';

class Bucket {
  final List<Entry> entries;
  final int index;

  Bucket({
    required this.index,
    List<Entry>? entries,
  }) : entries = entries ?? [];

  bool get isEmpty => entries.isEmpty;
  bool get isNotEmpty => entries.isNotEmpty;

  int get length => entries.length;

  void addEntry(Entry entry) {
    entries.add(entry);
  }

  void removeEntry(String key) {
    entries.removeWhere((entry) => entry.key == key);
  }

  Entry? findEntry(String key) {
    try {
      return entries.firstWhere((entry) => entry.key == key);
    } catch (e) {
      return null;
    }
  }

  void clear() {
    entries.clear();
  }

  @override
  String toString() {
    return 'Bucket[$index]: ${entries.map((e) => e.toString()).join(', ')}';
  }
}
