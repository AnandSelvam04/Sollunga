// Generated list of connecting-word lessons. Edit with care.
import '../models/grammar_lesson.dart';

/// Lessons on connecting words: how to join ideas with because,
/// although, unless, however and the rest.
class LinkingLessons {
  const LinkingLessons._();

  /// Connecting words, from and and but to although and unless.
  static const List<GrammarLesson> all = [
    GrammarLesson(
      id: "link-and-but-so",
      title: "And, but, so, or",
      level: 1,
      summary: "The four everyday joining words",
      rules: [
        "And adds one more thing: I bought rice and dal.",
        "But shows something different or surprising: The food was good, but expensive.",
        "So shows a result: It was raining, so I took an auto.",
        "Or gives a choice: Tea or coffee? In negatives, use or: I don't eat meat or fish.",
      ],
      examples: [
        "I was tired, so I went to bed early.",
        "He is rich, but he isn't happy.",
        "Do you want to walk or take the bus?",
      ],
      questions: [
        GrammarQuestion(
          prompt: "I was hungry, ___ I made some upma.",
          options: ["but", "so", "or"],
          answer: "so",
          why: "Making food is the result of being hungry, so so.",
        ),
        GrammarQuestion(
          prompt: "She studied hard, ___ she failed the test.",
          options: ["so", "but", "and"],
          answer: "but",
          why: "Failing is surprising after studying hard, so but.",
        ),
        GrammarQuestion(
          prompt: "Would you like tea ___ coffee?",
          options: ["and", "or", "but"],
          answer: "or",
          why: "A choice, so or.",
        ),
        GrammarQuestion(
          prompt: "I don't like tea ___ coffee.",
          options: ["and", "or", "but"],
          answer: "or",
          why: "In a negative sentence, use or.",
        ),
        GrammarQuestion(
          prompt: "He opened the door ___ walked in.",
          options: ["so", "and", "or"],
          answer: "and",
          why: "One more action, so and.",
        ),
        GrammarQuestion(
          prompt: "The phone is old, ___ it works well.",
          options: ["so", "but", "or"],
          answer: "but",
          why: "Working well is surprising for an old phone, so but.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-because-since-as",
      title: "Because, since and as",
      level: 1,
      summary: "Giving a reason",
      rules: [
        "Because gives the reason: I stayed home because I was sick.",
        "Since and as also give a reason, often when the reason is already known. Put them at the start: Since you're here, let's start.",
        "Because of is followed by a noun, not a sentence: because of the rain. Not: because of it was raining.",
        "Don't use because and so together. Say: Because it rained, I stayed home. Or: It rained, so I stayed home.",
      ],
      examples: [
        "I'm late because the bus didn't come.",
        "Since it's Sunday, the bank is closed.",
        "The match was cancelled because of the rain.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "I couldn't sleep ___ the noise.",
          options: ["because", "because of", "so"],
          answer: "because of",
          why: "The noise is a noun, so because of.",
        ),
        GrammarQuestion(
          prompt: "I called him ___ I needed help.",
          options: ["because", "because of", "so"],
          answer: "because",
          why: "A full sentence follows, so because.",
        ),
        GrammarQuestion(
          prompt: "___ you're free, can you help me?",
          options: ["So", "Since", "But"],
          answer: "Since",
          why: "Since gives a known reason at the start.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Because it was late, so I took a taxi.",
            "Because it was late, I took a taxi.",
            "Because of it was late, I took a taxi."
          ],
          answer: "Because it was late, I took a taxi.",
          why: "Don't use because and so together.",
        ),
        GrammarQuestion(
          prompt: "The flight was late ___ bad weather.",
          options: ["because", "since", "because of"],
          answer: "because of",
          why: "Bad weather is a noun, so because of.",
        ),
        GrammarQuestion(
          prompt: "___ I don't have a car, I take the train.",
          options: ["As", "So", "Because of"],
          answer: "As",
          why: "As gives a reason at the start of the sentence.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-although-though",
      title: "Although, though and even though",
      level: 2,
      summary: "Two ideas that don't match",
      rules: [
        "Although, though and even though join two ideas where the second is surprising: Although it was raining, we played.",
        "Though means the same and is common in speaking. You can also put it at the end: The food was cold. It was tasty, though.",
        "Even though is stronger: Even though I was ill, I went to work.",
        "Don't use but with although. Say: Although he is rich, he is not happy. Not: Although he is rich, but he is not happy.",
      ],
      examples: [
        "Although she was tired, she finished the work.",
        "I enjoyed the film, though it was long.",
        "Even though he lives near, he is always late.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "___ it was hot, he wore a jacket.",
          options: ["Because", "Although", "So"],
          answer: "Although",
          why: "Wearing a jacket is surprising when it is hot.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Although I called, but he didn't answer.",
            "Although I called, he didn't answer.",
            "Although I called, so he didn't answer."
          ],
          answer: "Although I called, he didn't answer.",
          why: "Don't use but with although.",
        ),
        GrammarQuestion(
          prompt: "The hotel was nice. It was expensive, ___.",
          options: ["although", "though", "even"],
          answer: "though",
          why: "Though can go at the end of a sentence.",
        ),
        GrammarQuestion(
          prompt: "___ though she knew the answer, she said nothing.",
          options: ["Even", "Although", "Since"],
          answer: "Even",
          why: "The phrase is even though.",
        ),
        GrammarQuestion(
          prompt: "I like him, ___ he talks too much.",
          options: ["so", "because", "although"],
          answer: "although",
          why: "Talking too much doesn't match liking him.",
        ),
        GrammarQuestion(
          prompt: "We went out ___ it was raining.",
          options: ["because", "although", "so"],
          answer: "although",
          why: "Going out in the rain is surprising.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-despite-however",
      title: "Despite, in spite of and however",
      level: 3,
      summary: "More ways to show contrast",
      rules: [
        "Despite and in spite of are followed by a noun or verb-ing, not a full sentence: despite the rain, in spite of being tired.",
        "However starts a new sentence and shows contrast with the last one. Put a comma after it: The plan is good. However, it's expensive.",
        "But joins two parts inside one sentence. However links two sentences.",
      ],
      examples: [
        "Despite the traffic, we arrived on time.",
        "In spite of feeling sick, she came to work.",
        "I wanted to go. However, I had no time.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "___ the rain, the match continued.",
          options: ["Although", "Despite", "However"],
          answer: "Despite",
          why: "The rain is a noun, so despite.",
        ),
        GrammarQuestion(
          prompt: "In spite of ___ tired, he kept working.",
          options: ["be", "being", "was"],
          answer: "being",
          why: "After in spite of, use verb-ing.",
        ),
        GrammarQuestion(
          prompt: "The car is nice. ___, it uses a lot of petrol.",
          options: ["But", "However", "Despite"],
          answer: "However",
          why: "However starts a new sentence with a comma.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Despite it was cold, we swam.",
            "Despite the cold, we swam.",
            "Despite of the cold, we swam."
          ],
          answer: "Despite the cold, we swam.",
          why: "Despite is followed by a noun, with no of.",
        ),
        GrammarQuestion(
          prompt: "She failed, ___ she didn't give up.",
          options: ["however", "but", "despite"],
          answer: "but",
          why: "Inside one sentence, use but.",
        ),
        GrammarQuestion(
          prompt: "___ having a fever, he went to school.",
          options: ["Although", "Despite", "However"],
          answer: "Despite",
          why: "Having is verb-ing, so despite.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-time-linkers",
      title: "When, while, before, after, until",
      level: 1,
      summary: "Joining actions in time",
      rules: [
        "When joins two actions at the same time or one right after the other: When I reached, he left.",
        "While is for something going on for a time: I listened to music while I cooked.",
        "Before and after show order: Wash your hands before you eat.",
        "Until means up to that time: Wait here until I come. After when, before, after and until, use the present for the future: I'll call you when I reach. Not: when I will reach.",
      ],
      examples: [
        "Call me when you get home.",
        "She fell asleep while she was reading.",
        "I'll wait until you finish.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "I'll call you when I ___ home.",
          options: ["will reach", "reach", "reached"],
          answer: "reach",
          why: "After when, use the present for the future.",
        ),
        GrammarQuestion(
          prompt: "He broke his leg ___ he was playing football.",
          options: ["until", "while", "before"],
          answer: "while",
          why: "Something going on for a time, so while.",
        ),
        GrammarQuestion(
          prompt: "Brush your teeth ___ you go to bed.",
          options: ["after", "before", "while"],
          answer: "before",
          why: "Brushing comes first, so before.",
        ),
        GrammarQuestion(
          prompt: "Please wait here ___ I come back.",
          options: ["while", "until", "when"],
          answer: "until",
          why: "Up to that time, so until.",
        ),
        GrammarQuestion(
          prompt: "___ dinner, we went for a walk.",
          options: ["After", "While", "Until"],
          answer: "After",
          why: "Dinner came first, so after.",
        ),
        GrammarQuestion(
          prompt: "I will tell him ___ I see him.",
          options: ["until", "when", "while"],
          answer: "when",
          why: "At the time I see him, so when.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-purpose",
      title: "To, so that and in order to",
      level: 2,
      summary: "Saying why you do something",
      rules: [
        "To + verb is the most common way to show purpose: I went to the shop to buy milk. Not: for buying milk.",
        "In order to means the same and is more formal: She left early in order to catch the train.",
        "So that is followed by a full sentence, often with can, could or will: I'm saving money so that I can buy a bike.",
        "For is followed by a noun: I went to the shop for milk.",
      ],
      examples: [
        "I came here to meet you.",
        "Speak slowly so that everyone can understand.",
        "We left early in order to avoid traffic.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "I went to the bank ___ get some money.",
          options: ["for", "to", "so that"],
          answer: "to",
          why: "To + verb shows purpose.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I came here for meeting you.",
            "I came here to meet you.",
            "I came here for to meet you."
          ],
          answer: "I came here to meet you.",
          why: "Use to + verb, not for + -ing.",
        ),
        GrammarQuestion(
          prompt: "Turn on the light ___ we can see.",
          options: ["to", "so that", "for"],
          answer: "so that",
          why: "A full sentence follows, so so that.",
        ),
        GrammarQuestion(
          prompt: "She went out ___ some bread.",
          options: ["to", "for", "so that"],
          answer: "for",
          why: "Bread is a noun, so for.",
        ),
        GrammarQuestion(
          prompt: "He works hard ___ order to support his family.",
          options: ["for", "in", "so"],
          answer: "in",
          why: "The phrase is in order to.",
        ),
        GrammarQuestion(
          prompt: "I'm learning English ___ get a better job.",
          options: ["for", "to", "so"],
          answer: "to",
          why: "To + verb shows purpose.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-if-unless",
      title: "If, unless, in case and otherwise",
      level: 2,
      summary: "Conditions",
      rules: [
        "If shows a condition: If it rains, we'll stay home.",
        "Unless means if not: Unless you hurry, you'll miss the bus. That means if you don't hurry.",
        "In case means to be ready if something happens: Take an umbrella in case it rains.",
        "Otherwise means if not, at the start of the next part: Hurry, otherwise you'll be late.",
      ],
      examples: [
        "If you need help, call me.",
        "I won't go unless you come with me.",
        "Keep some cash in case the shop doesn't take cards.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "___ you study, you won't pass.",
          options: ["If", "Unless", "In case"],
          answer: "Unless",
          why: "Unless means if not.",
        ),
        GrammarQuestion(
          prompt: "Take a sweater ___ it gets cold.",
          options: ["unless", "in case", "otherwise"],
          answer: "in case",
          why: "To be ready if it gets cold, so in case.",
        ),
        GrammarQuestion(
          prompt: "Leave now, ___ you'll miss the train.",
          options: ["unless", "otherwise", "if"],
          answer: "otherwise",
          why: "Otherwise means if you don't.",
        ),
        GrammarQuestion(
          prompt: "___ you see Ravi, say hello from me.",
          options: ["Unless", "If", "Otherwise"],
          answer: "If",
          why: "A simple condition, so if.",
        ),
        GrammarQuestion(
          prompt: "Which means the same as If you don't call me, I'll worry?",
          options: [
            "Unless you call me, I'll worry.",
            "In case you call me, I'll worry.",
            "Otherwise you call me, I'll worry."
          ],
          answer: "Unless you call me, I'll worry.",
          why: "Unless means if not.",
        ),
        GrammarQuestion(
          prompt: "I'll come to the party ___ I'm too tired.",
          options: ["if", "unless", "in case"],
          answer: "unless",
          why: "I'll come if I'm not too tired.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-adding-ideas",
      title: "Also, too, as well, besides, moreover",
      level: 2,
      summary: "Adding one more idea",
      rules: [
        "Also goes before the main verb and after be: I also like music. She is also a teacher.",
        "Too and as well go at the end: I like music too. I like music as well.",
        "In negatives use either, not too: I don't like it either.",
        "Besides, moreover and in addition start a sentence and add a stronger point. Moreover is formal.",
      ],
      examples: [
        "She sings and she also dances.",
        "I'm hungry too.",
        "The flat is cheap. Besides, it's close to my office.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "I ___ want to come.",
          options: ["too", "also", "as well"],
          answer: "also",
          why: "Also goes before the main verb.",
        ),
        GrammarQuestion(
          prompt: "My brother likes cricket ___.",
          options: ["also", "too", "either"],
          answer: "too",
          why: "Too goes at the end.",
        ),
        GrammarQuestion(
          prompt: "I don't eat meat, and my wife doesn't ___.",
          options: ["too", "also", "either"],
          answer: "either",
          why: "In negatives, use either.",
        ),
        GrammarQuestion(
          prompt: "The room is small. ___, it's very noisy.",
          options: ["Too", "Besides", "Either"],
          answer: "Besides",
          why: "Besides starts a sentence and adds a point.",
        ),
        GrammarQuestion(
          prompt: "She is ___ a good cook.",
          options: ["too", "also", "either"],
          answer: "also",
          why: "Also goes after is.",
        ),
        GrammarQuestion(
          prompt: "Can I come ___?",
          options: ["also", "too", "either"],
          answer: "too",
          why: "Too goes at the end.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-pairs-of-linkers",
      title: "Both and, either or, neither nor, not only but also",
      level: 3,
      summary: "Linkers that come in pairs",
      rules: [
        "Both A and B means the two of them: Both my parents work.",
        "Either A or B means one of the two: You can pay either by card or in cash.",
        "Neither A nor B means not this and not that: Neither Ravi nor Priya came.",
        "Not only A but also B adds a surprising second point: She is not only smart but also kind.",
      ],
      examples: [
        "Both the food and the service were great.",
        "We can go either today or tomorrow.",
        "He neither smokes nor drinks.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "___ my brother and my sister live in Chennai.",
          options: ["Either", "Both", "Neither"],
          answer: "Both",
          why: "The two of them, so both.",
        ),
        GrammarQuestion(
          prompt: "You can have either tea ___ coffee.",
          options: ["and", "or", "nor"],
          answer: "or",
          why: "Either goes with or.",
        ),
        GrammarQuestion(
          prompt: "Neither the bus ___ the train was on time.",
          options: ["or", "nor", "and"],
          answer: "nor",
          why: "Neither goes with nor.",
        ),
        GrammarQuestion(
          prompt: "She speaks not only Tamil ___ also Hindi.",
          options: ["and", "but", "or"],
          answer: "but",
          why: "Not only goes with but also.",
        ),
        GrammarQuestion(
          prompt: "___ of them came, so I ate alone.",
          options: ["Both", "Neither", "Either"],
          answer: "Neither",
          why: "Nobody came, so neither.",
        ),
        GrammarQuestion(
          prompt: "We can meet ___ on Friday or on Saturday.",
          options: ["both", "either", "neither"],
          answer: "either",
          why: "One of the two, so either.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-relative-words",
      title: "Who, which, that, where, whose",
      level: 2,
      summary: "Joining extra information about a noun",
      rules: [
        "Who is for people: The man who called is my uncle.",
        "Which is for things and animals: The phone which I bought is very fast. That can be used for both people and things.",
        "Where is for places: This is the shop where I buy fruit.",
        "Whose shows that something belongs to someone: That's the girl whose father is a doctor.",
      ],
      examples: [
        "I have a friend who lives in London.",
        "This is the book that I told you about.",
        "The town where I grew up is very small.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "The woman ___ lives next door is a nurse.",
          options: ["which", "who", "where"],
          answer: "who",
          why: "A person, so who.",
        ),
        GrammarQuestion(
          prompt: "I lost the watch ___ my father gave me.",
          options: ["who", "which", "where"],
          answer: "which",
          why: "A thing, so which.",
        ),
        GrammarQuestion(
          prompt: "This is the hospital ___ I was born.",
          options: ["which", "where", "who"],
          answer: "where",
          why: "A place, so where.",
        ),
        GrammarQuestion(
          prompt: "He's the man ___ car was stolen.",
          options: ["who", "whose", "which"],
          answer: "whose",
          why: "The car belongs to him, so whose.",
        ),
        GrammarQuestion(
          prompt: "Do you know anyone ___ can fix a fridge?",
          options: ["which", "who", "where"],
          answer: "who",
          why: "A person, so who.",
        ),
        GrammarQuestion(
          prompt: "The film ___ we watched was boring.",
          options: ["who", "that", "where"],
          answer: "that",
          why: "That works for things.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-like-as-such-as",
      title: "Like, as, such as, for example",
      level: 2,
      summary: "Comparing and giving examples",
      rules: [
        "Like is followed by a noun and means similar to: She sings like a professional.",
        "As is followed by a sentence, or means in the role of: Do as I say. He works as a driver.",
        "Such as and like give examples in a list: I love fruits such as mango and guava.",
        "For example starts a new idea with an example, and usually has a comma: Some foods are healthy. For example, dal and spinach.",
      ],
      examples: [
        "He works as a teacher.",
        "It looks like rain.",
        "I play sports such as cricket and football.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "She works ___ a nurse in a big hospital.",
          options: ["like", "as", "such as"],
          answer: "as",
          why: "Her job or role, so as.",
        ),
        GrammarQuestion(
          prompt: "He runs ___ the wind.",
          options: ["as", "like", "such as"],
          answer: "like",
          why: "Similar to, followed by a noun, so like.",
        ),
        GrammarQuestion(
          prompt: "I enjoy sweets ___ jalebi and laddu.",
          options: ["as", "such as", "for example"],
          answer: "such as",
          why: "Examples in a list, so such as.",
        ),
        GrammarQuestion(
          prompt: "Some cities are very hot. ___, Chennai in May.",
          options: ["Such as", "For example", "Like"],
          answer: "For example",
          why: "A new sentence with an example.",
        ),
        GrammarQuestion(
          prompt: "Do ___ the doctor tells you.",
          options: ["like", "as", "such as"],
          answer: "as",
          why: "A sentence follows, so as.",
        ),
        GrammarQuestion(
          prompt: "My son looks ___ his grandfather.",
          options: ["as", "like", "such"],
          answer: "like",
          why: "Similar to someone, so like.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-telling-a-story",
      title: "First, then, after that, finally",
      level: 1,
      summary: "Telling what happened in order",
      rules: [
        "To tell events in order, use first, then, next, after that and finally.",
        "Suddenly and all of a sudden show something unexpected: Suddenly, the lights went off.",
        "In the end means after a long time or many problems: In the end, we found the house.",
        "Meanwhile means at the same time: I cooked. Meanwhile, my wife cleaned the house.",
      ],
      examples: [
        "First, I had a bath. Then I had breakfast.",
        "After that, I took the bus to work.",
        "Finally, I reached the office at ten.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "___, wash the rice. Then put it in the cooker.",
          options: ["Finally", "First", "Meanwhile"],
          answer: "First",
          why: "The first step, so first.",
        ),
        GrammarQuestion(
          prompt: "We were watching TV. ___, the power went off.",
          options: ["Finally", "Suddenly", "First"],
          answer: "Suddenly",
          why: "Something unexpected, so suddenly.",
        ),
        GrammarQuestion(
          prompt: "We searched for an hour. ___, we found the keys.",
          options: ["In the end", "First", "Meanwhile"],
          answer: "In the end",
          why: "After a long time, so in the end.",
        ),
        GrammarQuestion(
          prompt: "I bought the vegetables. ___ I went home.",
          options: ["First", "Then", "Meanwhile"],
          answer: "Then",
          why: "The next step, so then.",
        ),
        GrammarQuestion(
          prompt: "I cooked dinner. ___, the kids did their homework.",
          options: ["Finally", "Meanwhile", "First"],
          answer: "Meanwhile",
          why: "At the same time, so meanwhile.",
        ),
        GrammarQuestion(
          prompt: "___, add salt and serve hot.",
          options: ["First", "Finally", "Suddenly"],
          answer: "Finally",
          why: "The last step, so finally.",
        ),
      ],
    ),
    GrammarLesson(
      id: "link-speaking-linkers",
      title: "Actually, by the way, anyway, I mean",
      level: 2,
      summary: "Words that make speaking sound natural",
      rules: [
        "Actually is for correcting or adding a surprising fact: Actually, I'm from Salem, not Chennai.",
        "By the way brings in a new topic: By the way, did you pay the bill?",
        "Anyway goes back to the main topic or ends a chat: Anyway, I should go now.",
        "I mean explains what you just said: He's not lazy. I mean, he's just tired.",
      ],
      examples: [
        "Actually, I've already eaten.",
        "By the way, happy birthday!",
        "Anyway, let's talk tomorrow.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "You think I'm from Chennai? ___, I'm from Trichy.",
          options: ["By the way", "Actually", "Anyway"],
          answer: "Actually",
          why: "Correcting what someone thinks, so actually.",
        ),
        GrammarQuestion(
          prompt: "Nice to see you. ___, how is your mother?",
          options: ["Anyway", "By the way", "Actually"],
          answer: "By the way",
          why: "Bringing in a new topic, so by the way.",
        ),
        GrammarQuestion(
          prompt: "That's enough about work. ___, how was your trip?",
          options: ["Actually", "Anyway", "I mean"],
          answer: "Anyway",
          why: "Going back to another topic, so anyway.",
        ),
        GrammarQuestion(
          prompt: "It was a bad day. ___, not terrible, just long.",
          options: ["By the way", "I mean", "Anyway"],
          answer: "I mean",
          why: "Explaining what you said, so I mean.",
        ),
        GrammarQuestion(
          prompt: "___, I need to go now. Bye!",
          options: ["Actually", "Anyway", "By the way"],
          answer: "Anyway",
          why: "Ending a chat, so anyway.",
        ),
        GrammarQuestion(
          prompt: "I thought the shop was open. ___, it closed last year.",
          options: ["Anyway", "Actually", "By the way"],
          answer: "Actually",
          why: "A surprising fact, so actually.",
        ),
      ],
    ),
  ];
}
