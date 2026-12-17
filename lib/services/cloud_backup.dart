import 'dart:async';
import 'dart:convert';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;

import '../config/google_config.dart';

/// Something went wrong signing in or reaching the cloud. [message] is fit
/// to show the learner.
class CloudBackupException implements Exception {
  const CloudBackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Keeps one copy of the learner's backup text in their own cloud storage.
abstract class CloudBackup {
  /// Whether this build can use the cloud at all.
  bool get isAvailable;

  /// Signs in again without asking, if the learner signed in before.
  /// Returns their email, or null.
  Future<String?> signInSilently();

  /// Asks the learner to sign in. Returns their email.
  Future<String> signIn();

  Future<void> signOut();

  /// Saves [text], replacing the copy saved before.
  ///
  /// With [prompt] false it never shows anything: if the learner would have
  /// to allow access first, it throws.
  Future<void> upload(String text, {bool prompt = true});

  /// The saved text, or null when nothing is saved yet.
  Future<String?> download({bool prompt = true});
}

/// Saves the backup as one file in the app's private folder in the learner's
/// Google Drive (the "appDataFolder"). Only Sollunga can see that folder;
/// it doesn't show in the learner's Drive files.
class GoogleDriveBackup implements CloudBackup {
  GoogleDriveBackup({String? serverClientId})
      : _serverClientId = serverClientId ?? GoogleConfig.serverClientId;

  static const String fileName = 'sollunga-progress.json';
  static const List<String> scopes = [drive.DriveApi.driveAppdataScope];

  final String _serverClientId;
  GoogleSignInAccount? _account;
  Future<void>? _ready;

  GoogleSignIn get _signIn => GoogleSignIn.instance;

  @override
  bool get isAvailable => _serverClientId.isNotEmpty;

  Future<void> _init() =>
      _ready ??= _signIn.initialize(serverClientId: _serverClientId);

  @override
  Future<String?> signInSilently() async {
    if (!isAvailable) return null;
    try {
      await _init();
      _account = await _signIn.attemptLightweightAuthentication();
      return _account?.email;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String> signIn() async {
    if (!isAvailable) {
      throw const CloudBackupException(
          'Google Drive saving is not set up in this build.');
    }
    try {
      await _init();
      final account = await _signIn.authenticate(scopeHint: scopes);
      _account = account;
      // Ask for Drive access straight away, while the learner is here.
      await account.authorizationClient.authorizeScopes(scopes);
      return account.email;
    } on GoogleSignInException catch (e) {
      throw CloudBackupException(signInMessage(e));
    }
  }

  @override
  Future<void> signOut() async {
    _account = null;
    if (!isAvailable) return;
    try {
      await _init();
      await _signIn.signOut();
    } catch (_) {
      // Signed out on this phone either way.
    }
  }

  Future<drive.DriveApi> _api({required bool prompt}) async {
    final account = _account;
    if (account == null) {
      throw const CloudBackupException('Sign in with Google first.');
    }
    try {
      var auth =
          await account.authorizationClient.authorizationForScopes(scopes);
      if (auth == null) {
        if (!prompt) {
          throw const CloudBackupException('Google Drive needs your OK again.');
        }
        auth = await account.authorizationClient.authorizeScopes(scopes);
      }
      return drive.DriveApi(auth.authClient(scopes: scopes));
    } on GoogleSignInException catch (e) {
      throw CloudBackupException(signInMessage(e));
    }
  }

  Future<T> _call<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on CloudBackupException {
      rethrow;
    } on drive.DetailedApiRequestError catch (e) {
      throw CloudBackupException(driveMessage(e));
    } catch (_) {
      throw const CloudBackupException(
          "Couldn't reach Google Drive. Check your internet and try again.");
    }
  }

  Future<String?> _fileId(drive.DriveApi api) async {
    final list = await api.files.list(
      spaces: 'appDataFolder',
      q: "name = '$fileName'",
      $fields: 'files(id)',
      pageSize: 1,
    );
    final files = list.files ?? const <drive.File>[];
    return files.isEmpty ? null : files.first.id;
  }

  @override
  Future<void> upload(String text, {bool prompt = true}) async {
    final api = await _api(prompt: prompt);
    await _call(() async {
      final bytes = utf8.encode(text);
      final media = drive.Media(Stream.value(bytes), bytes.length,
          contentType: 'application/json');
      final id = await _fileId(api);
      if (id == null) {
        await api.files.create(
          drive.File()
            ..name = fileName
            ..parents = ['appDataFolder'],
          uploadMedia: media,
        );
      } else {
        await api.files.update(drive.File(), id, uploadMedia: media);
      }
    });
  }

  @override
  Future<String?> download({bool prompt = true}) async {
    final api = await _api(prompt: prompt);
    return _call(() async {
      final id = await _fileId(api);
      if (id == null) return null;
      final media = await api.files.get(id,
          downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;
      return utf8.decodeStream(media.stream);
    });
  }

  @visibleForTesting
  static String signInMessage(GoogleSignInException e) {
    switch (e.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Sign-in was cancelled.';
      case GoogleSignInExceptionCode.clientConfigurationError:
      case GoogleSignInExceptionCode.providerConfigurationError:
        return "Google sign-in isn't set up right for this app yet."
            '${_details(e)}';
      default:
        return "Couldn't sign in with Google. Check your internet and try "
            'again.${_details(e)}';
    }
  }

  /// Google's own words for the problem, so it can be looked up.
  /// Google Drive answered with an error, for example because the Drive API
  /// is not turned on in the Google Cloud project.
  @visibleForTesting
  static String driveMessage(drive.DetailedApiRequestError e) {
    final message = e.message?.trim();
    final text = message == null || message.isEmpty
        ? '${e.status}'
        : '${e.status}: $message';
    return "Couldn't reach Google Drive.\n\nDetails: $text";
  }

  static String _details(GoogleSignInException e) {
    final description = e.description?.trim();
    final text = description == null || description.isEmpty
        ? e.code.name
        : '${e.code.name}: $description';
    return '\n\nDetails: $text';
  }
}
