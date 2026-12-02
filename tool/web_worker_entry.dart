// Entry point for the drift web worker.
//
// Compiled to `web/drift_worker.js`, which `app_database.dart` points
// `DriftWebOptions.driftWorker` at. Keep this in the repo rather than only the
// compiled output: the worker has to be built from the same drift version the
// app depends on, so CI recompiles it on every deploy.
//
//   dart compile js tool/web_worker_entry.dart -o web/drift_worker.js -O2
import 'package:drift/wasm.dart';

void main() {
  WasmDatabase.workerMainForOpen();
}
