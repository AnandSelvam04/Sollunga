import 'package:flutter/material.dart';

/// Thematic groups that organise the word bank into browsable lessons.
enum Topic {
  basics,
  everyday,
  phrases,
  daily,
  situations,
  food,
  travel,
  work,
  health,
  emotions,
  people,
  nature,
  actions,
  mind,
  time,
  places,
  society,
  advanced,
  idioms,
  phrasal,
  collocations,
  stronger,
  wordFamilies,
}

extension TopicInfo on Topic {
  String get title {
    switch (this) {
      case Topic.basics:
        return 'First Words';
      case Topic.everyday:
        return 'Everyday Talk';
      case Topic.phrases:
        return 'Spoken Phrases';
      case Topic.daily:
        return 'Daily Life';
      case Topic.situations:
        return 'Real-life Talk';
      case Topic.food:
        return 'Food & Home';
      case Topic.travel:
        return 'Travel';
      case Topic.work:
        return 'Work & Money';
      case Topic.health:
        return 'Health & Body';
      case Topic.emotions:
        return 'Emotions';
      case Topic.people:
        return 'Describing People';
      case Topic.nature:
        return 'Nature & Weather';
      case Topic.actions:
        return 'Actions';
      case Topic.mind:
        return 'Thinking & Learning';
      case Topic.time:
        return 'Time & Amount';
      case Topic.places:
        return 'Places & Things';
      case Topic.society:
        return 'People & Society';
      case Topic.advanced:
        return 'Advanced (C1–C2)';
      case Topic.idioms:
        return 'Idioms';
      case Topic.phrasal:
        return 'Phrasal Verbs';
      case Topic.collocations:
        return 'Collocations';
      case Topic.stronger:
        return 'Stronger Words (B2)';
      case Topic.wordFamilies:
        return 'Word Families';
    }
  }

  IconData get icon {
    switch (this) {
      case Topic.basics:
        return Icons.looks_one_rounded;
      case Topic.everyday:
        return Icons.chat_bubble_rounded;
      case Topic.phrases:
        return Icons.record_voice_over_rounded;
      case Topic.daily:
        return Icons.home_rounded;
      case Topic.situations:
        return Icons.forum_rounded;
      case Topic.food:
        return Icons.restaurant_rounded;
      case Topic.travel:
        return Icons.flight_takeoff_rounded;
      case Topic.work:
        return Icons.work_rounded;
      case Topic.health:
        return Icons.favorite_rounded;
      case Topic.emotions:
        return Icons.sentiment_satisfied_alt_rounded;
      case Topic.people:
        return Icons.face_rounded;
      case Topic.nature:
        return Icons.eco_rounded;
      case Topic.actions:
        return Icons.directions_run_rounded;
      case Topic.mind:
        return Icons.psychology_rounded;
      case Topic.time:
        return Icons.schedule_rounded;
      case Topic.places:
        return Icons.place_rounded;
      case Topic.society:
        return Icons.groups_rounded;
      case Topic.advanced:
        return Icons.workspace_premium_rounded;
      case Topic.idioms:
        return Icons.format_quote_rounded;
      case Topic.phrasal:
        return Icons.linear_scale_rounded;
      case Topic.collocations:
        return Icons.link_rounded;
      case Topic.stronger:
        return Icons.trending_up_rounded;
      case Topic.wordFamilies:
        return Icons.account_tree_rounded;
    }
  }

  Color get color {
    switch (this) {
      case Topic.basics:
        return const Color(0xFFF59E0B);
      case Topic.everyday:
        return const Color(0xFF0EA5E9);
      case Topic.phrases:
        return const Color(0xFFF97316);
      case Topic.daily:
        return const Color(0xFF0D9488);
      case Topic.situations:
        return const Color(0xFF7C3AED);
      case Topic.food:
        return const Color(0xFFE11D48);
      case Topic.travel:
        return const Color(0xFF0891B2);
      case Topic.work:
        return const Color(0xFF65A30D);
      case Topic.health:
        return const Color(0xFFDB2777);
      case Topic.emotions:
        return const Color(0xFFEF5DA8);
      case Topic.people:
        return const Color(0xFF6D5EF6);
      case Topic.nature:
        return const Color(0xFF1FB6A6);
      case Topic.actions:
        return const Color(0xFFFF8A3D);
      case Topic.mind:
        return const Color(0xFF3D8BFF);
      case Topic.time:
        return const Color(0xFFB45EF6);
      case Topic.places:
        return const Color(0xFFE0A13C);
      case Topic.society:
        return const Color(0xFF2ECC71);
      case Topic.advanced:
        return const Color(0xFF8E44AD);
      case Topic.idioms:
        return const Color(0xFFD4356B);
      case Topic.phrasal:
        return const Color(0xFF1C7ED6);
      case Topic.collocations:
        return const Color(0xFF12A594);
      case Topic.stronger:
        return const Color(0xFF2563EB);
      case Topic.wordFamilies:
        return const Color(0xFF9333EA);
    }
  }
}
