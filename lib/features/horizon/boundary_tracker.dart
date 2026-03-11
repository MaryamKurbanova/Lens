class BoundaryTracker {
  final List<String> _active = [];

  List<String> active() => List.unmodifiable(_active);

  void setAll(List<String> values) {
    _active
      ..clear()
      ..addAll(values);
  }

  int adherenceScore() {
    if (_active.isEmpty) return 0;
    return (_active.length * 20).clamp(0, 100);
  }
}
