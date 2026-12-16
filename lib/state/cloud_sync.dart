import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/cloud_backup.dart';
import '../services/progress_backup.dart';

/// Saves the learner's progress to their Google Drive and brings it back.
///
/// Once signed in, progress is saved by itself when the learner leaves the
/// app (at most every [autoSaveGap]); they can also save or restore by hand.
class CloudSync extends ChangeNotifier {
  CloudSync({
    required CloudBackup backup,
    SharedPreferences? prefs,
    DateTime Function()? clock,
  })  : _backup = backup,
        _prefs = prefs,
        _clock = clock ?? DateTime.now {
    _start();
  }

  static const _kLastSaved = 'cloud_last_saved';
  static const Duration autoSaveGap = Duration(minutes: 2);

  final CloudBackup _backup;
  final DateTime Function() _clock;
  SharedPreferences? _prefs;

  String? _email;
  DateTime? _lastSaved;
  bool _busy = false;

  bool get isAvailable => _backup.isAvailable;

  /// The signed-in Google account, or null.
  String? get email => _email;
  bool get signedIn => _email != null;

  /// When progress was last saved to Drive from this phone.
  DateTime? get lastSaved => _lastSaved;
  bool get busy => _busy;

  Future<SharedPreferences> get _store async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<void> _start() async {
    final p = await _store;
    final saved = p.getString(_kLastSaved);
    _lastSaved = saved == null ? null : DateTime.tryParse(saved)?.toLocal();
    if (_backup.isAvailable) _email = await _backup.signInSilently();
    notifyListeners();
  }

  Future<T> _run<T>(Future<T> Function() work) async {
    _busy = true;
    notifyListeners();
    try {
      return await work();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Asks the learner to sign in with Google. Throws [CloudBackupException].
  Future<void> signIn() => _run(() async {
        _email = await _backup.signIn();
      });

  Future<void> signOut() => _run(() async {
        await _backup.signOut();
        _email = null;
      });

  /// Saves progress to Drive now. Throws [CloudBackupException].
  Future<void> saveNow() => _run(() => _upload(prompt: true));

  Future<void> _upload({required bool prompt}) async {
    final p = await _store;
    await _backup.upload(ProgressBackup.export(p, now: _clock()),
        prompt: prompt);
    _lastSaved = _clock();
    await p.setString(_kLastSaved, _lastSaved!.toUtc().toIso8601String());
  }

  /// Saves without asking anything, when signed in and not saved in the last
  /// [autoSaveGap]. Returns whether it saved. Never throws.
  Future<bool> autoSave() async {
    if (!signedIn || _busy) return false;
    final last = _lastSaved;
    if (last != null && _clock().difference(last) < autoSaveGap) return false;
    try {
      await _upload(prompt: false);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Replaces the progress on this phone with the copy in Drive. Returns
  /// false when Drive has no copy yet. The caller reloads the controllers.
  /// Throws [CloudBackupException].
  Future<bool> restore() => _run(() async {
        final text = await _backup.download();
        if (text == null) return false;
        try {
          await ProgressBackup.restore(await _store, text);
        } on FormatException {
          throw const CloudBackupException(
              "The copy in Google Drive couldn't be read.");
        }
        return true;
      });
}
