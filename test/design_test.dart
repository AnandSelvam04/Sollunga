// The calmer Today page, practice groups and lesson progress.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/grammar_lessons.dart';
import 'package:sollunga/screens/grammar_screen.dart';
import 'package:sollunga/services/speaker.dart';
import 'package:sollunga/state/progress_controller.dart';
import 'package:sollunga/widgets/home/daily_review_card.dart';
import 'package:sollunga/widgets/lesson_book.dart';

import 'fake_speaker.dart';

void main() {
  test('the review shows today\'s words, not every word', () {
    expect(DailyReviewCard.badge(1282, 8), '8 words today');
    expect(DailyReviewCard.badge(3, 8), '3 words today');
    expect(DailyReviewCard.badge(0, 8), 'All caught up');
  });

  test('a lesson is done with most of its questions right', () {
    expect(lessonDone(6, 6), isTrue);
    expect(lessonDone(5, 6), isTrue);
    expect(lessonDone(4, 6), isFalse);
    expect(lessonDone(0, 0), isFalse);
  });

  testWidgets('the grammar list shows how many lessons are done',
      (tester) async {
    final first = GrammarLessons.all.first;
    SharedPreferences.setMockInitialValues(
        {'grammar_best_${first.id}': first.questions.length});
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProgressController(prefs: prefs)),
        Provider<Speaker>.value(value: FakeSpeaker()),
      ],
      child: const MaterialApp(home: GrammarScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lesson-progress')), findsOneWidget);
    expect(find.text('1 of ${GrammarLessons.all.length} done'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets('the practice button stays visible on a lesson', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProgressController()),
        Provider<Speaker>.value(value: FakeSpeaker()),
      ],
      child: MaterialApp(
          home: GrammarLessonScreen(lesson: GrammarLessons.all.first)),
    ));
    await tester.pumpAndSettle();
    final button = find.byKey(const Key('lesson-practise'));
    expect(button, findsOneWidget);
    expect(tester.getBottomLeft(button).dy, lessThanOrEqualTo(800));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 6'), findsOneWidget);
    expect(find.byKey(const Key('lesson-practise')), findsNothing);
  });
}
