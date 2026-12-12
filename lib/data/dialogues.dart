// Generated: short everyday conversations for listening practice.
import '../models/dialogue.dart';

/// Everyday conversations, from beginner to advanced.
class Dialogues {
  Dialogues._();

  static const List<Dialogue> all = [
    Dialogue(
      id: 'tea-shop',
      title: 'At the tea shop',
      level: 1,
      situation: 'Ravi buys tea and a snack.',
      lines: [
        DialogueLine('Shopkeeper', 'Good morning! What would you like?'),
        DialogueLine('Ravi', 'One cup of tea, please. Not too sweet.'),
        DialogueLine('Shopkeeper', 'Sure. Anything to eat?'),
        DialogueLine('Ravi', 'Yes, two biscuits, please. How much is that?'),
        DialogueLine('Shopkeeper', 'That is thirty rupees.'),
        DialogueLine('Ravi', 'Here you go. Thank you!'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'What does Ravi want to drink?',
          options: ['Tea', 'Coffee', 'Juice', 'Milk'],
          answer: 'Tea',
        ),
        ListenQuestion(
          prompt: 'How does Ravi like his tea?',
          options: ['Not too sweet', 'Very sweet', 'With lemon', 'Very hot'],
          answer: 'Not too sweet',
        ),
        ListenQuestion(
          prompt: 'How much does Ravi pay?',
          options: [
            'Thirty rupees',
            'Thirteen rupees',
            'Twenty rupees',
            'Forty rupees'
          ],
          answer: 'Thirty rupees',
        ),
      ],
      dictation: [1, 4],
    ),
    Dialogue(
      id: 'meeting-friend',
      title: 'Meeting a new friend',
      level: 1,
      situation: 'Priya meets Arun at a party.',
      lines: [
        DialogueLine('Priya', 'Hi, I am Priya. What is your name?'),
        DialogueLine('Arun', 'Hi Priya, I am Arun. Nice to meet you.'),
        DialogueLine('Priya', 'Nice to meet you too. Where are you from?'),
        DialogueLine('Arun', 'I am from Madurai, but I live in Chennai now.'),
        DialogueLine('Priya', 'Oh, nice! What do you do?'),
        DialogueLine('Arun', 'I am a teacher at a primary school.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'Where is Arun from?',
          options: ['Madurai', 'Chennai', 'Delhi', 'Coimbatore'],
          answer: 'Madurai',
        ),
        ListenQuestion(
          prompt: 'Where does Arun live now?',
          options: ['Chennai', 'Madurai', 'Bengaluru', 'Mumbai'],
          answer: 'Chennai',
        ),
        ListenQuestion(
          prompt: 'What is Arun\'s job?',
          options: ['Teacher', 'Doctor', 'Driver', 'Engineer'],
          answer: 'Teacher',
        ),
      ],
      dictation: [1, 5],
    ),
    Dialogue(
      id: 'directions',
      title: 'Asking for directions',
      level: 1,
      situation: 'A tourist asks how to get to the bus stand.',
      lines: [
        DialogueLine('Tourist', 'Excuse me, where is the bus stand?'),
        DialogueLine('Woman', 'Go straight and turn left at the temple.'),
        DialogueLine('Tourist', 'Is it far from here?'),
        DialogueLine('Woman', 'No, it is about five minutes on foot.'),
        DialogueLine('Tourist', 'Thank you so much.'),
        DialogueLine('Woman', 'You are welcome. Have a nice day!'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'Where does the tourist want to go?',
          options: [
            'The bus stand',
            'The temple',
            'The railway station',
            'The market'
          ],
          answer: 'The bus stand',
        ),
        ListenQuestion(
          prompt: 'Where should he turn left?',
          options: [
            'At the temple',
            'At the bank',
            'At the school',
            'At the park'
          ],
          answer: 'At the temple',
        ),
        ListenQuestion(
          prompt: 'How long does it take to walk there?',
          options: [
            'About five minutes',
            'About fifteen minutes',
            'About an hour',
            'About two minutes'
          ],
          answer: 'About five minutes',
        ),
      ],
      dictation: [1, 3],
    ),
    Dialogue(
      id: 'phone-call',
      title: 'A phone call',
      level: 1,
      situation: 'Meena calls her friend Divya to make plans.',
      lines: [
        DialogueLine('Meena', 'Hi Divya, are you free this evening?'),
        DialogueLine('Divya', 'Yes, I am free after six. Why?'),
        DialogueLine('Meena', 'Let us go to the new park near my house.'),
        DialogueLine('Divya', 'Sounds good. What time should I come?'),
        DialogueLine('Meena', 'Come at half past six.'),
        DialogueLine('Divya', 'Okay, see you then!'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'When is Divya free?',
          options: [
            'After six',
            'After four',
            'In the morning',
            'At lunch time'
          ],
          answer: 'After six',
        ),
        ListenQuestion(
          prompt: 'Where do they want to go?',
          options: ['A new park', 'A cinema', 'A shop', 'A restaurant'],
          answer: 'A new park',
        ),
        ListenQuestion(
          prompt: 'What time will Divya come?',
          options: [
            'Half past six',
            'Six o\'clock',
            'Seven o\'clock',
            'Half past five'
          ],
          answer: 'Half past six',
        ),
      ],
      dictation: [0, 4],
    ),
    Dialogue(
      id: 'family-dinner',
      title: 'What\'s for dinner?',
      level: 1,
      situation: 'A son asks his mother about dinner.',
      lines: [
        DialogueLine('Son', 'Amma, what are we having for dinner?'),
        DialogueLine('Mother', 'I am making dosa and coconut chutney.'),
        DialogueLine('Son', 'Great, that is my favourite! Can I help?'),
        DialogueLine('Mother', 'Yes, please cut the onions for the sambar.'),
        DialogueLine('Son', 'Okay. When will dinner be ready?'),
        DialogueLine('Mother', 'In about thirty minutes.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'What is the mother making?',
          options: ['Dosa and chutney', 'Rice and dal', 'Biryani', 'Chapati'],
          answer: 'Dosa and chutney',
        ),
        ListenQuestion(
          prompt: 'How does the son help?',
          options: [
            'He cuts the onions',
            'He washes the plates',
            'He buys milk',
            'He makes tea'
          ],
          answer: 'He cuts the onions',
        ),
        ListenQuestion(
          prompt: 'When will dinner be ready?',
          options: [
            'In about thirty minutes',
            'In ten minutes',
            'In an hour',
            'Right now'
          ],
          answer: 'In about thirty minutes',
        ),
      ],
      dictation: [2, 5],
    ),
    Dialogue(
      id: 'shopping-shirt',
      title: 'Buying a shirt',
      level: 1,
      situation: 'Karthik is buying a shirt at a clothes shop.',
      lines: [
        DialogueLine('Karthik', 'Excuse me, do you have this shirt in blue?'),
        DialogueLine('Assistant', 'Yes, we do. What size do you need?'),
        DialogueLine('Karthik', 'Medium, please. Can I try it on?'),
        DialogueLine(
            'Assistant', 'Of course. The changing room is over there.'),
        DialogueLine('Karthik', 'It fits well. I will take it.'),
        DialogueLine('Assistant', 'Great. You can pay at the counter.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'What colour shirt does Karthik want?',
          options: ['Blue', 'Black', 'White', 'Green'],
          answer: 'Blue',
        ),
        ListenQuestion(
          prompt: 'What size does he need?',
          options: ['Medium', 'Small', 'Large', 'Extra large'],
          answer: 'Medium',
        ),
        ListenQuestion(
          prompt: 'Does Karthik buy the shirt?',
          options: [
            'Yes, it fits well',
            'No, it is too big',
            'No, it is too expensive',
            'No, they do not have it'
          ],
          answer: 'Yes, it fits well',
        ),
      ],
      dictation: [0, 4],
    ),
    Dialogue(
      id: 'weather-chat',
      title: 'Talking about the weather',
      level: 1,
      situation: 'Two neighbours chat in the morning.',
      lines: [
        DialogueLine('Lakshmi', 'Good morning! It is very hot today.'),
        DialogueLine(
            'Suresh', 'Yes, it is. The news says it will rain in the evening.'),
        DialogueLine('Lakshmi', 'I hope so. My plants need water.'),
        DialogueLine('Suresh', 'Do not forget your umbrella if you go out.'),
        DialogueLine('Lakshmi', 'Thanks for telling me. I will take one.'),
        DialogueLine('Suresh', 'Have a good day!'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'What is the weather like in the morning?',
          options: ['Very hot', 'Cold', 'Rainy', 'Windy'],
          answer: 'Very hot',
        ),
        ListenQuestion(
          prompt: 'When will it rain?',
          options: ['In the evening', 'In the morning', 'At night', 'Tomorrow'],
          answer: 'In the evening',
        ),
        ListenQuestion(
          prompt: 'Why does Lakshmi want rain?',
          options: [
            'Her plants need water',
            'She likes the cold',
            'She wants to stay home',
            'She is tired of the heat'
          ],
          answer: 'Her plants need water',
        ),
      ],
      dictation: [1, 3],
    ),
    Dialogue(
      id: 'doctor-visit',
      title: 'At the doctor',
      level: 2,
      situation: 'Anand tells the doctor he is not feeling well.',
      lines: [
        DialogueLine('Doctor', 'Hello, what seems to be the problem?'),
        DialogueLine(
            'Anand', 'I have had a fever and a sore throat since Monday.'),
        DialogueLine('Doctor', 'Do you have a cough or a headache?'),
        DialogueLine('Anand', 'A slight headache, but no cough.'),
        DialogueLine('Doctor',
            'It looks like a throat infection. Take this medicine twice a day for five days.'),
        DialogueLine('Anand', 'Thank you, doctor. Should I stay at home?'),
        DialogueLine(
            'Doctor', 'Yes, rest for two days and drink lots of warm water.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'Since when has Anand been ill?',
          options: [
            'Since Monday',
            'Since yesterday',
            'Since last week',
            'Since Friday'
          ],
          answer: 'Since Monday',
        ),
        ListenQuestion(
          prompt: 'What does the doctor think it is?',
          options: [
            'A throat infection',
            'A bad cough',
            'An allergy',
            'A stomach problem'
          ],
          answer: 'A throat infection',
        ),
        ListenQuestion(
          prompt: 'How often should Anand take the medicine?',
          options: [
            'Twice a day',
            'Once a day',
            'Three times a day',
            'Only at night'
          ],
          answer: 'Twice a day',
        ),
      ],
      dictation: [1, 6],
    ),
    Dialogue(
      id: 'train-ticket',
      title: 'Booking a train ticket',
      level: 2,
      situation: 'Selvi books a ticket at the railway station.',
      lines: [
        DialogueLine('Selvi',
            'I would like a ticket to Bengaluru for tomorrow, please.'),
        DialogueLine('Clerk', 'Morning or evening train?'),
        DialogueLine('Selvi', 'The morning one. What time does it leave?'),
        DialogueLine('Clerk', 'It leaves at six forty from platform three.'),
        DialogueLine('Selvi', 'Is there a seat by the window?'),
        DialogueLine('Clerk',
            'Yes, there is one left. That will be four hundred and fifty rupees.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'Where is Selvi going?',
          options: ['Bengaluru', 'Chennai', 'Mysuru', 'Hyderabad'],
          answer: 'Bengaluru',
        ),
        ListenQuestion(
          prompt: 'What time does the train leave?',
          options: ['Six forty', 'Six fourteen', 'Seven forty', 'Four fifty'],
          answer: 'Six forty',
        ),
        ListenQuestion(
          prompt: 'Which platform does the train leave from?',
          options: [
            'Platform three',
            'Platform six',
            'Platform four',
            'Platform one'
          ],
          answer: 'Platform three',
        ),
      ],
      dictation: [0, 3],
    ),
    Dialogue(
      id: 'job-interview',
      title: 'A job interview',
      level: 2,
      situation: 'Nisha is at an interview for an office job.',
      lines: [
        DialogueLine(
            'Manager', 'Thank you for coming, Nisha. Tell me about yourself.'),
        DialogueLine('Nisha',
            'I finished my degree in commerce last year, and I have worked at a bank for eight months.'),
        DialogueLine('Manager', 'Why do you want to join our company?'),
        DialogueLine('Nisha',
            'I want to learn more about accounts, and your company has a great team.'),
        DialogueLine('Manager', 'Can you start next month?'),
        DialogueLine('Nisha', 'Yes, I can start on the first.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'What did Nisha study?',
          options: ['Commerce', 'Science', 'Engineering', 'Arts'],
          answer: 'Commerce',
        ),
        ListenQuestion(
          prompt: 'How long has she worked at a bank?',
          options: ['Eight months', 'Eight years', 'Two years', 'Six months'],
          answer: 'Eight months',
        ),
        ListenQuestion(
          prompt: 'When can Nisha start?',
          options: [
            'On the first of next month',
            'Tomorrow',
            'Next week',
            'In two months'
          ],
          answer: 'On the first of next month',
        ),
      ],
      dictation: [1, 5],
    ),
    Dialogue(
      id: 'restaurant-order',
      title: 'Ordering at a restaurant',
      level: 2,
      situation: 'A couple orders lunch at a restaurant.',
      lines: [
        DialogueLine('Waiter', 'Are you ready to order?'),
        DialogueLine(
            'Kavya', 'Yes. I will have the vegetable biryani, please.'),
        DialogueLine(
            'Hari', 'And I would like the chicken curry with two chapatis.'),
        DialogueLine('Waiter', 'Anything to drink?'),
        DialogueLine(
            'Kavya', 'Two glasses of lemon juice, please. Not too much sugar.'),
        DialogueLine(
            'Waiter', 'Sure. Your food will be ready in fifteen minutes.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'What does Kavya order?',
          options: ['Vegetable biryani', 'Chicken curry', 'Fried rice', 'Dosa'],
          answer: 'Vegetable biryani',
        ),
        ListenQuestion(
          prompt: 'What do they drink?',
          options: ['Lemon juice', 'Tea', 'Water', 'Mango juice'],
          answer: 'Lemon juice',
        ),
        ListenQuestion(
          prompt: 'How long will the food take?',
          options: [
            'Fifteen minutes',
            'Fifty minutes',
            'Five minutes',
            'Half an hour'
          ],
          answer: 'Fifteen minutes',
        ),
      ],
      dictation: [1, 5],
    ),
    Dialogue(
      id: 'late-for-work',
      title: 'Running late',
      level: 2,
      situation: 'Vijay calls his manager because he is late.',
      lines: [
        DialogueLine(
            'Vijay', 'Good morning, sir. I am sorry, but I am running late.'),
        DialogueLine('Manager', 'What happened?'),
        DialogueLine(
            'Vijay', 'My bus broke down, so I am waiting for another one.'),
        DialogueLine('Manager',
            'No problem. Will you be here for the ten o\'clock meeting?'),
        DialogueLine('Vijay',
            'I think so. I should reach the office by half past nine.'),
        DialogueLine(
            'Manager', 'Okay. Send me a message if you are delayed again.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'Why is Vijay late?',
          options: [
            'His bus broke down',
            'He woke up late',
            'There was heavy rain',
            'He was ill'
          ],
          answer: 'His bus broke down',
        ),
        ListenQuestion(
          prompt: 'What time is the meeting?',
          options: [
            'Ten o\'clock',
            'Half past nine',
            'Nine o\'clock',
            'Eleven o\'clock'
          ],
          answer: 'Ten o\'clock',
        ),
        ListenQuestion(
          prompt: 'When does Vijay think he will reach the office?',
          options: [
            'By half past nine',
            'By ten o\'clock',
            'By noon',
            'By nine'
          ],
          answer: 'By half past nine',
        ),
      ],
      dictation: [2, 4],
    ),
    Dialogue(
      id: 'hotel-checkin',
      title: 'Checking in at a hotel',
      level: 2,
      situation: 'Ramesh arrives at a hotel in Ooty.',
      lines: [
        DialogueLine(
            'Receptionist', 'Good evening. Welcome to the Hill View Hotel.'),
        DialogueLine('Ramesh',
            'Hi, I have a reservation for two nights. My name is Ramesh Kumar.'),
        DialogueLine('Receptionist',
            'Yes, Mr Kumar. You are in room two hundred and five, on the second floor.'),
        DialogueLine('Ramesh', 'What time is breakfast?'),
        DialogueLine('Receptionist',
            'Breakfast is from seven to ten in the dining hall.'),
        DialogueLine('Ramesh', 'And is there free Wi-Fi in the room?'),
        DialogueLine('Receptionist', 'Yes, the password is on your key card.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'How many nights will Ramesh stay?',
          options: ['Two nights', 'One night', 'Three nights', 'A week'],
          answer: 'Two nights',
        ),
        ListenQuestion(
          prompt: 'Which floor is his room on?',
          options: [
            'The second floor',
            'The fifth floor',
            'The ground floor',
            'The first floor'
          ],
          answer: 'The second floor',
        ),
        ListenQuestion(
          prompt: 'Where can he find the Wi-Fi password?',
          options: [
            'On his key card',
            'At the front desk',
            'In the dining hall',
            'On the door'
          ],
          answer: 'On his key card',
        ),
      ],
      dictation: [1, 4],
    ),
    Dialogue(
      id: 'weekend-plans',
      title: 'Weekend plans',
      level: 2,
      situation: 'Two colleagues talk about their weekend.',
      lines: [
        DialogueLine('Deepa', 'Do you have any plans for the weekend?'),
        DialogueLine(
            'Manoj', 'I am going to my cousin\'s wedding in Trichy on Sunday.'),
        DialogueLine('Deepa', 'That sounds fun! Are you driving there?'),
        DialogueLine('Manoj',
            'No, I am taking the train on Saturday night. What about you?'),
        DialogueLine(
            'Deepa', 'Nothing special. I just want to relax and read a book.'),
        DialogueLine('Manoj', 'That sounds nice too. Enjoy your weekend!'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'Where is the wedding?',
          options: ['In Trichy', 'In Chennai', 'In Salem', 'In Madurai'],
          answer: 'In Trichy',
        ),
        ListenQuestion(
          prompt: 'How is Manoj travelling?',
          options: ['By train', 'By car', 'By bus', 'By plane'],
          answer: 'By train',
        ),
        ListenQuestion(
          prompt: 'What will Deepa do?',
          options: [
            'Relax and read a book',
            'Go to a wedding',
            'Visit her family',
            'Go shopping'
          ],
          answer: 'Relax and read a book',
        ),
      ],
      dictation: [1, 4],
    ),
    Dialogue(
      id: 'returning-item',
      title: 'Returning a phone charger',
      level: 2,
      situation: 'Sanjay returns a charger that does not work.',
      lines: [
        DialogueLine('Sanjay',
            'Hi, I bought this charger here yesterday, but it does not work.'),
        DialogueLine(
            'Assistant', 'I am sorry about that. Do you have the receipt?'),
        DialogueLine('Sanjay', 'Yes, here it is.'),
        DialogueLine(
            'Assistant', 'Would you like a new charger or your money back?'),
        DialogueLine('Sanjay',
            'A new one, please. But can you check that it works first?'),
        DialogueLine('Assistant', 'Of course. Let me try it now.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'When did Sanjay buy the charger?',
          options: ['Yesterday', 'Last week', 'Today', 'Last month'],
          answer: 'Yesterday',
        ),
        ListenQuestion(
          prompt: 'What does the assistant ask for?',
          options: ['The receipt', 'His phone', 'His address', 'His name'],
          answer: 'The receipt',
        ),
        ListenQuestion(
          prompt: 'What does Sanjay choose?',
          options: [
            'A new charger',
            'His money back',
            'A different shop',
            'A cheaper charger'
          ],
          answer: 'A new charger',
        ),
      ],
      dictation: [0, 4],
    ),
    Dialogue(
      id: 'flat-rent',
      title: 'Looking for a flat',
      level: 3,
      situation: 'Gowri calls about a flat she saw online.',
      lines: [
        DialogueLine('Gowri',
            'Hello, I am calling about the two-bedroom flat in Anna Nagar. Is it still available?'),
        DialogueLine('Owner', 'Yes, it is. Would you like to come and see it?'),
        DialogueLine('Gowri',
            'I would. How much is the rent, and does it include maintenance?'),
        DialogueLine('Owner',
            'It is eighteen thousand a month, and maintenance is an extra one thousand.'),
        DialogueLine('Gowri', 'I see. How much is the deposit?'),
        DialogueLine('Owner',
            'Three months\' rent. You could come and see it on Saturday morning, if that suits you.'),
        DialogueLine('Gowri', 'Saturday at eleven works for me. See you then.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'How many bedrooms does the flat have?',
          options: ['Two', 'One', 'Three', 'Four'],
          answer: 'Two',
        ),
        ListenQuestion(
          prompt: 'How much is the maintenance?',
          options: [
            'One thousand a month',
            'Eighteen thousand a month',
            'Three thousand a month',
            'It is included'
          ],
          answer: 'One thousand a month',
        ),
        ListenQuestion(
          prompt: 'When will Gowri see the flat?',
          options: [
            'Saturday at eleven',
            'Sunday morning',
            'Saturday evening',
            'Friday at eleven'
          ],
          answer: 'Saturday at eleven',
        ),
      ],
      dictation: [2, 6],
    ),
    Dialogue(
      id: 'team-meeting',
      title: 'A team meeting',
      level: 3,
      situation: 'A manager and two team members discuss a project.',
      lines: [
        DialogueLine(
            'Manager', 'Let us start. Where are we with the new website?'),
        DialogueLine('Ashok',
            'The design is finished, but the payment page is taking longer than we expected.'),
        DialogueLine(
            'Manager', 'Will we still be able to launch on the fifteenth?'),
        DialogueLine('Ashok', 'Honestly, I think we need one more week.'),
        DialogueLine('Revathi',
            'I could help with the testing, so Ashok can focus on the payment page.'),
        DialogueLine(
            'Manager', 'Good idea. Let us aim for the twenty-second, then.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'Which part is taking longer?',
          options: [
            'The payment page',
            'The design',
            'The testing',
            'The home page'
          ],
          answer: 'The payment page',
        ),
        ListenQuestion(
          prompt: 'How does Revathi offer to help?',
          options: [
            'With the testing',
            'With the design',
            'With the budget',
            'With the meeting'
          ],
          answer: 'With the testing',
        ),
        ListenQuestion(
          prompt: 'What is the new launch date?',
          options: [
            'The twenty-second',
            'The fifteenth',
            'The twentieth',
            'Next month'
          ],
          answer: 'The twenty-second',
        ),
      ],
      dictation: [1, 5],
    ),
    Dialogue(
      id: 'complaint-internet',
      title: 'Complaining about the internet',
      level: 3,
      situation: 'Mohan calls his internet company.',
      lines: [
        DialogueLine(
            'Agent', 'Thank you for calling. How can I help you today?'),
        DialogueLine('Mohan',
            'My internet has been cutting out every evening for the past week.'),
        DialogueLine('Agent',
            'I am sorry to hear that. Have you tried restarting your router?'),
        DialogueLine('Mohan', 'Yes, several times, but it keeps happening.'),
        DialogueLine('Agent',
            'In that case, I will book a technician to visit you. Is tomorrow afternoon convenient?'),
        DialogueLine('Mohan',
            'Tomorrow afternoon is fine. Will I be charged for the visit?'),
        DialogueLine('Agent',
            'No, the visit is free because the problem is on our side.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'When does Mohan\'s internet cut out?',
          options: [
            'Every evening',
            'Every morning',
            'At weekends',
            'All the time'
          ],
          answer: 'Every evening',
        ),
        ListenQuestion(
          prompt: 'What has Mohan already tried?',
          options: [
            'Restarting the router',
            'Buying a new router',
            'Calling a friend',
            'Changing his password'
          ],
          answer: 'Restarting the router',
        ),
        ListenQuestion(
          prompt: 'Why is the visit free?',
          options: [
            'The problem is on the company\'s side',
            'Mohan has a coupon',
            'It is his first visit',
            'Mohan pays every year'
          ],
          answer: 'The problem is on the company\'s side',
        ),
      ],
      dictation: [1, 6],
    ),
    Dialogue(
      id: 'advice-friend',
      title: 'Asking a friend for advice',
      level: 3,
      situation: 'Bala asks his friend about learning English.',
      lines: [
        DialogueLine('Bala',
            'I really want to speak English more confidently. Have you got any tips?'),
        DialogueLine('Swathi',
            'The best thing I did was practise every single day, even for ten minutes.'),
        DialogueLine('Bala',
            'But I get nervous and forget words when I talk to people.'),
        DialogueLine('Swathi',
            'That is normal. Try talking to yourself first, or record your voice and listen back.'),
        DialogueLine(
            'Bala', 'That is a good idea. Did you watch films in English too?'),
        DialogueLine('Swathi',
            'Yes, with English subtitles. It helped me learn how people really speak.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'What does Bala want?',
          options: [
            'To speak English more confidently',
            'To write better emails',
            'To pass an exam',
            'To find a job abroad'
          ],
          answer: 'To speak English more confidently',
        ),
        ListenQuestion(
          prompt: 'How long did Swathi practise each day?',
          options: [
            'Even ten minutes',
            'Two hours',
            'One hour',
            'Thirty minutes'
          ],
          answer: 'Even ten minutes',
        ),
        ListenQuestion(
          prompt: 'How did Swathi watch films?',
          options: [
            'With English subtitles',
            'Without sound',
            'In Tamil',
            'With no subtitles'
          ],
          answer: 'With English subtitles',
        ),
      ],
      dictation: [1, 5],
    ),
    Dialogue(
      id: 'bank-visit',
      title: 'At the bank',
      level: 3,
      situation: 'Usha opens a savings account.',
      lines: [
        DialogueLine(
            'Usha', 'Good morning. I would like to open a savings account.'),
        DialogueLine('Officer',
            'Certainly. Have you brought your ID and a proof of address?'),
        DialogueLine(
            'Usha', 'Yes, I have my Aadhaar card and an electricity bill.'),
        DialogueLine('Officer',
            'Perfect. Please fill in this form and sign at the bottom.'),
        DialogueLine('Usha', 'How long will it take for the account to open?'),
        DialogueLine('Officer',
            'It usually takes two working days. We will send you a message when it is ready.'),
      ],
      questions: [
        ListenQuestion(
          prompt: 'What kind of account does Usha want?',
          options: [
            'A savings account',
            'A loan account',
            'A business account',
            'A credit card'
          ],
          answer: 'A savings account',
        ),
        ListenQuestion(
          prompt: 'What does she use as proof of address?',
          options: [
            'An electricity bill',
            'A passport',
            'A rent receipt',
            'A bank statement'
          ],
          answer: 'An electricity bill',
        ),
        ListenQuestion(
          prompt: 'How long will the account take to open?',
          options: ['Two working days', 'Two weeks', 'One hour', 'Five days'],
          answer: 'Two working days',
        ),
      ],
      dictation: [0, 5],
    ),
  ];

  static Dialogue? byId(String id) {
    for (final d in all) {
      if (d.id == id) return d;
    }
    return null;
  }
}
