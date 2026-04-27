/// Global latency tracker — tools and LLM write timing here,
/// ChatScreen reads it after each response.
class LatencyTracker {
  static final LatencyTracker instance = LatencyTracker._();
  LatencyTracker._();

  final List<String> _entries = [];

  void clear() => _entries.clear();
  void add(String entry) => _entries.add(entry);

  String get summary => _entries.join('\n');
}
