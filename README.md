# BuckMe

App dimostrativa Android e iOS (Flutter) ricostruita dalle foto di riferimento in `assets/`.
Funziona senza backend: i dati arrivano da sorgenti mock sostituibili.

## Documentazione

| File | Contenuto |
|---|---|
| [docs/01_ANALISI_ASSET.md](docs/01_ANALISI_ASSET.md) | Inventario asset, schermate, animazione frame per frame, design system, dubbi |
| [docs/02_SCHERMATE_MANCANTI.md](docs/02_SCHERMATE_MANCANTI.md) | Screenshot, stati intermedi e asset da fornire |
| [docs/03_FLUSSO_NAVIGAZIONE.md](docs/03_FLUSSO_NAVIGAZIONE.md) | Diagramma del flusso e rotte |
| [docs/04_ARCHITETTURA.md](docs/04_ARCHITETTURA.md) | Scelta tecnologica, layer, integrazione backend |
| [docs/mockups/](docs/mockups/) | Mockup delle schermate, confronto foto ↔ app, striscia dell'animazione |

## Requisiti

- Flutter 3.47.5 o successivo (Dart ≥ 3.13)
- Android: Android SDK con licenze accettate (`flutter doctor --android-licenses`)
- iOS: macOS con Xcode 16+ e CocoaPods (la build iOS non è possibile da Windows)

Verifica dell'ambiente:

```powershell
flutter doctor
```

## Installazione

```powershell
flutter pub get
```

## Esecuzione

Elenco di emulatori e dispositivi:

```powershell
flutter devices
```

Avvio sull'emulatore o dispositivo collegato (debug, con hot reload):

```powershell
flutter run
```

Per demo e registrazioni video usa la modalità **profile**: animazioni fluide come in release e avvisi di debug disattivati.

```powershell
flutter run --profile
```

Anteprima rapida nel browser (utile per controllare il layout senza emulatore):

```powershell
flutter run -d chrome
```

## Compilazione

APK Android:

```powershell
flutter build apk --release
```

App Bundle Android (Play Store):

```powershell
flutter build appbundle --release
```

iOS (su macOS):

```bash
cd ios && pod install && cd ..
flutter build ipa --release
```

> La firma di release non è configurata: Android usa il keystore di debug, iOS richiede di scegliere un team in Xcode (`ios/Runner.xcworkspace` → Signing & Capabilities).

## Test

```powershell
flutter test
```

Per rigenerare la striscia di fotogrammi dopo aver modificato la timeline:

```powershell
flutter test --update-goldens test/mascot_frames_test.dart
```

## Asset

Logo, pattern, sfondo splash e icone dell'app sono generati dagli originali in `assets/` (`buckme logo.png`, `splash_screen_bg.png`). Dopo averli sostituiti:

```powershell
python tool/build_brand_assets.py
```

(richiede Python con Pillow e SciPy: `pip install pillow scipy`)

| Asset ancora provvisorio | Dove | Note |
|---|---|---|
| Avatar (memoji) | `assets/images/avatars/jason.png`, `lucia.png` + aggiungere `- assets/images/avatars/` in `pubspec.yaml` | caricati automaticamente, nessuna modifica al codice |
| Mascotte / moneta | `lib/animations/mascot/` | la timeline resta valida, si sostituisce solo il painter |
| Video | `lib/presentation/video/video_screen.dart` | sostituire la scena con un player video |
| Colori / font | `lib/core/theme/` | unica fonte per tutta l'app |

Le foto JPEG in `assets/` sono solo riferimenti di design e **non** vengono incluse nell'app.

## Reel Instagram

`tool/reel/` monta il reel promozionale a partire da `assets/reel_buckme.MP4` (HDR iPhone → SDR, tagli a tempo su 120 BPM, hook "Vibecoding...", card del logo, didascalie animate, colonna sonora ed effetti sintetizzati da zero, −14 LUFS).

```powershell
python tool/reel/render.py
```

Output: `export/reel_buckme_instagram.mp4` (1080×1920, 30 fps, H.264 + AAC, 31,5 s). Testi e tempi delle didascalie sono in `tool/reel/make_overlay.py`, musica ed effetti in `tool/reel/make_audio.py`.
