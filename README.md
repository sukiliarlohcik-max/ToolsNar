# ToolsNar

Flutter tools app (glass-style UI).

- **Package**: `com.tools.nar`
- **Min SDK**: 23
- **Flutter**: 3.24.5+ recommended

## Fitur utama
- Welcome screen + video
- Home dashboard + search + kategori
- QR Generator / Scanner
- Calculator
- Unit Converter
- API Explorer
- WebView
- Code Playground
- Device info + cuaca

## Build lokal
```bash
flutter pub get
flutter run
# atau
flutter build apk --debug
flutter build apk --release
```

## GitHub Actions
Workflow `.github/workflows/flutter.yml` otomatis build debug + release APK dan AAB setiap push ke `main` / `master` / `develop`.

Artifact bisa di-download dari tab **Actions** → run → Artifacts.
