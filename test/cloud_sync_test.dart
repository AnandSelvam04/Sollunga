import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sollunga/services/cloud_backup.dart';
import 'package:sollunga/services/progress_backup.dart';
import 'package:sollunga/state/cloud_sync.dart';

import 'fake_cloud_backup.dart';

Future<(CloudSync, SharedPreferences)> _make(
  FakeCloudBackup cloud, {
  Map<String, Object> prefs = const {},
  DateTime Function()? clock,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  final sync = CloudSync(backup: cloud, prefs: p, clock: clock);
  await Future<void>.delayed(Duration.zero);
  return (sync, p);
}

void main() {
  test('signs in again by itself when it can', () async {
    final (sync, _) =
        await _make(FakeCloudBackup(signedInAs: 'me@example.com'));
    expect(sync.signedIn, isTrue);
    expect(sync.email, 'me@example.com');
  });

  test('stays signed out when this build has no Google setup', () async {
    final (sync, _) = await _make(
        FakeCloudBackup(isAvailable: false, signedInAs: 'me@example.com'));
    expect(sync.isAvailable, isFalse);
    expect(sync.signedIn, isFalse);
  });

  test('saving uploads the backup text and remembers when', () async {
    final now = DateTime(2026, 12, 16, 10);
    final cloud = FakeCloudBackup();
    final (sync, prefs) =
        await _make(cloud, prefs: {'xp': 80}, clock: () => now);
    await sync.signIn();
    await sync.saveNow();
    expect(ProgressBackup.parse(cloud.saved!), {'xp': 80});
    expect(sync.lastSaved, now);

    // A restart reads the time back.
    final again = CloudSync(backup: cloud, prefs: prefs);
    await Future<void>.delayed(Duration.zero);
    expect(again.lastSaved, now);
  });

  test('the save time is not part of the backup', () {
    expect(ProgressBackup.isProgressKey('cloud_last_saved'), isFalse);
  });

  test('auto-save waits between saves and needs a sign-in', () async {
    var now = DateTime(2026, 12, 16, 10);
    final cloud = FakeCloudBackup();
    final (sync, _) = await _make(cloud, clock: () => now);
    expect(await sync.autoSave(), isFalse);

    await sync.signIn();
    expect(await sync.autoSave(), isTrue);
    now = now.add(const Duration(seconds: 30));
    expect(await sync.autoSave(), isFalse);
    now = now.add(CloudSync.autoSaveGap);
    expect(await sync.autoSave(), isTrue);
    expect(cloud.uploads, 2);
  });

  test('auto-save never asks and never throws', () async {
    final cloud =
        FakeCloudBackup(signedInAs: 'me@example.com', needsPrompt: true);
    final (sync, _) = await _make(cloud);
    expect(await sync.autoSave(), isFalse);
    cloud.failWith = 'offline';
    expect(await sync.autoSave(), isFalse);
    expect(cloud.uploads, 0);
  });

  test('restore replaces progress with the copy in Drive', () async {
    final cloud = FakeCloudBackup(
      signedInAs: 'me@example.com',
      saved: '{"app":"sollunga","version":1,"data":{"xp":500}}',
    );
    final (sync, prefs) = await _make(cloud, prefs: {'xp': 10});
    expect(await sync.restore(), isTrue);
    expect(prefs.getInt('xp'), 500);
  });

  test('restore says when Drive has nothing yet', () async {
    final (sync, prefs) = await _make(
        FakeCloudBackup(signedInAs: 'me@example.com'),
        prefs: {'xp': 10});
    expect(await sync.restore(), isFalse);
    expect(prefs.getInt('xp'), 10);
  });

  test('a broken copy in Drive is refused', () async {
    final (sync, prefs) = await _make(
        FakeCloudBackup(signedInAs: 'me@example.com', saved: 'not json'),
        prefs: {'xp': 10});
    expect(sync.restore(), throwsA(isA<CloudBackupException>()));
    await Future<void>.delayed(Duration.zero);
    expect(prefs.getInt('xp'), 10);
    expect(sync.busy, isFalse);
  });

  test('signing out forgets the account', () async {
    final (sync, _) =
        await _make(FakeCloudBackup(signedInAs: 'me@example.com'));
    await sync.signOut();
    expect(sync.signedIn, isFalse);
  });

  test('Google Drive is off until a web client ID is set', () {
    expect(GoogleDriveBackup(serverClientId: '').isAvailable, isFalse);
    expect(
        GoogleDriveBackup(serverClientId: 'x.apps.googleusercontent.com')
            .isAvailable,
        isTrue);
  });
}
