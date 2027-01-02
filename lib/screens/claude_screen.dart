import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/claude_message.dart';
import '../services/claude_app.dart';
import '../theme/app_theme.dart';
import '../widgets/tamil_hint.dart';

/// Copies a ready message about what the learner is practising and opens the
/// Claude app, where they paste it and have a real conversation. Sollunga
/// sends nothing to Claude and never sees the conversation.
class ClaudeScreen extends StatefulWidget {
  const ClaudeScreen({super.key, required this.topic});

  final ClaudeTopic topic;

  static const String label = 'Practise with Claude';
  static const IconData icon = Icons.chat_rounded;
  static const List<Color> colors = [Color(0xFF6D5EF6), Color(0xFFEC4899)];

  static Future<void> show(BuildContext context, ClaudeTopic topic) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ClaudeScreen(topic: topic)),
      );

  @override
  State<ClaudeScreen> createState() => _ClaudeScreenState();
}

enum _Status { ready, opened, missing, copyFailed }

class _ClaudeScreenState extends State<ClaudeScreen> {
  String? _message;
  _Status _status = _Status.ready;
  bool _busy = false;

  /// Set when neither the Play Store nor the browser would open.
  bool _nothingOpened = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (!mounted) return;
      setState(
          () => _message = ClaudeMessage.fromPrefs(widget.topic, prefs));
    });
  }

  Future<void> _copyAndOpen() async {
    final message = _message;
    if (message == null || _busy) return;
    final claude = context.read<ClaudeApp>();
    setState(() {
      _busy = true;
      _nothingOpened = false;
    });
    var status = _Status.copyFailed;
    try {
      await Clipboard.setData(ClipboardData(text: message));
      status = await claude.open() ? _Status.opened : _Status.missing;
    } on PlatformException {
      // The phone wouldn't copy it, so there is nothing to paste yet.
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = status;
    });
  }

  Future<void> _openInstead(Future<bool> Function() open) async {
    final opened = await open();
    if (mounted) setState(() => _nothingOpened = !opened);
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppTheme.muted(context);
    final message = _message;
    return Scaffold(
      appBar: AppBar(title: const Text(ClaudeScreen.label)),
      body: SafeArea(
        child: message == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  Text(
                    widget.topic.title,
                    key: const Key('claude-topic'),
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Have a real conversation in the Claude app, and get your '
                    'mistakes corrected with Tamil help.',
                    style: TextStyle(color: muted, fontSize: 15),
                  ),
                  const SizedBox(height: 16),
                  _step(context, 1,
                      'Tap the button below. Your message is copied and '
                      'Claude opens.'),
                  _step(context, 2,
                      'In Claude, press and hold the message box, then tap '
                      'Paste.'),
                  _step(context, 3, 'Send it, and start talking.'),
                  const TamilHint(
                    '1. கீழே உள்ள பொத்தானைத் தொடுங்கள். செய்தி '
                    'நகலெடுக்கப்பட்டு, Claude திறக்கும்.\n'
                    '2. Claude-இல் செய்தி எழுதும் இடத்தை அழுத்திப் பிடித்து, '
                    'Paste என்பதைத் தொடுங்கள்.\n'
                    '3. அனுப்பிவிட்டுப் பேசத் தொடங்குங்கள்.',
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    key: const Key('claude-open'),
                    onPressed: _busy ? null : _copyAndOpen,
                    icon: const Icon(Icons.copy_rounded),
                    label: Text(_status == _Status.ready
                        ? 'Copy and open Claude'
                        : 'Copy and open again'),
                  ),
                  ..._result(context),
                  const SizedBox(height: 22),
                  Text('YOUR MESSAGE',
                      style: TextStyle(
                          color: muted,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          fontSize: 12)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.card(context),
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                    ),
                    child: SelectableText(
                      message,
                      key: const Key('claude-message'),
                      style: const TextStyle(fontSize: 14.5, height: 1.45),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Claude is a separate app made by Anthropic, and is not '
                    'part of Sollunga. You need your own Claude account (18 '
                    'or over), and your chats count toward its limits. '
                    "Sollunga can't see them or add them to your progress. "
                    'The message has only what you see here, never your name '
                    'or scores.',
                    key: const Key('claude-note'),
                    style: TextStyle(color: muted, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _step(BuildContext context, int number, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: AppTheme.primary.withOpacity(0.14),
              child: Text('$number',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                      color: AppTheme.readable(context, AppTheme.primary),
                      fontSize: 13,
                      fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 10),
            Expanded(
                child: Text(text,
                    style: const TextStyle(fontSize: 15.5, height: 1.4))),
          ],
        ),
      );

  /// What happened after the button was pressed, for when the learner comes
  /// back or Claude couldn't open.
  List<Widget> _result(BuildContext context) {
    switch (_status) {
      case _Status.ready:
        return const [];
      case _Status.opened:
        return [
          _panel(
            context,
            key: const Key('claude-copied'),
            icon: Icons.check_circle_rounded,
            color: AppTheme.correct,
            text: 'Your message is copied. Paste it in Claude and send it.',
            tamil: 'செய்தி நகலெடுக்கப்பட்டது. அதை Claude-இல் ஒட்டி '
                '(Paste), அனுப்புங்கள்.',
          ),
        ];
      case _Status.copyFailed:
        return [
          _panel(
            context,
            key: const Key('claude-copy-failed'),
            icon: Icons.error_rounded,
            color: AppTheme.wrong,
            text: "Your phone didn't copy the message. Press and hold the "
                'message below to copy it, then open Claude yourself.',
            tamil: 'செய்தி நகலாகவில்லை. கீழே உள்ள செய்தியை அழுத்திப் பிடித்து '
                'நகலெடுத்து, பிறகு Claude-ஐத் திறங்கள்.',
          ),
        ];
      case _Status.missing:
        final claude = context.read<ClaudeApp>();
        return [
          _panel(
            context,
            key: const Key('claude-missing'),
            icon: Icons.info_rounded,
            color: AppTheme.streakColor,
            text: "The Claude app didn't open. It may not be on this phone. "
                'Your message is copied, so you can get the app or use your '
                'browser, then paste it there.',
            tamil: 'Claude செயலி திறக்கவில்லை. அது இந்தப் போனில் இல்லாமல் '
                'இருக்கலாம். செய்தி நகலெடுக்கப்பட்டுள்ளது. செயலியை '
                'நிறுவுங்கள், அல்லது பிரவுசரில் திறந்து ஒட்டுங்கள் (Paste).',
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            key: const Key('claude-store'),
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48)),
            onPressed: () => _openInstead(claude.openStore),
            child: const Text('Get the Claude app'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('claude-website'),
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48)),
            onPressed: () => _openInstead(claude.openWebsite),
            child: const Text('Use Claude in the browser'),
          ),
          if (_nothingOpened)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                "That didn't open on this phone. Open your browser, go to "
                'claude.ai and paste your message there.',
                key: const Key('claude-nothing-opened'),
                style: TextStyle(color: AppTheme.muted(context)),
              ),
            ),
        ];
    }
  }

  Widget _panel(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required Color color,
    required String text,
    required String tamil,
  }) =>
      Semantics(
        liveRegion: true,
        child: Container(
          key: key,
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text,
                        style: const TextStyle(
                            fontSize: 15.5,
                            height: 1.4,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(tamil,
                        style: TextStyle(
                            color: AppTheme.muted(context),
                            fontSize: 14,
                            height: 1.45)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

/// The button that opens [ClaudeScreen] from a lesson or a conversation.
class ClaudeButton extends StatelessWidget {
  const ClaudeButton({super.key, required this.topic});

  final ClaudeTopic topic;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        key: const Key('claude-button'),
        style:
            OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        onPressed: () => ClaudeScreen.show(context, topic),
        icon: const Icon(ClaudeScreen.icon),
        label: const Text(ClaudeScreen.label),
      );
}
