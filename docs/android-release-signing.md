# Android release signing

Release builds of Sollunga are signed with **your own upload key**. Debug and
profile builds are not affected and still use Flutter's debug key.

If no key is set up, `flutter build apk` and `flutter build appbundle` stop with
a message that lists what is missing, instead of quietly signing the release
with the debug key (which Google Play rejects).

## 1. Create an upload keystore (once)

Run `keytool` (it comes with Java and with Android Studio). Keep the keystore
**outside** this repository, for example in your home folder.

macOS / Linux:

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA \
        -keysize 2048 -validity 10000 -alias upload
```

Windows (PowerShell):

```powershell
keytool -genkey -v -keystore $env:USERPROFILE\upload-keystore.jks `
        -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 `
        -alias upload
```

`keytool` asks for a keystore password, a key password and some name details.
If it says `keytool: command not found`, use the copy that ships with Android
Studio; `flutter doctor -v` shows the Java path it uses.

Back up the keystore file and both passwords somewhere safe. If you lose them,
you can't publish updates signed with the same key.

## 2. Point the build at your key

Copy the example file and fill in your values:

```bash
cp android/key.properties.example android/key.properties
```

```properties
storePassword=<keystore password>
keyPassword=<key password>
keyAlias=upload
storeFile=/Users/<you>/upload-keystore.jks
```

`storeFile` can be an absolute path (safest) or a path relative to the
`android/app` folder. `android/key.properties`, `*.jks` and `*.keystore` are
ignored by git, so they stay on your machine.

### Or use environment variables (CI)

Any value missing from `key.properties` is read from these variables instead:

| key.properties  | Environment variable          |
| --------------- | ----------------------------- |
| `storeFile`     | `SOLLUNGA_KEYSTORE_PATH`      |
| `storePassword` | `SOLLUNGA_KEYSTORE_PASSWORD`  |
| `keyAlias`      | `SOLLUNGA_KEY_ALIAS`          |
| `keyPassword`   | `SOLLUNGA_KEY_PASSWORD`       |

## 3. Build

```bash
flutter build appbundle   # for Google Play
flutter build apk         # for sideloading
```

To check which key signed an APK:

```bash
keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk
```

## Testing a release build without a key

To try a release build on your own device before you have a key, set
`SOLLUNGA_ALLOW_DEBUG_SIGNING=true`:

```bash
SOLLUNGA_ALLOW_DEBUG_SIGNING=true flutter run --release
```

The build then uses the debug key and prints a warning. Never publish a build
made this way.

More background: <https://docs.flutter.dev/deployment/android#sign-the-app>
