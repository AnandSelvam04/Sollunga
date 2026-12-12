// Generated list of common-mistake lessons. Edit with care.
import '../models/grammar_lesson.dart';

/// Lessons on the small mistakes learners make most, with what to say
/// instead.
class MistakeLessons {
  const MistakeLessons._();

  /// Common mistakes, each with what to say instead.
  static const List<GrammarLesson> all = [
    GrammarLesson(
      id: "mistake-articles",
      title: "A, an and the mistakes",
      level: 1,
      summary: "I am an engineer, not I am engineer",
      rules: [
        "Say: I am an engineer. Not: I am engineer. Jobs need a or an.",
        "Use an before a vowel sound: an apple, an hour, an MBA. Use a before a consonant sound: a university, a one-day trip.",
        "Use the when both people know which one: Close the door. Use the with one of a kind: the sun, the moon.",
        "Don't use the for things in general: I like dogs. Not: I like the dogs. Life is short.",
      ],
      examples: [
        "My father is a doctor.",
        "She waited for an hour.",
        "Can you switch off the fan?",
      ],
      questions: [
        GrammarQuestion(
          prompt: "My sister is ___ teacher.",
          options: ["the", "a", "an"],
          answer: "a",
          why: "Jobs need a or an, and teacher starts with a consonant sound.",
        ),
        GrammarQuestion(
          prompt: "I'll be there in ___ hour.",
          options: ["a", "an", "the"],
          answer: "an",
          why: "Hour starts with a vowel sound, so an.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I am software engineer.",
            "I am a software engineer.",
            "I am the software engineer."
          ],
          answer: "I am a software engineer.",
          why: "A job needs a or an.",
        ),
        GrammarQuestion(
          prompt: "___ moon is very bright tonight.",
          options: ["A", "The", "An"],
          answer: "The",
          why: "There is only one moon, so the.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: ["I love the music.", "I love music.", "I love a music."],
          answer: "I love music.",
          why: "Music in general takes no article.",
        ),
        GrammarQuestion(
          prompt: "He studies at ___ university in Chennai.",
          options: ["an", "a", "the one"],
          answer: "a",
          why: "University starts with a you sound, so a.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-extra-words",
      title: "Discuss about and return back",
      level: 1,
      summary: "Words you don't need",
      rules: [
        "Say: discuss the plan. Not: discuss about the plan. Discuss already means talk about.",
        "Say: return or come back. Not: return back. Return already means come back.",
        "Say: repeat. Not: repeat again. Say: reply or get back to you. Not: revert back.",
        "Say: cope with. Not: cope up with. Say: explain the problem. Not: explain about the problem.",
      ],
      examples: [
        "Let's discuss the budget tomorrow.",
        "I will return on Monday.",
        "Could you repeat that, please?",
      ],
      questions: [
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "We discussed about the trip.",
            "We discussed the trip.",
            "We discussed on the trip."
          ],
          answer: "We discussed the trip.",
          why: "Discuss needs no about.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I'll return back tomorrow.",
            "I'll return tomorrow.",
            "I'll return again back tomorrow."
          ],
          answer: "I'll return tomorrow.",
          why: "Return already means come back.",
        ),
        GrammarQuestion(
          prompt: "Sorry, can you ___ that?",
          options: ["repeat again", "repeat", "again repeat"],
          answer: "repeat",
          why: "Repeat already means say again.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I'll revert back to you soon.",
            "I'll get back to you soon.",
            "I'll back revert soon."
          ],
          answer: "I'll get back to you soon.",
          why: "Revert back is not natural. Get back to you is.",
        ),
        GrammarQuestion(
          prompt: "She is finding it hard to ___ the new job.",
          options: ["cope up with", "cope with", "cope up"],
          answer: "cope with",
          why: "The phrase is cope with.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Let me explain you the plan.",
            "Let me explain the plan to you.",
            "Let me explain about you the plan."
          ],
          answer: "Let me explain the plan to you.",
          why: "Explain something to someone.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-indian-phrases",
      title: "Today morning and cousin brother",
      level: 1,
      summary: "Say it the way the world does",
      rules: [
        "Say: this morning, this evening. Not: today morning. Say: last night. Not: yesterday night.",
        "Say: my cousin. Not: my cousin brother or cousin sister. Add he or she if you need to.",
        "Say: I have a car. Not: I am having a car. Have for owning is not used with -ing.",
        "Say: I'm out of town. Not: I'm out of station. Say: I graduated in 2015. Not: I passed out in 2015.",
      ],
      examples: [
        "I met him this morning.",
        "My cousin lives in Dubai.",
        "We have two cars.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "I spoke to him ___.",
          options: ["today morning", "this morning", "morning today"],
          answer: "this morning",
          why: "We say this morning.",
        ),
        GrammarQuestion(
          prompt: "I couldn't sleep ___.",
          options: ["yesterday night", "last night", "night yesterday"],
          answer: "last night",
          why: "We say last night.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "My cousin brother is getting married.",
            "My cousin is getting married.",
            "My brother cousin is getting married."
          ],
          answer: "My cousin is getting married.",
          why: "Cousin alone is enough.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I am having two sisters.",
            "I have two sisters.",
            "I having two sisters."
          ],
          answer: "I have two sisters.",
          why: "Have for family and owning is not used with -ing.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I passed out of college in 2018.",
            "I graduated from college in 2018.",
            "I passed from out college in 2018."
          ],
          answer: "I graduated from college in 2018.",
          why: "Pass out means to faint, so say graduate.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I am out of station this week.",
            "I am out of town this week.",
            "I am outside station this week."
          ],
          answer: "I am out of town this week.",
          why: "We say out of town.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-plurals",
      title: "Informations, advices, furnitures",
      level: 1,
      summary: "Words that have no plural",
      rules: [
        "Some words are never plural: information, advice, furniture, luggage, baggage, equipment, news, homework, work.",
        "To count them, use a piece of: a piece of advice, two pieces of luggage.",
        "After one of, use a plural noun: one of my friends. Not: one of my friend.",
        "People is plural: People are kind. Not: People is kind.",
      ],
      examples: [
        "Thanks for the information.",
        "She gave me some good advice.",
        "One of my friends lives in Pune.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "Can you give me some ___?",
          options: ["informations", "information", "an information"],
          answer: "information",
          why: "Information has no plural.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "He gave me many advices.",
            "He gave me a lot of advice.",
            "He gave me an advices."
          ],
          answer: "He gave me a lot of advice.",
          why: "Advice has no plural.",
        ),
        GrammarQuestion(
          prompt: "How much ___ do you have?",
          options: ["luggages", "luggage", "a luggage"],
          answer: "luggage",
          why: "Luggage has no plural.",
        ),
        GrammarQuestion(
          prompt: "One of my ___ is a pilot.",
          options: ["friend", "friends", "friend's"],
          answer: "friends",
          why: "After one of, use a plural.",
        ),
        GrammarQuestion(
          prompt: "People ___ very friendly here.",
          options: ["is", "are", "was"],
          answer: "are",
          why: "People is plural.",
        ),
        GrammarQuestion(
          prompt: "The news ___ good today.",
          options: ["are", "is", "were"],
          answer: "is",
          why: "News is not plural, even with an s.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-question-order",
      title: "Where are you going? not Where you are going?",
      level: 1,
      summary: "Word order in questions",
      rules: [
        "In a question, put the helping verb before the person: Where are you going? Not: Where you are going?",
        "With simple tenses, use do, does or did: Why did you leave? Not: Why you left?",
        "Inside another sentence, use normal order: Can you tell me where the station is? Not: where is the station.",
        "Question tags match the sentence: You are coming, aren't you? She likes tea, doesn't she? Don't use isn't it for everything.",
      ],
      examples: [
        "What are you doing?",
        "Why didn't you call me?",
        "Do you know what time it is?",
      ],
      questions: [
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Where you are going?",
            "Where are you going?",
            "Where going you are?"
          ],
          answer: "Where are you going?",
          why: "The helping verb comes before you.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Why you didn't come?",
            "Why didn't you come?",
            "Why didn't come you?"
          ],
          answer: "Why didn't you come?",
          why: "Did comes before you.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Can you tell me where is the bank?",
            "Can you tell me where the bank is?",
            "Can you tell me where bank is it?"
          ],
          answer: "Can you tell me where the bank is?",
          why: "Inside another question, use normal order.",
        ),
        GrammarQuestion(
          prompt: "You are coming tomorrow, ___?",
          options: ["isn't it", "aren't you", "don't you"],
          answer: "aren't you",
          why: "The tag matches you are.",
        ),
        GrammarQuestion(
          prompt: "___ she work on Saturdays?",
          options: ["Is", "Does", "Do"],
          answer: "Does",
          why: "Present simple question with she takes does.",
        ),
        GrammarQuestion(
          prompt: "He likes cricket, ___?",
          options: ["isn't it", "doesn't he", "isn't he"],
          answer: "doesn't he",
          why: "Likes is present simple, so the tag is doesn't he.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-me-and-i",
      title: "My friend and I, not me and my friend",
      level: 1,
      summary: "Talking about yourself and others",
      rules: [
        "When you are part of the subject, put yourself last and use I: My friend and I went to Ooty.",
        "After a verb or preposition, use me: He called my friend and me.",
        "To introduce yourself, say: I'm Arun, or My name is Arun. Not: Myself Arun.",
        "Use myself only when you do something to yourself: I hurt myself. I made it myself.",
      ],
      examples: [
        "My wife and I love travelling.",
        "This is a photo of my brother and me.",
        "Hi, I'm Priya. I work in sales.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Me and my brother live in Chennai.",
            "My brother and I live in Chennai.",
            "I and my brother live in Chennai."
          ],
          answer: "My brother and I live in Chennai.",
          why: "Put yourself last and use I.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Myself Arun, from Madurai.",
            "I'm Arun, from Madurai.",
            "Me Arun, from Madurai."
          ],
          answer: "I'm Arun, from Madurai.",
          why: "Introduce yourself with I'm or My name is.",
        ),
        GrammarQuestion(
          prompt: "She invited my husband and ___.",
          options: ["I", "me", "myself"],
          answer: "me",
          why: "After a verb, use me.",
        ),
        GrammarQuestion(
          prompt: "I cut ___ while cooking.",
          options: ["me", "myself", "mine"],
          answer: "myself",
          why: "You did it to yourself, so myself.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Please call to me.",
            "Please call me.",
            "Please call myself."
          ],
          answer: "Please call me.",
          why: "Call someone, with no to.",
        ),
        GrammarQuestion(
          prompt: "This gift is from my sister and ___.",
          options: ["I", "me", "myself"],
          answer: "me",
          why: "After from, use me.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-since-for-ago",
      title: "Since, for, ago and before",
      level: 2,
      summary: "Talking about time correctly",
      rules: [
        "Since is for a starting point: since Monday, since 2019. For is for a length of time: for two days.",
        "With since and for, use the present perfect: I have lived here since 2019. Not: I am living here since 2019.",
        "Ago is counted back from now, with the past simple: I met him two years ago. Not: two years before.",
        "In two days means two days from now. Say: I'll call you in an hour. Not: after an hour.",
      ],
      examples: [
        "I have known her for ten years.",
        "He left five minutes ago.",
        "The shop opens in ten minutes.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "I have worked here ___ 2020.",
          options: ["for", "since", "from"],
          answer: "since",
          why: "2020 is a starting point, so since.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I am waiting here since one hour.",
            "I have been waiting here for an hour.",
            "I am waiting here from one hour."
          ],
          answer: "I have been waiting here for an hour.",
          why: "For a length of time, with the present perfect.",
        ),
        GrammarQuestion(
          prompt: "She moved to Bangalore three years ___.",
          options: ["before", "ago", "since"],
          answer: "ago",
          why: "Counting back from now, so ago.",
        ),
        GrammarQuestion(
          prompt: "I'll be ready ___ five minutes.",
          options: ["after", "in", "since"],
          answer: "in",
          why: "Five minutes from now, so in.",
        ),
        GrammarQuestion(
          prompt: "We have been married ___ twelve years.",
          options: ["since", "for", "ago"],
          answer: "for",
          why: "A length of time, so for.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I know him since childhood.",
            "I have known him since childhood.",
            "I am knowing him since childhood."
          ],
          answer: "I have known him since childhood.",
          why: "Since needs the present perfect.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-comparing-mistakes",
      title: "More better and elder than",
      level: 2,
      summary: "Comparing without doubling",
      rules: [
        "Don't use more with -er words: better, not more better. Bigger, not more bigger.",
        "Don't use most with -est words: the best, not the most best.",
        "Say older than. Use elder only before a noun for family: my elder brother. Not: he is elder than me.",
        "Say very happy or much happier. Not: very much happy.",
      ],
      examples: [
        "This phone is better than my old one.",
        "My elder sister is a nurse.",
        "He is two years older than me.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "This road is more better.",
            "This road is better.",
            "This road is more good."
          ],
          answer: "This road is better.",
          why: "Better already means more good.",
        ),
        GrammarQuestion(
          prompt: "He is three years ___ me.",
          options: ["elder than", "older than", "more old than"],
          answer: "older than",
          why: "Use older than for comparing ages.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "It's the most best film this year.",
            "It's the best film this year.",
            "It's the most good film this year."
          ],
          answer: "It's the best film this year.",
          why: "Best already means most good.",
        ),
        GrammarQuestion(
          prompt: "My ___ brother lives in Canada.",
          options: ["older than", "elder", "more elder"],
          answer: "elder",
          why: "Elder before a family noun.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I am very much happy.",
            "I am very happy.",
            "I am very much happiest."
          ],
          answer: "I am very happy.",
          why: "Say very happy.",
        ),
        GrammarQuestion(
          prompt: "Chennai is ___ than Ooty in summer.",
          options: ["more hotter", "hotter", "most hot"],
          answer: "hotter",
          why: "Use hotter, without more.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-agreement",
      title: "He doesn't, not he don't",
      level: 1,
      summary: "Making the verb match the person",
      rules: [
        "With he, she and it, use does, doesn't, has and is: He doesn't eat meat. Not: He don't.",
        "Everyone, everybody, someone and nobody take a singular verb: Everyone is here.",
        "One of the boys is late. The verb matches one, not boys.",
        "Each and every take a singular verb: Each student has a book.",
      ],
      examples: [
        "She doesn't like coffee.",
        "Everybody knows him.",
        "One of my friends is a singer.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "He ___ know the answer.",
          options: ["don't", "doesn't", "not"],
          answer: "doesn't",
          why: "With he, use doesn't.",
        ),
        GrammarQuestion(
          prompt: "Everyone ___ ready.",
          options: ["are", "is", "were"],
          answer: "is",
          why: "Everyone takes a singular verb.",
        ),
        GrammarQuestion(
          prompt: "One of the students ___ absent today.",
          options: ["are", "is", "were"],
          answer: "is",
          why: "The verb matches one.",
        ),
        GrammarQuestion(
          prompt: "Each child ___ a gift.",
          options: ["get", "gets", "getting"],
          answer: "gets",
          why: "Each takes a singular verb.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "My father have a shop.",
            "My father has a shop.",
            "My father having a shop."
          ],
          answer: "My father has a shop.",
          why: "With he (my father), use has.",
        ),
        GrammarQuestion(
          prompt: "Nobody ___ the truth.",
          options: ["know", "knows", "knowing"],
          answer: "knows",
          why: "Nobody takes a singular verb.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-ed-ing",
      title: "Bored or boring? Interested or interesting?",
      level: 2,
      summary: "How you feel versus what something is like",
      rules: [
        "The -ed word is how a person feels: I am bored. I am interested in music.",
        "The -ing word describes the thing that causes the feeling: The film was boring. Music is interesting.",
        "Don't say I am boring if you mean you feel bored, it means you make other people bored.",
        "The same goes for tired and tiring, excited and exciting, confused and confusing, surprised and surprising.",
      ],
      examples: [
        "I'm so tired after work.",
        "The journey was very tiring.",
        "She is excited about the trip.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "The class was so ___ that I fell asleep.",
          options: ["bored", "boring", "bore"],
          answer: "boring",
          why: "Describes the class, so boring.",
        ),
        GrammarQuestion(
          prompt: "I'm very ___ in history.",
          options: ["interesting", "interested", "interest"],
          answer: "interested",
          why: "How you feel, so interested.",
        ),
        GrammarQuestion(
          prompt: "The children are ___ about the holidays.",
          options: ["exciting", "excited", "excite"],
          answer: "excited",
          why: "How they feel, so excited.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I am boring at home.",
            "I am bored at home.",
            "I am bore at home."
          ],
          answer: "I am bored at home.",
          why: "How you feel, so bored.",
        ),
        GrammarQuestion(
          prompt: "This map is very ___. I can't find the road.",
          options: ["confused", "confusing", "confuse"],
          answer: "confusing",
          why: "Describes the map, so confusing.",
        ),
        GrammarQuestion(
          prompt: "We were ___ to see him there.",
          options: ["surprising", "surprised", "surprise"],
          answer: "surprised",
          why: "How you felt, so surprised.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-negatives",
      title: "I don't know anything, not nothing",
      level: 2,
      summary: "Saying no correctly",
      rules: [
        "Use only one negative word in a sentence: I don't know anything. Not: I don't know nothing.",
        "After not, use any: I don't have any money. Or use no: I have no money.",
        "I don't think he will come sounds more natural than I think he won't come.",
        "Say I didn't go. Not: I didn't went. Not: I not went.",
      ],
      examples: [
        "I didn't see anyone.",
        "There is nothing in the fridge.",
        "I don't think it will rain.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "I don't have ___ time today.",
          options: ["no", "any", "none"],
          answer: "any",
          why: "After don't, use any.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I didn't say nothing.",
            "I didn't say anything.",
            "I not said anything."
          ],
          answer: "I didn't say anything.",
          why: "Only one negative word.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I not went to work yesterday.",
            "I didn't go to work yesterday.",
            "I didn't went to work yesterday."
          ],
          answer: "I didn't go to work yesterday.",
          why: "Use didn't + base verb.",
        ),
        GrammarQuestion(
          prompt: "There is ___ milk left.",
          options: ["no", "not", "any"],
          answer: "no",
          why: "There is no means none at all.",
        ),
        GrammarQuestion(
          prompt: "She didn't meet ___ at the party.",
          options: ["nobody", "anybody", "no one"],
          answer: "anybody",
          why: "After didn't, use anybody.",
        ),
        GrammarQuestion(
          prompt: "Which sounds most natural?",
          options: [
            "I think it won't rain.",
            "I don't think it will rain.",
            "I am not thinking it will rain."
          ],
          answer: "I don't think it will rain.",
          why: "English usually puts not on think.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-prepositions-common",
      title: "Married to, angry with, reach home",
      level: 2,
      summary: "Prepositions that go with certain words",
      rules: [
        "Say married to someone. Not: married with.",
        "Say angry with a person and angry about a thing.",
        "Say reach home or reach Chennai, with no to. Say enter the room, with no into.",
        "Say good at something, interested in something, afraid of something, depend on something.",
      ],
      examples: [
        "She is married to a doctor.",
        "I reached home at nine.",
        "He's very good at maths.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "She is married ___ my cousin.",
          options: ["with", "to", "by"],
          answer: "to",
          why: "We say married to.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "We reached to Delhi at night.",
            "We reached Delhi at night.",
            "We reached at Delhi at night."
          ],
          answer: "We reached Delhi at night.",
          why: "Reach takes no preposition.",
        ),
        GrammarQuestion(
          prompt: "My boss is angry ___ me.",
          options: ["on", "with", "at"],
          answer: "with",
          why: "Angry with a person.",
        ),
        GrammarQuestion(
          prompt: "Are you afraid ___ dogs?",
          options: ["from", "of", "with"],
          answer: "of",
          why: "We say afraid of.",
        ),
        GrammarQuestion(
          prompt: "It depends ___ the weather.",
          options: ["of", "on", "from"],
          answer: "on",
          why: "We say depend on.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Please enter into the room.",
            "Please enter the room.",
            "Please enter in the room."
          ],
          answer: "Please enter the room.",
          why: "Enter takes no preposition.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-polite-english",
      title: "Could I have, not I want",
      level: 1,
      summary: "Sounding polite, not rude",
      rules: [
        "Say could I have or can I get, not I want: Could I have a coffee, please?",
        "Ask with could you, can you or would you mind: Could you help me?",
        "Say please and thank you more than you think. In English they are used for small things too.",
        "To disagree, soften it: I'm not sure that's right. I see your point, but…",
      ],
      examples: [
        "Could I have the bill, please?",
        "Would you mind closing the window?",
        "Sorry, could you say that again?",
      ],
      questions: [
        GrammarQuestion(
          prompt: "Which is most polite at a restaurant?",
          options: [
            "I want one dosa.",
            "Could I have a dosa, please?",
            "Give dosa."
          ],
          answer: "Could I have a dosa, please?",
          why: "Could I have… please sounds polite.",
        ),
        GrammarQuestion(
          prompt: "Which is most polite?",
          options: [
            "Tell me the time.",
            "Could you tell me the time, please?",
            "You tell time."
          ],
          answer: "Could you tell me the time, please?",
          why: "Ask with could you and please.",
        ),
        GrammarQuestion(
          prompt: "___ you mind waiting a minute?",
          options: ["Do", "Would", "Will"],
          answer: "Would",
          why: "Would you mind is very polite.",
        ),
        GrammarQuestion(
          prompt: "Which is a polite way to disagree?",
          options: [
            "You are wrong.",
            "I'm not sure that's right.",
            "No, wrong."
          ],
          answer: "I'm not sure that's right.",
          why: "Soften the disagreement.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "Sorry, come again?",
            "Sorry, could you say that again?",
            "What? Repeat."
          ],
          answer: "Sorry, could you say that again?",
          why: "A polite way to ask someone to repeat.",
        ),
        GrammarQuestion(
          prompt: "Someone gives you a glass of water. You say:",
          options: ["Okay.", "Thank you.", "Give more."],
          answer: "Thank you.",
          why: "Say thank you even for small things.",
        ),
      ],
    ),
    GrammarLesson(
      id: "mistake-time-words",
      title: "On Monday, next Monday, at night",
      level: 1,
      summary: "Small words with time",
      rules: [
        "Use on with days and dates: on Monday, on 5 June. Use in with months, years and parts of the day: in May, in the morning.",
        "Use at with clock times and with night: at 7 o'clock, at night.",
        "Don't use on or in with next, last, this and every: next Monday, last year, this evening, every day.",
        "Say what time is it? or what's the time? Not: what is the time now?",
      ],
      examples: [
        "I'll see you on Friday.",
        "We met last week.",
        "The meeting is at three.",
      ],
      questions: [
        GrammarQuestion(
          prompt: "The shop is closed ___ Sundays.",
          options: ["in", "on", "at"],
          answer: "on",
          why: "Days take on.",
        ),
        GrammarQuestion(
          prompt: "I'll call you ___ Monday.",
          options: ["on next", "next", "in next"],
          answer: "next",
          why: "No on with next.",
        ),
        GrammarQuestion(
          prompt: "I can't sleep well ___ night.",
          options: ["in", "at", "on"],
          answer: "at",
          why: "We say at night.",
        ),
        GrammarQuestion(
          prompt: "My birthday is ___ August.",
          options: ["on", "in", "at"],
          answer: "in",
          why: "Months take in.",
        ),
        GrammarQuestion(
          prompt: "Which is correct?",
          options: [
            "I'll go on this Saturday.",
            "I'll go this Saturday.",
            "I'll go at this Saturday."
          ],
          answer: "I'll go this Saturday.",
          why: "No on with this.",
        ),
        GrammarQuestion(
          prompt: "The train leaves ___ 6:30.",
          options: ["on", "in", "at"],
          answer: "at",
          why: "Clock times take at.",
        ),
      ],
    ),
  ];
}
