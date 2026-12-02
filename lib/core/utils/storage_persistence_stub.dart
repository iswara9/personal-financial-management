/// Native builds keep the database in app-private storage, which the OS does
/// not evict to reclaim space. There is nothing to ask for, so both answers
/// are simply yes.
Future<bool> requestPersistentStorage() async => true;

Future<bool> isStoragePersistent() async => true;
