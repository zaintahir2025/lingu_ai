import 'package:drift/drift.dart';
import '../../../../core/database/database.dart';
import 'vocab_data.dart';

class _WordEntry {
  final int lessonId;
  final String word;
  final String translation;
  final String sentence;
  final String sentenceTranslation;

  const _WordEntry(
    this.lessonId,
    this.word,
    this.translation,
    this.sentence,
    this.sentenceTranslation,
  );
}

class LanguageCurriculum {
  LanguageCurriculum._();

  static List<VocabWordsCompanion> forLanguage(String code) {
    if (code == 'es') {
      return seedVocabWords;
    }

    final entries = switch (code) {
      'en' => _english,
      'fr' => _french,
      'ja' => _japanese,
      'de' => _german,
      _ => _english,
    };

    return [
      for (var i = 0; i < entries.length; i++)
        VocabWordsCompanion.insert(
          id: Value(i + 1),
          lessonId: entries[i].lessonId,
          word: entries[i].word,
          translation: entries[i].translation,
          exampleSentence: Value(entries[i].sentence),
          exampleTranslation: Value(entries[i].sentenceTranslation),
        ),
    ];
  }

  static const List<_WordEntry> _english = [
    // Lesson 1: Greetings & First Words
    _WordEntry(1, 'Hello', 'Greeting (Hi)', 'Hello! Nice to meet you.', 'Greeting someone warmly.'),
    _WordEntry(1, 'Good morning', 'Morning greeting', 'Good morning! How did you sleep?', 'Greeting before noon.'),
    _WordEntry(1, 'Good afternoon', 'Afternoon greeting', 'Good afternoon, everyone.', 'Greeting after 12 PM.'),
    _WordEntry(1, 'Good evening', 'Evening greeting', 'Good evening, welcome!', 'Greeting in the evening.'),
    _WordEntry(1, 'Goodbye', 'Farewell', 'Goodbye! See you tomorrow.', 'Saying farewell.'),
    _WordEntry(1, 'Please', 'Polite request', 'Water, please.', 'Making a polite request.'),
    _WordEntry(1, 'Thank you', 'Gratitude', 'Thank you very much!', 'Expressing thanks.'),
    _WordEntry(1, 'Yes', 'Affirmative', 'Yes, I understand.', 'Agreeing or confirming.'),
    _WordEntry(1, 'No', 'Negative', 'No, thank you.', 'Polite refusal.'),
    _WordEntry(1, 'Sorry', 'Apology', 'Sorry, I am late.', 'Apologizing politely.'),
    // Lesson 2: Introductions
    _WordEntry(2, 'My name is', 'Introducing yourself', 'My name is Alex.', 'Stating your name.'),
    _WordEntry(2, 'What is your name?', 'Asking someone\'s name', 'Hello, what is your name?', 'Polite introduction.'),
    _WordEntry(2, 'Friend', 'Companion', 'She is my best friend.', 'Talking about a friend.'),
    _WordEntry(2, 'Student', 'Learner', 'I am a language student.', 'Describing your role.'),
    _WordEntry(2, 'Teacher', 'Instructor', 'Our teacher is very helpful.', 'Describing a teacher.'),
    _WordEntry(2, 'Country', 'Nation', 'Which country are you from?', 'Asking origin.'),
    _WordEntry(2, 'City', 'Urban town', 'I live in a big city.', 'Describing where you live.'),
    _WordEntry(2, 'Language', 'Tongue / Speech', 'English is a global language.', 'Talking about languages.'),
    // Lesson 3: Numbers & Counting
    _WordEntry(3, 'One', '1', 'I have one apple.', 'Counting 1.'),
    _WordEntry(3, 'Two', '2', 'Two coffees, please.', 'Counting 2.'),
    _WordEntry(3, 'Three', '3', 'There are three books.', 'Counting 3.'),
    _WordEntry(3, 'Four', '4', 'Four seasons in a year.', 'Counting 4.'),
    _WordEntry(3, 'Five', '5', 'Give me five minutes.', 'Counting 5.'),
    _WordEntry(3, 'Ten', '10', 'I can count to ten.', 'Counting 10.'),
    // Lesson 4: Food & Dining
    _WordEntry(4, 'Water', 'Drinking water', 'Can I have a glass of water?', 'Ordering water.'),
    _WordEntry(4, 'Bread', 'Baked loaf', 'Fresh bread smells great.', 'Talking about bread.'),
    _WordEntry(4, 'Coffee', 'Hot drink', 'I drink coffee every morning.', 'Ordering coffee.'),
    _WordEntry(4, 'Apple', 'Fruit', 'An apple a day.', 'Naming fruit.'),
    _WordEntry(4, 'Breakfast', 'Morning meal', 'Breakfast is ready.', 'Talking about meals.'),
    _WordEntry(4, 'Delicious', 'Very tasty', 'This meal is delicious!', 'Complimenting food.'),
    // Lesson 5: Family
    _WordEntry(5, 'Mother', 'Mom', 'My mother loves cooking.', 'Family member.'),
    _WordEntry(5, 'Father', 'Dad', 'My father reads daily.', 'Family member.'),
    _WordEntry(5, 'Brother', 'Male sibling', 'My brother plays soccer.', 'Family member.'),
    _WordEntry(5, 'Sister', 'Female sibling', 'My sister speaks two languages.', 'Family member.'),
    _WordEntry(5, 'Family', 'Relatives', 'I love my family.', 'Talking about family.'),
    // Lessons 6–15
    _WordEntry(6, 'Airport', 'Travel hub', 'We arrived at the airport.', 'Travel vocabulary.'),
    _WordEntry(6, 'Ticket', 'Travel pass', 'Here is my train ticket.', 'Travel vocabulary.'),
    _WordEntry(7, 'Price', 'Cost', 'What is the price of this?', 'Shopping.'),
    _WordEntry(7, 'Market', 'Place to shop', 'Let us go to the market.', 'Shopping.'),
    _WordEntry(8, 'Morning', 'Start of day', 'I wake up early in the morning.', 'Daily routine.'),
    _WordEntry(8, 'Sleep', 'Rest', 'I sleep eight hours.', 'Daily routine.'),
    _WordEntry(9, 'Sunny', 'Bright weather', 'Today is sunny and warm.', 'Weather.'),
    _WordEntry(9, 'Rain', 'Precipitation', 'Take an umbrella for the rain.', 'Weather.'),
    _WordEntry(10, 'House', 'Home', 'Our house has a garden.', 'Home.'),
    _WordEntry(10, 'Kitchen', 'Cooking room', 'We cook dinner in the kitchen.', 'Home.'),
    _WordEntry(11, 'Office', 'Workplace', 'I work in an office.', 'Work.'),
    _WordEntry(12, 'Health', 'Wellbeing', 'Exercise is good for health.', 'Health.'),
    _WordEntry(13, 'Computer', 'Tech device', 'I learn languages on my computer.', 'Technology.'),
    _WordEntry(14, 'Music', 'Art of sound', 'I listen to music every day.', 'Culture.'),
    _WordEntry(15, 'Help', 'Assistance', 'Please help me find the station.', 'Safety.'),
  ];

  static const List<_WordEntry> _french = [
    // Lesson 1: Greetings
    _WordEntry(1, 'Bonjour', 'Hello / Good day', 'Bonjour ! Comment allez-vous ?', 'Hello! How are you?'),
    _WordEntry(1, 'Bonsoir', 'Good evening', 'Bonsoir à tous.', 'Good evening everyone.'),
    _WordEntry(1, 'Au revoir', 'Goodbye', 'Au revoir, à demain !', 'Goodbye, see you tomorrow!'),
    _WordEntry(1, 'À bientôt', 'See you soon', 'Merci et à bientôt.', 'Thank you and see you soon.'),
    _WordEntry(1, 'Merci', 'Thank you', 'Merci beaucoup pour votre aide.', 'Thank you very much for your help.'),
    _WordEntry(1, 'S\'il vous plaît', 'Please', 'Un café, s\'il vous plaît.', 'A coffee, please.'),
    _WordEntry(1, 'De rien', 'You are welcome', '— Merci ! — De rien.', '— Thank you! — You are welcome.'),
    _WordEntry(1, 'Oui', 'Yes', 'Oui, je comprends.', 'Yes, I understand.'),
    _WordEntry(1, 'Non', 'No', 'Non, merci.', 'No, thank you.'),
    _WordEntry(1, 'Pardon', 'Excuse me / Sorry', 'Pardon, où est la gare ?', 'Excuse me, where is the station?'),
    // Lesson 2: Introductions
    _WordEntry(2, 'Je m\'appelle', 'My name is', 'Je m\'appelle Marie.', 'My name is Marie.'),
    _WordEntry(2, 'Comment tu t\'appelles ?', 'What is your name?', 'Salut, comment tu t\'appelles ?', 'Hi, what is your name?'),
    _WordEntry(2, 'Enchanté', 'Nice to meet you', 'Enchanté de faire votre connaissance.', 'Pleased to meet you.'),
    _WordEntry(2, 'Ami', 'Friend', 'C\'est mon meilleur ami.', 'He is my best friend.'),
    _WordEntry(2, 'Étudiant', 'Student', 'Je suis étudiant en français.', 'I am a French student.'),
    _WordEntry(2, 'Pays', 'Country', 'Quel est votre pays ?', 'What is your country?'),
    _WordEntry(2, 'Ville', 'City', 'Paris est une belle ville.', 'Paris is a beautiful city.'),
    _WordEntry(2, 'Langue', 'Language', 'Le français est une belle langue.', 'French is a beautiful language.'),
    // Lesson 3: Numbers
    _WordEntry(3, 'Un', 'One', 'J\'ai un livre.', 'I have one book.'),
    _WordEntry(3, 'Deux', 'Two', 'Deux billets, s\'il vous plaît.', 'Two tickets, please.'),
    _WordEntry(3, 'Trois', 'Three', 'Trois pommes rouges.', 'Three red apples.'),
    _WordEntry(3, 'Quatre', 'Four', 'Il est quatre heures.', 'It is four o\'clock.'),
    _WordEntry(3, 'Cinq', 'Five', 'Cinq minutes, s\'il vous plaît.', 'Five minutes, please.'),
    _WordEntry(3, 'Dix', 'Ten', 'Je compte jusqu\'à dix.', 'I count to ten.'),
    // Lesson 4: Food
    _WordEntry(4, 'Eau', 'Water', 'Un verre d\'eau, s\'il vous plaît.', 'A glass of water, please.'),
    _WordEntry(4, 'Pain', 'Bread', 'Le pain français est délicieux.', 'French bread is delicious.'),
    _WordEntry(4, 'Café', 'Coffee', 'Je bois un café le matin.', 'I drink coffee in the morning.'),
    _WordEntry(4, 'Pomme', 'Apple', 'Une pomme verte.', 'A green apple.'),
    _WordEntry(4, 'Fromage', 'Cheese', 'J\'aime le fromage.', 'I like cheese.'),
    _WordEntry(4, 'Délicieux', 'Delicious', 'Ce repas est délicieux !', 'This meal is delicious!'),
    // Lesson 5: Family
    _WordEntry(5, 'Mère', 'Mother', 'Ma mère cuisine très bien.', 'My mother cooks very well.'),
    _WordEntry(5, 'Père', 'Father', 'Mon père lit le journal.', 'My father reads the newspaper.'),
    _WordEntry(5, 'Frère', 'Brother', 'Mon frère habite à Lyon.', 'My brother lives in Lyon.'),
    _WordEntry(5, 'Sœur', 'Sister', 'Ma sœur parle français.', 'My sister speaks French.'),
    _WordEntry(5, 'Famille', 'Family', 'J\'aime ma famille.', 'I love my family.'),
    // Lessons 6–15
    _WordEntry(6, 'Gare', 'Train station', 'Où est la gare ?', 'Where is the train station?'),
    _WordEntry(6, 'Billet', 'Ticket', 'Voici mon billet de train.', 'Here is my train ticket.'),
    _WordEntry(7, 'Prix', 'Price', 'Quel est le prix ?', 'What is the price?'),
    _WordEntry(7, 'Marché', 'Market', 'Allons au marché.', 'Let us go to the market.'),
    _WordEntry(8, 'Matin', 'Morning', 'Je me lève tôt le matin.', 'I wake up early in the morning.'),
    _WordEntry(8, 'Dormir', 'To sleep', 'Je dois dormir huit heures.', 'I need to sleep eight hours.'),
    _WordEntry(9, 'Soleil', 'Sun', 'Il y a du soleil aujourd\'hui.', 'It is sunny today.'),
    _WordEntry(9, 'Pluie', 'Rain', 'Prenez un parapluie pour la pluie.', 'Take an umbrella for the rain.'),
    _WordEntry(10, 'Maison', 'House', 'Notre maison est grande.', 'Our house is big.'),
    _WordEntry(10, 'Cuisine', 'Kitchen', 'Nous préparons le dîner dans la cuisine.', 'We prepare dinner in the kitchen.'),
    _WordEntry(11, 'Bureau', 'Office', 'Je travaille au bureau.', 'I work at the office.'),
    _WordEntry(12, 'Santé', 'Health', 'Le sport est bon pour la santé.', 'Sport is good for health.'),
    _WordEntry(13, 'Ordinateur', 'Computer', 'J\'étudie sur mon ordinateur.', 'I study on my computer.'),
    _WordEntry(14, 'Musique', 'Music', 'J\'écoute de la musique.', 'I listen to music.'),
    _WordEntry(15, 'Aide', 'Help', 'J\'ai besoin d\'aide, s\'il vous plaît.', 'I need help, please.'),
  ];

  static const List<_WordEntry> _japanese = [
    // Lesson 1: Greetings
    _WordEntry(1, 'こんにちは (Konnichiwa)', 'Hello', 'こんにちは！お元気ですか？', 'Hello! How are you?'),
    _WordEntry(1, 'おはようございます (Ohayō)', 'Good morning', 'おはようございます。', 'Good morning.'),
    _WordEntry(1, 'こんばんは (Konbanwa)', 'Good evening', 'こんばんは！', 'Good evening!'),
    _WordEntry(1, 'さようなら (Sayōnara)', 'Goodbye', 'さようなら、また明日。', 'Goodbye, see you tomorrow.'),
    _WordEntry(1, 'ありがとう (Arigatō)', 'Thank you', 'ありがとうございます。', 'Thank you very much.'),
    _WordEntry(1, 'すみません (Sumimasen)', 'Excuse me / Sorry', 'すみません、駅はどこですか？', 'Excuse me, where is the station?'),
    _WordEntry(1, 'おねがいします (Onegaishimasu)', 'Please', 'お水をお願いします。', 'Water, please.'),
    _WordEntry(1, 'はい (Hai)', 'Yes', 'はい、わかりました。', 'Yes, I understand.'),
    _WordEntry(1, 'いいえ (Iie)', 'No', 'いいえ、大丈夫です。', 'No, it is okay.'),
    _WordEntry(1, 'おやすみ (Oyasumi)', 'Good night', 'おやすみなさい。', 'Good night.'),
    // Lesson 2: Introductions
    _WordEntry(2, 'わたし (Watashi)', 'I / Me', 'わたしは学生です。', 'I am a student.'),
    _WordEntry(2, 'なまえ (Namae)', 'Name', 'お名前は何ですか？', 'What is your name?'),
    _WordEntry(2, 'はじめまして (Hajimemashite)', 'Nice to meet you', 'はじめまして、よろしくお願いします。', 'Nice to meet you.'),
    _WordEntry(2, 'ともだち (Tomodachi)', 'Friend', '彼はわたしの友達です。', 'He is my friend.'),
    _WordEntry(2, 'がくせい (Gakusei)', 'Student', '日本語の学生です。', 'I am a Japanese student.'),
    _WordEntry(2, 'せんせい (Sensei)', 'Teacher', '先生はとても親切です。', 'The teacher is very kind.'),
    _WordEntry(2, 'にほん (Nihon)', 'Japan', '日本に行きたいです。', 'I want to go to Japan.'),
    // Lesson 3: Numbers
    _WordEntry(3, 'いち (Ichi)', 'One', 'りんごをひとつください。', 'One apple, please.'),
    _WordEntry(3, 'に (Ni)', 'Two', '二時にお会いしましょう。', 'Let us meet at two o\'clock.'),
    _WordEntry(3, 'さん (San)', 'Three', '本が三冊あります。', 'There are three books.'),
    _WordEntry(3, 'よん (Yon)', 'Four', '四季があります。', 'There are four seasons.'),
    _WordEntry(3, 'ご (Go)', 'Five', '五分待ってください。', 'Please wait five minutes.'),
    _WordEntry(3, 'じゅう (Jū)', 'Ten', '十まで数えます。', 'I count to ten.'),
    // Lesson 4: Food
    _WordEntry(4, 'みず (Mizu)', 'Water', '冷たいお水をください。', 'Cold water, please.'),
    _WordEntry(4, 'ごはん (Gohan)', 'Rice / Meal', '朝ごはんを食べます。', 'I eat breakfast.'),
    _WordEntry(4, 'おちゃ (Ocha)', 'Green tea', '温かいお茶が好きです。', 'I like warm green tea.'),
    _WordEntry(4, 'すし (Sushi)', 'Sushi', '日本のすしはおいしいです。', 'Japanese sushi is delicious.'),
    _WordEntry(4, 'りんご (Ringo)', 'Apple', '赤いりんごを買いました。', 'I bought a red apple.'),
    _WordEntry(4, 'おいしい (Oishii)', 'Delicious', 'この料理はおいしいです！', 'This dish is delicious!'),
    // Lesson 5: Family
    _WordEntry(5, 'おかあさん (Okāsan)', 'Mother', 'お母さんは優しいです。', 'My mother is kind.'),
    _WordEntry(5, 'おとうさん (Otōsan)', 'Father', 'お父さんは会社員です。', 'My father is an office worker.'),
    _WordEntry(5, 'かぞく (Kazoku)', 'Family', '家族が大好きです。', 'I love my family.'),
    // Lessons 6–15
    _WordEntry(6, 'えき (Eki)', 'Train station', '駅はどこですか？', 'Where is the train station?'),
    _WordEntry(6, 'きっぷ (Kippu)', 'Ticket', '電車の切符を買います。', 'I will buy a train ticket.'),
    _WordEntry(7, 'いくら (Ikura)', 'How much', 'これはいくらですか？', 'How much is this?'),
    _WordEntry(8, 'あさ (Asa)', 'Morning', '毎朝七時に起きます。', 'I wake up at 7 every morning.'),
    _WordEntry(9, 'てんき (Tenki)', 'Weather', '今日はいい天気です。', 'Today is nice weather.'),
    _WordEntry(10, 'いえ (Ie)', 'House / Home', 'わたしの家は静かです。', 'My house is quiet.'),
    _WordEntry(11, 'しごと (Shigoto)', 'Work / Job', '仕事は楽しいです。', 'My work is enjoyable.'),
    _WordEntry(12, 'げんき (Genki)', 'Healthy / Energetic', 'はい、元気です！', 'Yes, I am doing well!'),
    _WordEntry(13, 'でんわ (Denwa)', 'Phone', '電話をかけます。', 'I will make a phone call.'),
    _WordEntry(14, 'おんがく (Ongaku)', 'Music', '音楽を聴くのが好きです。', 'I like listening to music.'),
    _WordEntry(15, 'たすけて (Tasukete)', 'Help!', '助けてください！', 'Please help me!'),
  ];

  static const List<_WordEntry> _german = [
    // Lesson 1: Greetings
    _WordEntry(1, 'Hallo', 'Hello', 'Hallo! Wie geht es dir?', 'Hello! How are you?'),
    _WordEntry(1, 'Guten Morgen', 'Good morning', 'Guten Morgen zusammen!', 'Good morning everyone!'),
    _WordEntry(1, 'Guten Tag', 'Good day', 'Guten Tag, mein Herr.', 'Good day, sir.'),
    _WordEntry(1, 'Guten Abend', 'Good evening', 'Guten Abend und willkommen!', 'Good evening and welcome!'),
    _WordEntry(1, 'Auf Wiedersehen', 'Goodbye', 'Auf Wiedersehen, bis morgen!', 'Goodbye, see you tomorrow!'),
    _WordEntry(1, 'Tschüss', 'Bye (informal)', 'Tschüss, bis später!', 'Bye, see you later!'),
    _WordEntry(1, 'Bitte', 'Please / You\'re welcome', 'Einen Kaffee, bitte.', 'A coffee, please.'),
    _WordEntry(1, 'Danke', 'Thank you', 'Vielen Dank für deine Hilfe!', 'Thank you very much for your help!'),
    _WordEntry(1, 'Ja', 'Yes', 'Ja, ich verstehe.', 'Yes, I understand.'),
    _WordEntry(1, 'Nein', 'No', 'Nein, danke.', 'No, thank you.'),
    _WordEntry(1, 'Entschuldigung', 'Excuse me / Sorry', 'Entschuldigung, wo ist der Bahnhof?', 'Excuse me, where is the station?'),
    // Lesson 2: Introductions
    _WordEntry(2, 'Ich heiße', 'My name is', 'Ich heiße Lukas.', 'My name is Lukas.'),
    _WordEntry(2, 'Wie heißt du?', 'What is your name?', 'Hallo, wie heißt du?', 'Hello, what is your name?'),
    _WordEntry(2, 'Freund', 'Friend', 'Er ist mein bester Freund.', 'He is my best friend.'),
    _WordEntry(2, 'Student', 'Student', 'Ich bin Sprachstudent.', 'I am a language student.'),
    _WordEntry(2, 'Lehrer', 'Teacher', 'Unser Lehrer ist geduldig.', 'Our teacher is patient.'),
    _WordEntry(2, 'Land', 'Country', 'Aus welchem Land kommst du?', 'Which country are you from?'),
    _WordEntry(2, 'Stadt', 'City', 'Berlin ist eine große Stadt.', 'Berlin is a big city.'),
    // Lesson 3: Numbers
    _WordEntry(3, 'Eins', 'One', 'Ich habe ein Buch.', 'I have one book.'),
    _WordEntry(3, 'Zwei', 'Two', 'Zwei Fahrkarten, bitte.', 'Two tickets, please.'),
    _WordEntry(3, 'Drei', 'Three', 'Drei Äpfel sind rot.', 'Three apples are red.'),
    _WordEntry(3, 'Vier', 'Four', 'Es ist vier Uhr.', 'It is four o\'clock.'),
    _WordEntry(3, 'Fünf', 'Five', 'Fünf Minuten bitte.', 'Five minutes, please.'),
    _WordEntry(3, 'Zehn', 'Ten', 'Ich zähle bis zehn.', 'I count to ten.'),
    // Lesson 4: Food
    _WordEntry(4, 'Wasser', 'Water', 'Ein Glas Wasser, bitte.', 'A glass of water, please.'),
    _WordEntry(4, 'Brot', 'Bread', 'Deutsches Brot ist sehr lecker.', 'German bread is very tasty.'),
    _WordEntry(4, 'Kaffee', 'Coffee', 'Ich trinke morgens Kaffee.', 'I drink coffee in the morning.'),
    _WordEntry(4, 'Apfel', 'Apple', 'Ein frischer Apfel.', 'A fresh apple.'),
    _WordEntry(4, 'Käse', 'Cheese', 'Ich esse gern Käse.', 'I like eating cheese.'),
    _WordEntry(4, 'Lecker', 'Delicious', 'Das Essen ist lecker!', 'The food is delicious!'),
    // Lesson 5: Family
    _WordEntry(5, 'Mutter', 'Mother', 'Meine Mutter kocht gern.', 'My mother likes to cook.'),
    _WordEntry(5, 'Vater', 'Father', 'Mein Vater liest ein Buch.', 'My father is reading a book.'),
    _WordEntry(5, 'Bruder', 'Brother', 'Mein Bruder wohnt in München.', 'My brother lives in Munich.'),
    _WordEntry(5, 'Schwester', 'Sister', 'Meine Schwester lernt Deutsch.', 'My sister is learning German.'),
    _WordEntry(5, 'Familie', 'Family', 'Meine Familie ist wichtig.', 'My family is important.'),
    // Lessons 6–15
    _WordEntry(6, 'Bahnhof', 'Train station', 'Wo ist der Bahnhof?', 'Where is the train station?'),
    _WordEntry(6, 'Fahrkarte', 'Ticket', 'Hier ist meine Fahrkarte.', 'Here is my ticket.'),
    _WordEntry(7, 'Preis', 'Price', 'Wie hoch ist der Preis?', 'What is the price?'),
    _WordEntry(8, 'Morgen', 'Morning', 'Ich stehe früh am Morgen auf.', 'I get up early in the morning.'),
    _WordEntry(9, 'Sonne', 'Sun', 'Heute scheint die Sonne.', 'The sun is shining today.'),
    _WordEntry(10, 'Haus', 'House', 'Unser Haus hat einen Garten.', 'Our house has a garden.'),
    _WordEntry(11, 'Büro', 'Office', 'Ich arbeite im Büro.', 'I work in the office.'),
    _WordEntry(12, 'Gesundheit', 'Health', 'Sport ist gut für die Gesundheit.', 'Sport is good for health.'),
    _WordEntry(13, 'Computer', 'Computer', 'Ich lerne am Computer.', 'I learn on the computer.'),
    _WordEntry(14, 'Musik', 'Music', 'Ich höre gern Musik.', 'I like listening to music.'),
    _WordEntry(15, 'Hilfe', 'Help', 'Ich brauche Hilfe, bitte!', 'I need help, please!'),
  ];
}
