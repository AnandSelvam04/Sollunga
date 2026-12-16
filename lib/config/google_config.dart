/// Google Cloud settings for saving progress to Google Drive.
class GoogleConfig {
  GoogleConfig._();

  /// The client ID of the *Web application* OAuth client in the Sollunga
  /// Google Cloud project. Google sign-in on Android needs it as the
  /// "server client ID". It is a public identifier, not a secret.
  ///
  /// When it is empty, Google Drive saving is hidden. A build can also set
  /// it with `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`.
  static const String serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '459068318948-uu3q0o2775uvfig4vte0tu4fgq0a3j3u.apps.googleusercontent.com',
  );

  static bool get isSet => serverClientId.isNotEmpty;
}
