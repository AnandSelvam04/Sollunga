import '../models/grammar_lesson.dart';

/// Short offline grammar lessons, ordered from beginner to advanced.
class GrammarLessons {
  const GrammarLessons._();

  static const List<GrammarLesson> all = [
    GrammarLesson(
      id: 'present-simple',
      title: 'Present simple',
      level: 1,
      summary: 'Habits, routines and facts',
      rules: [
        'Use it for things that happen regularly or are always true.',
        'With he, she or it, add -s or -es to the verb: she works, he watches.',
        'For questions and negatives use do or does: Do you like tea? She doesn\'t eat meat.'
      ],
      examples: [
        'I drink tea every morning.',
        'My brother works in a bank.',
        'Water boils at 100 degrees.'
      ],
      questions: [
        GrammarQuestion(
          prompt: 'She ___ to school by bus.',
          options: ['go', 'goes', 'going'],
          answer: 'goes',
          why: 'With she, add -es to go.',
        ),
        GrammarQuestion(
          prompt: 'They ___ cricket on Sundays.',
          options: ['plays', 'play', 'playing'],
          answer: 'play',
          why: 'With they, use the base verb.',
        ),
        GrammarQuestion(
          prompt: '___ your father speak Hindi?',
          options: ['Do', 'Does', 'Is'],
          answer: 'Does',
          why: 'Use does for questions with he, she or it.',
        ),
        GrammarQuestion(
          prompt: 'I ___ like spicy food.',
          options: ['doesn\'t', 'don\'t', 'not'],
          answer: 'don\'t',
          why: 'Use don\'t with I, you, we and they.',
        ),
        GrammarQuestion(
          prompt: 'The sun ___ in the east.',
          options: ['rise', 'rises', 'rising'],
          answer: 'rises',
          why: 'A fact about the sun: it, so add -s.',
        ),
        GrammarQuestion(
          prompt: 'He usually ___ his homework after dinner.',
          options: ['do', 'does', 'doing'],
          answer: 'does',
          why: 'With he, do becomes does.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'present-continuous',
      title: 'Present continuous',
      level: 1,
      summary: 'Things happening right now',
      rules: [
        'Use am, is or are plus a verb ending in -ing.',
        'Use it for actions happening now or around now.',
        'Words like now, right now and at the moment often go with it.'
      ],
      examples: [
        'I am cooking dinner right now.',
        'She is studying for an exam this week.',
        'Look! It is raining.'
      ],
      questions: [
        GrammarQuestion(
          prompt: 'Please be quiet. The baby ___.',
          options: ['sleeps', 'is sleeping', 'sleep'],
          answer: 'is sleeping',
          why: 'It is happening now, so use is plus -ing.',
        ),
        GrammarQuestion(
          prompt: 'We ___ to music at the moment.',
          options: ['are listening', 'listen', 'is listening'],
          answer: 'are listening',
          why: 'With we, use are plus -ing.',
        ),
        GrammarQuestion(
          prompt: 'I ___ a book about India these days.',
          options: ['read', 'am reading', 'reads'],
          answer: 'am reading',
          why: 'Around now: am plus -ing.',
        ),
        GrammarQuestion(
          prompt: 'Why ___ you laughing?',
          options: ['do', 'are', 'is'],
          answer: 'are',
          why: 'Questions in this tense start with am, is or are.',
        ),
        GrammarQuestion(
          prompt: 'He ___ working today; he is on holiday.',
          options: ['isn\'t', 'doesn\'t', 'aren\'t'],
          answer: 'isn\'t',
          why: 'The negative uses isn\'t plus -ing.',
        ),
        GrammarQuestion(
          prompt: 'Every day I walk to work, but today I ___ the bus.',
          options: ['take', 'am taking', 'takes'],
          answer: 'am taking',
          why: 'Today is different from the habit, so use -ing.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'past-simple',
      title: 'Past simple',
      level: 1,
      summary: 'Finished actions in the past',
      rules: [
        'Use it for actions that finished at a past time.',
        'Regular verbs add -ed: walk, walked. Many common verbs are irregular: go, went; eat, ate.',
        'For questions and negatives use did plus the base verb: Did you go? I didn\'t see it.'
      ],
      examples: [
        'We visited Ooty last summer.',
        'She bought a new phone yesterday.',
        'I didn\'t sleep well last night.'
      ],
      questions: [
        GrammarQuestion(
          prompt: 'Yesterday I ___ to the market.',
          options: ['go', 'went', 'gone'],
          answer: 'went',
          why: 'Go is irregular: the past is went.',
        ),
        GrammarQuestion(
          prompt: 'They ___ a film last night.',
          options: ['watched', 'watch', 'watching'],
          answer: 'watched',
          why: 'Regular verb: add -ed.',
        ),
        GrammarQuestion(
          prompt: '___ you call your mother?',
          options: ['Do', 'Did', 'Does'],
          answer: 'Did',
          why: 'Past questions use did.',
        ),
        GrammarQuestion(
          prompt: 'She didn\'t ___ the answer.',
          options: ['knew', 'know', 'knows'],
          answer: 'know',
          why: 'After didn\'t, use the base verb.',
        ),
        GrammarQuestion(
          prompt: 'We ___ biryani for lunch on Sunday.',
          options: ['ate', 'eat', 'eaten'],
          answer: 'ate',
          why: 'Eat is irregular: the past is ate.',
        ),
        GrammarQuestion(
          prompt: 'He ___ his keys at the office.',
          options: ['leaved', 'left', 'leaves'],
          answer: 'left',
          why: 'Leave is irregular: the past is left.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'articles',
      title: 'A, an and the',
      level: 1,
      summary: 'Choosing the right article',
      rules: [
        'Use a before a consonant sound: a book, a university.',
        'Use an before a vowel sound: an apple, an hour.',
        'Use the when both people know which one you mean, or there is only one: the sun.'
      ],
      examples: [
        'I saw an elephant at the zoo.',
        'Can you close the door, please?',
        'She is a doctor.'
      ],
      questions: [
        GrammarQuestion(
          prompt: 'I need ___ umbrella.',
          options: ['a', 'an', 'the'],
          answer: 'an',
          why: 'Umbrella starts with a vowel sound.',
        ),
        GrammarQuestion(
          prompt: 'He is ___ honest man.',
          options: ['a', 'an', 'the'],
          answer: 'an',
          why: 'Honest starts with a vowel sound; the h is silent.',
        ),
        GrammarQuestion(
          prompt: '___ moon is very bright tonight.',
          options: ['A', 'An', 'The'],
          answer: 'The',
          why: 'There is only one moon.',
        ),
        GrammarQuestion(
          prompt: 'My sister wants to be ___ engineer.',
          options: ['a', 'an', 'the'],
          answer: 'an',
          why: 'Engineer starts with a vowel sound.',
        ),
        GrammarQuestion(
          prompt: 'She goes to ___ university in Chennai.',
          options: ['a', 'an', 'the'],
          answer: 'a',
          why: 'University starts with a y sound, a consonant sound.',
        ),
        GrammarQuestion(
          prompt: 'Pass me ___ salt, please.',
          options: ['a', 'an', 'the'],
          answer: 'the',
          why: 'We both know which salt: the one on the table.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'prepositions-time',
      title: 'In, on and at for time',
      level: 1,
      summary: 'Talking about when',
      rules: [
        'Use at for clock times and short moments: at 6 o\'clock, at night.',
        'Use on for days and dates: on Monday, on 15 August.',
        'Use in for months, years, seasons and parts of the day: in May, in the morning.'
      ],
      examples: [
        'The class starts at nine.',
        'My birthday is on Friday.',
        'We moved here in 2019.'
      ],
      questions: [
        GrammarQuestion(
          prompt: 'The shop opens ___ 10 a.m.',
          options: ['in', 'on', 'at'],
          answer: 'at',
          why: 'Clock times take at.',
        ),
        GrammarQuestion(
          prompt: 'I was born ___ 1998.',
          options: ['in', 'on', 'at'],
          answer: 'in',
          why: 'Years take in.',
        ),
        GrammarQuestion(
          prompt: 'Let\'s meet ___ Saturday.',
          options: ['in', 'on', 'at'],
          answer: 'on',
          why: 'Days take on.',
        ),
        GrammarQuestion(
          prompt: 'It is cold ___ the winter.',
          options: ['in', 'on', 'at'],
          answer: 'in',
          why: 'Seasons take in.',
        ),
        GrammarQuestion(
          prompt: 'I do my homework ___ the evening.',
          options: ['in', 'on', 'at'],
          answer: 'in',
          why: 'Parts of the day take in.',
        ),
        GrammarQuestion(
          prompt: 'He works late and sleeps ___ midnight.',
          options: ['in', 'on', 'at'],
          answer: 'at',
          why: 'A moment in time takes at.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'questions',
      title: 'Asking questions',
      level: 1,
      summary: 'Who, what, where, when, why and how',
      rules: [
        'Put the question word first, then do, does, did, or a form of be.',
        'Who asks about a person; where about a place; when about a time; why about a reason; how about the way.',
        'Raise your voice at the end of yes or no questions.'
      ],
      examples: [
        'Where do you live?',
        'What time does the train leave?',
        'Why are you late?'
      ],
      questions: [
        GrammarQuestion(
          prompt: '___ is your best friend?',
          options: ['Who', 'Where', 'When'],
          answer: 'Who',
          why: 'Asking about a person.',
        ),
        GrammarQuestion(
          prompt: '___ do you work? In a bank.',
          options: ['When', 'Where', 'Why'],
          answer: 'Where',
          why: 'Asking about a place.',
        ),
        GrammarQuestion(
          prompt: '___ did you come here? By train.',
          options: ['How', 'What', 'Who'],
          answer: 'How',
          why: 'Asking about the way.',
        ),
        GrammarQuestion(
          prompt: '___ is the meeting? At three.',
          options: ['Where', 'When', 'Why'],
          answer: 'When',
          why: 'Asking about a time.',
        ),
        GrammarQuestion(
          prompt: 'Where ___ she live?',
          options: ['do', 'does', 'is'],
          answer: 'does',
          why: 'With she, use does.',
        ),
        GrammarQuestion(
          prompt: '___ are you crying? Because I\'m sad.',
          options: ['Why', 'How', 'What'],
          answer: 'Why',
          why: 'Asking about a reason.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'countable',
      title: 'Much, many and a lot of',
      level: 2,
      summary: 'Countable and uncountable nouns',
      rules: [
        'Countable nouns can be counted: one apple, two apples. Use many with them.',
        'Uncountable nouns cannot be counted: water, money, advice. Use much with them.',
        'A lot of works with both, and sounds natural in everyday speech.'
      ],
      examples: [
        'How many brothers do you have?',
        'I don\'t have much time.',
        'There are a lot of people here.'
      ],
      questions: [
        GrammarQuestion(
          prompt: 'How ___ sugar do you want?',
          options: ['many', 'much', 'a few'],
          answer: 'much',
          why: 'Sugar is uncountable.',
        ),
        GrammarQuestion(
          prompt: 'There aren\'t ___ chairs in the room.',
          options: ['much', 'many', 'a little'],
          answer: 'many',
          why: 'Chairs can be counted.',
        ),
        GrammarQuestion(
          prompt: 'Can you give me some ___?',
          options: ['advices', 'advice', 'an advice'],
          answer: 'advice',
          why: 'Advice is uncountable; it has no plural.',
        ),
        GrammarQuestion(
          prompt: 'We have ___ homework today.',
          options: ['a lot of', 'many', 'a few'],
          answer: 'a lot of',
          why: 'Homework is uncountable; a lot of works.',
        ),
        GrammarQuestion(
          prompt: 'How ___ money did it cost?',
          options: ['many', 'much', 'few'],
          answer: 'much',
          why: 'Money is uncountable.',
        ),
        GrammarQuestion(
          prompt: 'I bought ___ eggs for the cake.',
          options: ['a little', 'a few', 'much'],
          answer: 'a few',
          why: 'Eggs can be counted, so use a few.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'comparatives',
      title: 'Comparing things',
      level: 2,
      summary: 'Bigger, more beautiful, the best',
      rules: [
        'Short adjectives add -er and -est: tall, taller, the tallest.',
        'Longer adjectives use more and the most: more expensive, the most expensive.',
        'Some are irregular: good, better, the best; bad, worse, the worst.'
      ],
      examples: [
        'Delhi is bigger than Madurai.',
        'This is the most interesting book I have read.',
        'My cooking is better than yours!'
      ],
      questions: [
        GrammarQuestion(
          prompt: 'My brother is ___ than me.',
          options: ['tall', 'taller', 'tallest'],
          answer: 'taller',
          why: 'Comparing two people: -er plus than.',
        ),
        GrammarQuestion(
          prompt: 'This is the ___ day of the year.',
          options: ['hotter', 'hottest', 'most hot'],
          answer: 'hottest',
          why: 'The highest of all: the plus -est.',
        ),
        GrammarQuestion(
          prompt: 'Gold is ___ than silver.',
          options: ['expensiver', 'more expensive', 'most expensive'],
          answer: 'more expensive',
          why: 'Long adjective: more plus adjective.',
        ),
        GrammarQuestion(
          prompt: 'Her English is ___ than last year.',
          options: ['gooder', 'better', 'best'],
          answer: 'better',
          why: 'Good is irregular: better.',
        ),
        GrammarQuestion(
          prompt: 'That was the ___ film I have ever seen.',
          options: ['worse', 'worst', 'baddest'],
          answer: 'worst',
          why: 'Bad is irregular: the worst.',
        ),
        GrammarQuestion(
          prompt: 'Trains are ___ than buses here.',
          options: ['more fast', 'faster', 'fastest'],
          answer: 'faster',
          why: 'Short adjective: add -er.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'future',
      title: 'Will and going to',
      level: 2,
      summary: 'Talking about the future',
      rules: [
        'Use going to for plans you have already made: I\'m going to visit my aunt.',
        'Use will for quick decisions and promises: I\'ll help you.',
        'Use will or going to for predictions; use going to when you can see the evidence.'
      ],
      examples: [
        'We are going to buy a car next month.',
        'I\'ll call you tonight, I promise.',
        'Look at the clouds. It\'s going to rain.'
      ],
      questions: [
        GrammarQuestion(
          prompt: 'The phone is ringing. I ___ answer it.',
          options: ['will', 'am going to', 'going to'],
          answer: 'will',
          why: 'A quick decision made now: will.',
        ),
        GrammarQuestion(
          prompt: 'We ___ get married next June; we booked the hall.',
          options: ['will', 'are going to', 'going'],
          answer: 'are going to',
          why: 'A plan already made: going to.',
        ),
        GrammarQuestion(
          prompt: 'Don\'t worry, I ___ tell anyone.',
          options: ['won\'t', 'am not going', 'not'],
          answer: 'won\'t',
          why: 'A promise: will not, or won\'t.',
        ),
        GrammarQuestion(
          prompt: 'Watch out! You ___ fall!',
          options: ['will', 'are going to', 'go to'],
          answer: 'are going to',
          why: 'You can see it about to happen: going to.',
        ),
        GrammarQuestion(
          prompt: 'I think India ___ win the match.',
          options: ['will', 'is going', 'wills'],
          answer: 'will',
          why: 'An opinion about the future: will.',
        ),
        GrammarQuestion(
          prompt: 'She ___ study medicine; she has already applied.',
          options: ['will', 'is going to', 'going to'],
          answer: 'is going to',
          why: 'An existing plan: going to.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'modals',
      title: 'Can, should and must',
      level: 2,
      summary: 'Ability, advice and rules',
      rules: [
        'Use can for ability or permission: I can swim. Can I sit here?',
        'Use should to give advice: You should rest.',
        'Use must for strong rules or needs: You must wear a seat belt. After all three, use the base verb.'
      ],
      examples: [
        'She can speak three languages.',
        'You should drink more water.',
        'Students must not use phones in exams.'
      ],
      questions: [
        GrammarQuestion(
          prompt: 'You look tired. You ___ go to bed early.',
          options: ['should', 'can', 'must to'],
          answer: 'should',
          why: 'Giving advice: should.',
        ),
        GrammarQuestion(
          prompt: '___ you help me with this box?',
          options: ['Should', 'Can', 'Must'],
          answer: 'Can',
          why: 'Asking for help or permission: can.',
        ),
        GrammarQuestion(
          prompt: 'Drivers ___ stop at a red light.',
          options: ['can', 'must', 'should to'],
          answer: 'must',
          why: 'A strong rule: must.',
        ),
        GrammarQuestion(
          prompt: 'My grandmother ___ use a smartphone now.',
          options: ['can', 'must', 'should'],
          answer: 'can',
          why: 'Talking about ability: can.',
        ),
        GrammarQuestion(
          prompt: 'You ___ smoke inside the hospital.',
          options: ['mustn\'t', 'can', 'should'],
          answer: 'mustn\'t',
          why: 'Not allowed: must not.',
        ),
        GrammarQuestion(
          prompt: 'She should ___ the doctor.',
          options: ['to see', 'see', 'seeing'],
          answer: 'see',
          why: 'After should, use the base verb.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'present-perfect',
      title: 'Present perfect',
      level: 3,
      summary: 'Experiences and recent news',
      rules: [
        'Use have or has plus the past participle: I have finished. She has gone.',
        'Use it for experiences without a time: Have you ever been to Goa?',
        'Use it for recent news that matters now. With a finished time like yesterday, use the past simple instead.'
      ],
      examples: [
        'I have never eaten sushi.',
        'She has just finished her exams.',
        'We have lived here for ten years.'
      ],
      questions: [
        GrammarQuestion(
          prompt: 'Have you ever ___ to Mumbai?',
          options: ['go', 'been', 'went'],
          answer: 'been',
          why: 'Experiences: have been.',
        ),
        GrammarQuestion(
          prompt: 'She ___ already left the office.',
          options: ['have', 'has', 'is'],
          answer: 'has',
          why: 'With she, use has.',
        ),
        GrammarQuestion(
          prompt: 'I ___ my keys! I can\'t get in.',
          options: ['lost', 'have lost', 'lose'],
          answer: 'have lost',
          why: 'Recent news that matters now.',
        ),
        GrammarQuestion(
          prompt: 'We ___ the film yesterday.',
          options: ['have seen', 'saw', 'seen'],
          answer: 'saw',
          why: 'Yesterday is a finished time: past simple.',
        ),
        GrammarQuestion(
          prompt: 'They have lived here ___ 2015.',
          options: ['for', 'since', 'from'],
          answer: 'since',
          why: 'Since gives the starting point.',
        ),
        GrammarQuestion(
          prompt: 'He has worked here ___ five years.',
          options: ['since', 'for', 'during'],
          answer: 'for',
          why: 'For gives the length of time.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'first-conditional',
      title: 'If sentences',
      level: 3,
      summary: 'Real possibilities in the future',
      rules: [
        'Use if plus present simple, then will plus the verb: If it rains, I will stay home.',
        'Do not use will in the if part.',
        'You can swap the parts: I will stay home if it rains.'
      ],
      examples: [
        'If you study, you will pass.',
        'If she calls, I\'ll tell her.',
        'We will be late if we don\'t hurry.'
      ],
      questions: [
        GrammarQuestion(
          prompt: 'If it ___ tomorrow, we will cancel the trip.',
          options: ['rains', 'will rain', 'rained'],
          answer: 'rains',
          why: 'The if part uses the present simple.',
        ),
        GrammarQuestion(
          prompt: 'If you heat ice, it ___.',
          options: ['melt', 'melts', 'melting'],
          answer: 'melts',
          why: 'A fact: present simple in both parts.',
        ),
        GrammarQuestion(
          prompt: 'I ___ you if I need help.',
          options: ['call', 'will call', 'called'],
          answer: 'will call',
          why: 'The result part uses will.',
        ),
        GrammarQuestion(
          prompt: 'If he ___ hard, he will get the job.',
          options: ['works', 'will work', 'work'],
          answer: 'works',
          why: 'He plus present simple: works.',
        ),
        GrammarQuestion(
          prompt: 'We will miss the bus if we ___ now.',
          options: ['don\'t leave', 'won\'t leave', 'didn\'t leave'],
          answer: 'don\'t leave',
          why: 'The if part uses the present simple.',
        ),
        GrammarQuestion(
          prompt: 'If you ___ the button, the door opens.',
          options: ['press', 'will press', 'pressed'],
          answer: 'press',
          why: 'A fact: present simple.',
        ),
      ],
    ),
  ];

  static GrammarLesson? byId(String id) {
    for (final l in all) {
      if (l.id == id) return l;
    }
    return null;
  }
}
