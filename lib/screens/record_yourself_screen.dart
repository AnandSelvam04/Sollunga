import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/fluency_lessons.dart';
import '../data/sentence_patterns.dart';
import '../services/speaker.dart';
import '../services/voice_recorder.dart';
import '../theme/app_theme.dart';
import '../widgets/tamil_hint.dart';

/// Hear a sentence, record yourself saying it, and play both to compare.
class RecordYourselfScreen extends StatefulWidget {
  const RecordYourselfScreen({super.key, this.random});

  final Random? random;

  static const List<Color> colors = [Color(0xFF06B6D4), Color(0xFF3B82F6)];

  /// Sentences to practise: ready sentences from Speak without struggle
  /// and the sentence patterns. Tamil-to-English lines keep only the
  /// English.
  static List<String> sentences() => {
        for (final l in FluencyLessons.all)
          for (final e in l.examples)
            if (!e.contains('(') && e.length <= 70)
              e.contains('→') ? e.split('→').last.split('/').first.trim() : e,
        for (final p in SentencePatterns.all) ...p.examples,
      }.where((s) => s.split(' ').length >= 3).toList();

  @override
  State<RecordYourselfScreen> createState() => _RecordYourselfScreenState();
}

class _RecordYourselfScreenState extends State<RecordYourselfScreen> {
  late final Random _random = widget.random ?? Random();
  late final List<String> _all = RecordYourselfScreen.sentences()
    ..shuffle(_random);
  int _index = 0;
  bool _recording = false;
  bool _hasRecording = false;
  String? _problem;

  late final VoiceRecorder _recorder = context.read<VoiceRecorder>();
  late final Speaker _speaker = context.read<Speaker>();

  String get _sentence => _all.isEmpty ? 'Hello, how are you?' : _all[_index];

  @override
  void dispose() {
    if (_recording) _recorder.stop();
    _recorder.stopPlaying();
    super.dispose();
  }

  Future<void> _toggleRecord() async {
    if (_recording) {
      final ok = await _recorder.stop();
      if (!mounted) return;
      setState(() {
        _recording = false;
        _hasRecording = ok;
        _problem = ok ? null : "I couldn't save the recording. Try again.";
      });
      return;
    }
    await _speaker.stop();
    final ok = await _recorder.start();
    if (!mounted) return;
    setState(() {
      _recording = ok;
      _hasRecording = false;
      _problem = ok
          ? null
          : "I can't use the microphone. Please allow it for Sollunga in "
              "your phone's settings.";
    });
  }

  void _next() {
    if (_recording) _recorder.stop();
    _recorder.stopPlaying();
    setState(() {
      _index = (_index + 1) % max(_all.length, 1);
      _recording = false;
      _hasRecording = false;
      _problem = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = RecordYourselfScreen.colors.first;
    return Scaffold(
      appBar: AppBar(title: const Text('Record yourself')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const Text(
            'Hear the sentence, say it and record it, then play your voice. '
            'Compare the two, and try again until they sound alike.',
            style: TextStyle(fontSize: 15),
          ),
          const TamilHint(
              'வாக்கியத்தைக் கேளுங்கள், அதைச் சொல்லிப் பதிவு செய்யுங்கள், பிறகு உங்கள் குரலைக் கேட்டு ஒப்பிடுங்கள். பதிவு உங்கள் போனில் மட்டுமே இருக்கும்.'),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(AppTheme.radius),
            ),
            child: Text(_sentence,
                key: const Key('record-sentence'),
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const Key('record-hear-model'),
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52)),
            onPressed: () => _speaker.speak(_sentence),
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('1. Hear it'),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            key: const Key('record-toggle'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: _recording ? AppTheme.wrong : color,
            ),
            onPressed: _toggleRecord,
            icon: Icon(_recording ? Icons.stop_rounded : Icons.mic_rounded),
            label: Text(_recording ? 'Stop recording' : '2. Record yourself'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('record-play'),
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52)),
            onPressed: _hasRecording ? _recorder.play : null,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('3. Play my voice'),
          ),
          if (_problem != null) ...[
            const SizedBox(height: 12),
            Text(_problem!,
                key: const Key('record-problem'),
                style: TextStyle(
                    color: AppTheme.readable(context, AppTheme.wrong))),
          ],
          const SizedBox(height: 20),
          TextButton.icon(
            key: const Key('record-next'),
            onPressed: _next,
            icon: const Icon(Icons.skip_next_rounded),
            label: const Text('Next sentence'),
          ),
        ],
      ),
    );
  }
}
