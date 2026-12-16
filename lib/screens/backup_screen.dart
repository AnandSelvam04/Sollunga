import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/cloud_backup.dart';
import '../services/progress_backup.dart';
import '../state/cloud_sync.dart';
import '../state/lesson_mistakes.dart';
import '../state/plan_controller.dart';
import '../state/progress_controller.dart';
import '../state/srs_controller.dart';
import '../state/voice_settings.dart';
import '../theme/app_theme.dart';

/// Lets the learner copy their progress as text and paste it back later,
/// for example when they move to a new phone.
class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final _pasted = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _pasted.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    final prefs = await SharedPreferences.getInstance();
    final text = ProgressBackup.export(prefs);
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Backup copied. Paste it somewhere safe, like a note '
          'or a message to yourself.'),
    ));
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || !mounted) return;
    setState(() {
      _pasted.text = text;
      _error = null;
    });
  }

  Future<void> _restore() async {
    final text = _pasted.text;
    try {
      ProgressBackup.parse(text);
    } on FormatException catch (e) {
      setState(() => _error = e.message);
      return;
    }
    final reload = _reloader();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore this backup?'),
        content: const Text(
            'Your progress on this phone will be replaced by the backup.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('backup-confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;
    setState(() => _busy = true);
    final prefs = await SharedPreferences.getInstance();
    await ProgressBackup.restore(prefs, text);
    await reload();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = null;
      _pasted.clear();
    });
    messenger.showSnackBar(const SnackBar(content: Text('Progress restored.')));
  }

  /// Reloads every controller after saved progress was replaced.
  Future<void> Function() _reloader() {
    final progress = context.read<ProgressController>();
    final srs = context.read<SrsController>();
    final plan = context.read<PlanController>();
    final mistakes = context.read<LessonMistakes?>();
    final voice = context.read<VoiceSettings?>();
    return () async {
      await progress.reload();
      await srs.reload();
      await plan.reload();
      await mistakes?.reload();
      await voice?.reload();
    };
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _cloud(Future<String?> Function() action) async {
    try {
      final message = await action();
      if (message != null && mounted) _say(message);
    } on CloudBackupException catch (e) {
      if (mounted) _say(e.message);
    }
  }

  Future<void> _restoreFromDrive(CloudSync cloud) async {
    final reload = _reloader();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore from Google Drive?'),
        content: const Text('Your progress on this phone will be replaced by '
            'the copy saved in your Google Drive.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('drive-restore-confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;
    await _cloud(() async {
      if (!await cloud.restore()) {
        return 'Nothing is saved in your Google Drive yet.';
      }
      await reload();
      return 'Progress restored from Google Drive.';
    });
  }

  Widget _driveSection(CloudSync cloud, TextStyle muted) {
    final saved = cloud.lastSaved;
    final savedText = saved == null
        ? 'Not saved to Drive from this phone yet.'
        : 'Last saved ${MaterialLocalizations.of(context).formatMediumDate(saved)}'
            ' at ${TimeOfDay.fromDateTime(saved).format(context)}.';
    return Card(
      key: const Key('drive-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cloud_done_rounded),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Google Drive',
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                if (cloud.busy)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (!cloud.signedIn) ...[
              Text(
                'Sign in with your Google account to keep your progress in '
                'your own Google Drive. It goes in a private folder that only '
                'Sollunga can see, and it saves by itself when you leave the '
                'app.',
                style: muted,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('drive-sign-in'),
                onPressed: cloud.busy
                    ? null
                    : () => _cloud(() async {
                          await cloud.signIn();
                          return 'Signed in as ${cloud.email}.';
                        }),
                icon: const Icon(Icons.login_rounded),
                label: const Text('Sign in with Google'),
              ),
            ] else ...[
              Text('Signed in as ${cloud.email}',
                  key: const Key('drive-email'),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(savedText, key: const Key('drive-last-saved'), style: muted),
              Text('Saves by itself when you leave the app.', style: muted),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    key: const Key('drive-save'),
                    onPressed: cloud.busy
                        ? null
                        : () => _cloud(() async {
                              await cloud.saveNow();
                              return 'Progress saved to Google Drive.';
                            }),
                    icon: const Icon(Icons.cloud_upload_rounded),
                    label: const Text('Save now'),
                  ),
                  OutlinedButton.icon(
                    key: const Key('drive-restore'),
                    onPressed:
                        cloud.busy ? null : () => _restoreFromDrive(cloud),
                    icon: const Icon(Icons.cloud_download_rounded),
                    label: const Text('Restore from Drive'),
                  ),
                  TextButton(
                    key: const Key('drive-sign-out'),
                    onPressed: cloud.busy
                        ? null
                        : () => _cloud(() async {
                              await cloud.signOut();
                              return 'Signed out of Google.';
                            }),
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cloud = context.watch<CloudSync?>();
    final progress = context.watch<ProgressController>();
    final srs = context.watch<SrsController>();
    final muted = TextStyle(color: AppTheme.muted(context));
    return Scaffold(
      appBar: AppBar(title: const Text('Back up progress')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (cloud != null && cloud.isAvailable) ...[
            _driveSection(cloud, muted),
            const SizedBox(height: 24),
          ],
          Text('Save your progress',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Copy your progress as text and keep it in a note or a message '
            'to yourself. You can paste it back here later, even on a new '
            'phone.',
            style: muted,
          ),
          const SizedBox(height: 8),
          Text(
            'Right now: ${progress.xp} XP, level ${progress.level}, '
            '${srs.learnedCount} words practised.',
            key: const Key('backup-summary'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('backup-copy'),
            onPressed: _copy,
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy backup'),
          ),
          const SizedBox(height: 32),
          Text('Restore from a backup',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
              'Paste the backup text below. It replaces the progress on '
              'this phone.',
              style: muted),
          const SizedBox(height: 12),
          TextField(
            key: const Key('backup-text'),
            controller: _pasted,
            minLines: 3,
            maxLines: 6,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: 'Paste your backup here',
              errorText: _error,
              errorMaxLines: 3,
              suffixIcon: IconButton(
                tooltip: 'Paste',
                onPressed: _paste,
                icon: const Icon(Icons.content_paste_rounded),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('backup-restore'),
            onPressed: _busy ? null : _restore,
            icon: const Icon(Icons.restore_rounded),
            label: const Text('Restore'),
          ),
        ],
      ),
    );
  }
}
