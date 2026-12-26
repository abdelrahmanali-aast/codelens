/// Firestore saves writes locally at once, but the Future only completes when
/// the server answers. When offline we stop waiting; the write stays queued
/// and is sent later. Real errors (like permission denied) are still thrown.
Future<void> queuedWrite(Future<void> write) =>
    write.timeout(const Duration(seconds: 4), onTimeout: () {});
