/// The number that opens the app. It is this phone's alone.
abstract interface class LockRepository {
  static const int length = 4;

  Future<bool> isSet();
  Future<void> choose(String pin);

  /// Whether [pin] is the number. Every wrong one counts.
  Future<bool> opens(String pin);

  /// How long nothing may be tried, after too many wrong ones.
  Future<Duration> wait();

  Future<void> clear();
}
