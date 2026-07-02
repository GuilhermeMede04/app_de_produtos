# Correção do Drift no Flutter Web

O erro abaixo acontece porque o Drift precisa de configuração específica no Flutter Web:

> Invalid argument(s): when compiling to the web, the 'web' parameter need to be set.

Este projeto já foi ajustado em `lib/core/database/app_database.dart` com:

```dart
web: DriftWebOptions(
  sqlite3Wasm: Uri.parse('sqlite3.wasm'),
  driftWorker: Uri.parse('drift_worker.dart.js'),
),
```

Para rodar no navegador, os arquivos abaixo precisam estar dentro da pasta `web/`:

- `sqlite3.wasm`
- `drift_worker.dart.js`

Baixe versões compatíveis com as versões do seu `pubspec.lock`:

- `sqlite3`: 2.9.4
- `drift`: 2.31.0

Links prováveis dos releases oficiais:

- https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-2.9.4/sqlite3.wasm
- https://github.com/simolus3/drift/releases/download/drift-2.31.0/drift_worker.dart.js

Depois rode:

```bash
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome
```

Se for rodar só no Android/emulador, esse erro de Web não deveria aparecer.
