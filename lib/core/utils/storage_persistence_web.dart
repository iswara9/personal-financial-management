// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Asks the browser not to evict this origin's database.
///
/// IndexedDB is "best-effort" by default: when the device runs low on disk the
/// browser is free to clear it, and the user finds out only when their records
/// are gone. Persistent storage takes the database out of that pool.
///
/// Granting is silent and heuristic rather than a decision the user makes.
/// Chrome never prompts — it decides from engagement signals (installed as an
/// app, bookmarked, visited often) and may grant later even if it refuses now,
/// which is why this asks on every launch. Firefox prompts once.
///
/// A refusal is not an error. It means the data is still evictable, which is
/// what [isStoragePersistent] reports so the UI can say so.
Future<bool> requestPersistentStorage() async {
  try {
    final storage = html.window.navigator.storage;
    if (storage == null) return false;
    // Already granted — asking again would be a wasted round trip.
    if (await storage.persisted() == true) return true;
    return await storage.persist() == true;
  } catch (_) {
    // Unsupported browser, or storage blocked outright in a private window.
    return false;
  }
}

/// Whether this origin's storage is exempt from eviction right now.
Future<bool> isStoragePersistent() async {
  try {
    final storage = html.window.navigator.storage;
    if (storage == null) return false;
    return await storage.persisted() == true;
  } catch (_) {
    return false;
  }
}
