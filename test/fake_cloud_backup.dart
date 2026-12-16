import 'package:sollunga/services/cloud_backup.dart';

/// Keeps the "cloud" copy in memory, for tests.
class FakeCloudBackup implements CloudBackup {
  FakeCloudBackup({
    this.isAvailable = true,
    this.signedInAs,
    this.saved,
    this.failWith,
    this.needsPrompt = false,
  });

  @override
  final bool isAvailable;

  /// The account that silent sign-in finds.
  String? signedInAs;

  /// The text "in Drive".
  String? saved;

  /// When set, every call throws this message.
  String? failWith;

  /// When true, uploads without a prompt fail, as if access must be allowed.
  bool needsPrompt;

  int uploads = 0;
  String email = 'learner@example.com';

  void _check() {
    if (failWith != null) throw CloudBackupException(failWith!);
  }

  @override
  Future<String?> signInSilently() async => signedInAs;

  @override
  Future<String> signIn() async {
    _check();
    return signedInAs = email;
  }

  @override
  Future<void> signOut() async => signedInAs = null;

  @override
  Future<void> upload(String text, {bool prompt = true}) async {
    _check();
    if (!prompt && needsPrompt) {
      throw const CloudBackupException('needs OK');
    }
    uploads++;
    saved = text;
  }

  @override
  Future<String?> download({bool prompt = true}) async {
    _check();
    return saved;
  }
}
