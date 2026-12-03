# mpenziHazina mobile app

Install Flutter, then run `flutter create .` once to add Android/iOS platform folders, followed by `flutter pub get`.

Native launcher icons are generated from the brand assets in `assets/brand/`. After changing them, run
`dart run flutter_launcher_icons` to regenerate the Android and iOS icons.

Sign-in tokens are stored persistently on the device and restored when the app reopens. New sessions
remain active until the user chooses **Log out**.

For local Android-emulator development:

```powershell
flutter run --dart-define=API_BASE=http://10.0.2.2:8000
```

For local web development, start the API as described in `../mpenzihazina-api/README.md`,
then run:

```powershell
flutter run -d chrome --dart-define=API_BASE=http://localhost:8000
```

The API allows localhost origins for development. Configure `CORS_ORIGINS` on the API with
the exact frontend origin when deploying the web app.

Release builds use the deployed HTTPS API by default. Override `API_BASE` with
`--dart-define=API_BASE=https://your-api.example.com` when building for another environment.
Debug builds keep the local emulator/web API defaults above. The generated Android manifest
includes internet access for API requests.
