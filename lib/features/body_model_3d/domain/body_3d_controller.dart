abstract interface class Body3dController {
  Future<void> apply(String payload);
  Future<void> suspend(bool paused);
  Future<void> dispose();
}
