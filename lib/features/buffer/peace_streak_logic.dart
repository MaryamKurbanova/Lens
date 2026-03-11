class PeaceStreakLogic {
  DateTime? _lastConflictAt;

  void markConflictNow() {
    _lastConflictAt = DateTime.now();
  }

  int peaceDays() {
    if (_lastConflictAt == null) return 0;
    return DateTime.now().difference(_lastConflictAt!).inDays;
  }
}
