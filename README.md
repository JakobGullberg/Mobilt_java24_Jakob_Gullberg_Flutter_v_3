# Flutter v.3 – Rapport & README

## Om appen
Denna app är framtagen för Uppgift 4 (Flutter v.3) och fungerar på både **Android** och **Web**. 
Den har två sidor (Home och Details) med navigation via **GoRouter**. UI innehåller flera interaktiva widgets (**TextFormField**, **Switch**, **ElevatedButton**).
Media visas från både lokal resurs (`assets/images/grit.png`) och webben (`Image.network`).

## Data & API
Extra-kriteriet uppfylls via **shared_preferences**; användarens **namn** och **nyhetsbrevsval** sparas och läses vid uppstart. 
På **Web** sparas detta i Local Storage **per origin** (protokoll + host + port). 
Under utveckling behöver därför **samma port** användas, t.ex.:

```bash
flutter run -d chrome --web-port 49494
```
Appen hämtar skämt via **JokeAPI** (`https://v2.jokeapi.dev`).

## Ikoner
- **Android**: genererad med **flutter_launcher_icons** (adaptive foreground + background).
- **Web**: `web/favicon.png` (t.ex. 48×48).  
  Se konfiguration i `pubspec.yaml` och kör:
- 
```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

## Kör så här.
```bash
# 1) Hämta paket
flutter pub get

# 2) Web (lås port för stabil lagring)
flutter run -d chrome --web-port 49494

# 3) Android (emulator eller enhet)
flutter doctor --android-licenses
flutter run -d android
```

## Bygg (Release)
```bash
# Android APK (release)
flutter build apk --release
# -> build/app/outputs/flutter-apk/app-release.apk

# Web (release)
flutter build web
# -> build/web/
```
Ladda ner release-filerna från projektets GitHub Releases: app-release.apk (Android) och flutter_v3_web.zip (Web);
webben kan köras lokalt genom att packa upp zipen och starta en enkel server 
(t.ex. python3 -m http.server 8080).


## Repo
```
Mobilt_java24_Jakob_Gullberg_Flutter_v_3
```

