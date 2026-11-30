class AlphabetLetter {
  final String character;
  final String name;
  final String phonetic;
  final String soundTip;
  final String exampleWord;
  final String exampleMeaning;
  final String category;

  const AlphabetLetter({
    required this.character,
    required this.name,
    required this.phonetic,
    required this.soundTip,
    required this.exampleWord,
    required this.exampleMeaning,
    required this.category,
  });
}

class LanguageScriptInfo {
  final String title;
  final String subtitle;
  final List<AlphabetLetter> letters;

  const LanguageScriptInfo({
    required this.title,
    required this.subtitle,
    required this.letters,
  });
}

class AlphabetData {
  AlphabetData._();

  static LanguageScriptInfo forLanguage(String code) {
    return switch (code) {
      'en' => _english,
      'es' => _spanish,
      'fr' => _french,
      'ja' => _japanese,
      'de' => _german,
      _ => _english,
    };
  }

  static const _english = LanguageScriptInfo(
    title: 'English Alphabet (A–Z)',
    subtitle: '26 Latin letters: 5 vowels & 21 consonants to build every word.',
    letters: [
      AlphabetLetter(character: 'A a', name: 'A', phonetic: '/eɪ/ or /æ/', soundTip: 'Like "a" in apple or "ay" in cake', exampleWord: 'Apple', exampleMeaning: 'A sweet red or green fruit', category: 'Vowels'),
      AlphabetLetter(character: 'B b', name: 'Bee', phonetic: '/b/', soundTip: 'Press both lips together and release with voice', exampleWord: 'Book', exampleMeaning: 'Pages bound together to read', category: 'Consonants'),
      AlphabetLetter(character: 'C c', name: 'See', phonetic: '/k/ or /s/', soundTip: 'Hard "k" in cat; soft "s" before e, i, y', exampleWord: 'Cat', exampleMeaning: 'A small domestic feline', category: 'Consonants'),
      AlphabetLetter(character: 'D d', name: 'Dee', phonetic: '/d/', soundTip: 'Tap tongue behind upper front teeth with voice', exampleWord: 'Door', exampleMeaning: 'Entrance to a room', category: 'Consonants'),
      AlphabetLetter(character: 'E e', name: 'E', phonetic: '/iː/ or /ɛ/', soundTip: 'Short "e" in bed; long "ee" in see', exampleWord: 'Egg', exampleMeaning: 'Breakfast food from hens', category: 'Vowels'),
      AlphabetLetter(character: 'F f', name: 'Eff', phonetic: '/f/', soundTip: 'Top teeth gently touch lower lip while blowing air', exampleWord: 'Fish', exampleMeaning: 'Animal that lives in water', category: 'Consonants'),
      AlphabetLetter(character: 'G g', name: 'Jee', phonetic: '/ɡ/ or /dʒ/', soundTip: 'Hard "g" in go; soft "j" in gem', exampleWord: 'Green', exampleMeaning: 'Color of grass', category: 'Consonants'),
      AlphabetLetter(character: 'H h', name: 'Aitch', phonetic: '/h/', soundTip: 'Soft breathy exhale from the throat', exampleWord: 'House', exampleMeaning: 'A building where people live', category: 'Consonants'),
      AlphabetLetter(character: 'I i', name: 'I', phonetic: '/aɪ/ or /ɪ/', soundTip: 'Short "i" in sit; long "eye" in ice', exampleWord: 'Ice', exampleMeaning: 'Frozen water', category: 'Vowels'),
      AlphabetLetter(character: 'J j', name: 'Jay', phonetic: '/dʒ/', soundTip: 'Like "j" in jump', exampleWord: 'Juice', exampleMeaning: 'Drink made from fruit', category: 'Consonants'),
      AlphabetLetter(character: 'K k', name: 'Kay', phonetic: '/k/', soundTip: 'Crisp unvoiced sound from back of tongue', exampleWord: 'Key', exampleMeaning: 'Used to open a lock', category: 'Consonants'),
      AlphabetLetter(character: 'L l', name: 'Ell', phonetic: '/l/', soundTip: 'Tip of tongue touches ridge behind upper teeth', exampleWord: 'Light', exampleMeaning: 'Brightness that lets us see', category: 'Consonants'),
      AlphabetLetter(character: 'M m', name: 'Em', phonetic: '/m/', soundTip: 'Humming sound with lips closed', exampleWord: 'Moon', exampleMeaning: 'Shines in the night sky', category: 'Consonants'),
      AlphabetLetter(character: 'N n', name: 'En', phonetic: '/n/', soundTip: 'Nasal sound with tongue behind upper teeth', exampleWord: 'Name', exampleMeaning: 'What someone is called', category: 'Consonants'),
      AlphabetLetter(character: 'O o', name: 'O', phonetic: '/oʊ/ or /ɒ/', soundTip: 'Round your lips like "o" in open or hot', exampleWord: 'Orange', exampleMeaning: 'Citrus fruit & color', category: 'Vowels'),
      AlphabetLetter(character: 'P p', name: 'Pee', phonetic: '/p/', soundTip: 'Puff of air released from closed lips', exampleWord: 'Pen', exampleMeaning: 'Tool used for writing', category: 'Consonants'),
      AlphabetLetter(character: 'Q q', name: 'Cue', phonetic: '/kw/', soundTip: 'Almost always followed by "u" to make "kw"', exampleWord: 'Queen', exampleMeaning: 'Female ruler', category: 'Consonants'),
      AlphabetLetter(character: 'R r', name: 'Ar', phonetic: '/r/', soundTip: 'Curl tongue slightly back without touching roof', exampleWord: 'Rain', exampleMeaning: 'Water falling from clouds', category: 'Consonants'),
      AlphabetLetter(character: 'S s', name: 'Ess', phonetic: '/s/', soundTip: 'Steady hiss with teeth near each other', exampleWord: 'Sun', exampleMeaning: 'Star at the center of our sky', category: 'Consonants'),
      AlphabetLetter(character: 'T t', name: 'Tee', phonetic: '/t/', soundTip: 'Crisp unvoiced tap behind upper front teeth', exampleWord: 'Tree', exampleMeaning: 'Tall woody plant', category: 'Consonants'),
      AlphabetLetter(character: 'U u', name: 'You', phonetic: '/ʌ/ or /juː/', soundTip: 'Short "uh" in cup; long "yoo" in unit', exampleWord: 'Umbrella', exampleMeaning: 'Keeps you dry in rain', category: 'Vowels'),
      AlphabetLetter(character: 'V v', name: 'Vee', phonetic: '/v/', soundTip: 'Like "f" but with vocal cord vibration', exampleWord: 'Voice', exampleMeaning: 'Sound made when speaking', category: 'Consonants'),
      AlphabetLetter(character: 'W w', name: 'Double-u', phonetic: '/w/', soundTip: 'Round lips tightly then open smoothly', exampleWord: 'Water', exampleMeaning: 'Clear liquid we drink', category: 'Consonants'),
      AlphabetLetter(character: 'X x', name: 'Ex', phonetic: '/ks/', soundTip: 'Sounds like "ks" in box, or "z" at start', exampleWord: 'Box', exampleMeaning: 'Container with flat sides', category: 'Consonants'),
      AlphabetLetter(character: 'Y y', name: 'Why', phonetic: '/j/ or /i/', soundTip: 'Like "y" in yes, or vowel "ee" at word end', exampleWord: 'Yellow', exampleMeaning: 'Color of lemons', category: 'Consonants'),
      AlphabetLetter(character: 'Z z', name: 'Zee', phonetic: '/z/', soundTip: 'Buzzing "s" with vocal cord vibration', exampleWord: 'Zero', exampleMeaning: 'The number 0', category: 'Consonants'),
    ],
  );

  static const _spanish = LanguageScriptInfo(
    title: 'Spanish Alphabet (El Abecedario)',
    subtitle: '27 letters including Ñ, plus key sounds & accented vowels.',
    letters: [
      AlphabetLetter(character: 'A a', name: 'a', phonetic: '/a/', soundTip: 'Always crisp "ah" like in "father"', exampleWord: 'Agua', exampleMeaning: 'Water', category: 'Vowels'),
      AlphabetLetter(character: 'B b', name: 'be', phonetic: '/b/', soundTip: 'Soft lips together; identical in sound to Spanish V', exampleWord: 'Bueno', exampleMeaning: 'Good', category: 'Consonants'),
      AlphabetLetter(character: 'C c', name: 'ce', phonetic: '/k/ or /s/', soundTip: '"k" before a/o/u; "s" (or "th" in Spain) before e/i', exampleWord: 'Casa', exampleMeaning: 'House', category: 'Consonants'),
      AlphabetLetter(character: 'D d', name: 'de', phonetic: '/d/', soundTip: 'Softer than English; tongue touches upper teeth', exampleWord: 'Día', exampleMeaning: 'Day', category: 'Consonants'),
      AlphabetLetter(character: 'E e', name: 'e', phonetic: '/e/', soundTip: 'Clean "eh" like in "met", never glides', exampleWord: 'Elefante', exampleMeaning: 'Elephant', category: 'Vowels'),
      AlphabetLetter(character: 'F f', name: 'efe', phonetic: '/f/', soundTip: 'Same as English "f"', exampleWord: 'Familia', exampleMeaning: 'Family', category: 'Consonants'),
      AlphabetLetter(character: 'G g', name: 'ge', phonetic: '/ɡ/ or /x/', soundTip: 'Hard "g" before a/o/u; breathy "h" before e/i', exampleWord: 'Gracias', exampleMeaning: 'Thank you', category: 'Consonants'),
      AlphabetLetter(character: 'H h', name: 'hache', phonetic: 'silent', soundTip: 'Always SILENT in Spanish!', exampleWord: 'Hola', exampleMeaning: 'Hello (pronounced oh-la)', category: 'Consonants'),
      AlphabetLetter(character: 'I i', name: 'i', phonetic: '/i/', soundTip: 'Like "ee" in "machine"', exampleWord: 'Isla', exampleMeaning: 'Island', category: 'Vowels'),
      AlphabetLetter(character: 'J j', name: 'jota', phonetic: '/x/', soundTip: 'Strong breathy "h" from back of throat', exampleWord: 'Jugo', exampleMeaning: 'Juice', category: 'Consonants'),
      AlphabetLetter(character: 'K k', name: 'ka', phonetic: '/k/', soundTip: 'Used mostly in borrowed words', exampleWord: 'Kilo', exampleMeaning: 'Kilogram', category: 'Consonants'),
      AlphabetLetter(character: 'L l', name: 'ele', phonetic: '/l/', soundTip: 'Light clear "l" at tip of tongue', exampleWord: 'Libro', exampleMeaning: 'Book', category: 'Consonants'),
      AlphabetLetter(character: 'LL ll', name: 'doble ele', phonetic: '/ʝ/', soundTip: 'Double L sounds like "y" in "yes"', exampleWord: 'Llave', exampleMeaning: 'Key', category: 'Special'),
      AlphabetLetter(character: 'M m', name: 'eme', phonetic: '/m/', soundTip: 'Same as English "m"', exampleWord: 'Madre', exampleMeaning: 'Mother', category: 'Consonants'),
      AlphabetLetter(character: 'N n', name: 'ene', phonetic: '/n/', soundTip: 'Same as English "n"', exampleWord: 'Noche', exampleMeaning: 'Night', category: 'Consonants'),
      AlphabetLetter(character: 'Ñ ñ', name: 'eñe', phonetic: '/ɲ/', soundTip: 'Unique Spanish letter: "ny" like in "canyon"', exampleWord: 'Niño', exampleMeaning: 'Child / Boy', category: 'Special'),
      AlphabetLetter(character: 'O o', name: 'o', phonetic: '/o/', soundTip: 'Short, pure rounded "oh"', exampleWord: 'Ojo', exampleMeaning: 'Eye', category: 'Vowels'),
      AlphabetLetter(character: 'P p', name: 'pe', phonetic: '/p/', soundTip: 'Softer than English, less puff of air', exampleWord: 'Pan', exampleMeaning: 'Bread', category: 'Consonants'),
      AlphabetLetter(character: 'Q q', name: 'cu', phonetic: '/k/', soundTip: 'Only appears in "que" / "qui" (silent u) = "keh/kee"', exampleWord: 'Queso', exampleMeaning: 'Cheese', category: 'Consonants'),
      AlphabetLetter(character: 'R r', name: 'ere', phonetic: '/ɾ/', soundTip: 'Single tap of tongue behind teeth', exampleWord: 'Rosa', exampleMeaning: 'Rose', category: 'Consonants'),
      AlphabetLetter(character: 'RR rr', name: 'erre', phonetic: '/r/', soundTip: 'Rolled trilled "r" between vowels', exampleWord: 'Perro', exampleMeaning: 'Dog', category: 'Special'),
      AlphabetLetter(character: 'S s', name: 'ese', phonetic: '/s/', soundTip: 'Always crisp "s", never "z"', exampleWord: 'Sol', exampleMeaning: 'Sun', category: 'Consonants'),
      AlphabetLetter(character: 'T t', name: 'te', phonetic: '/t/', soundTip: 'Tongue touches upper teeth cleanly', exampleWord: 'Té', exampleMeaning: 'Tea', category: 'Consonants'),
      AlphabetLetter(character: 'U u', name: 'u', phonetic: '/u/', soundTip: 'Pure "oo" like in "food"', exampleWord: 'Uno', exampleMeaning: 'One', category: 'Vowels'),
      AlphabetLetter(character: 'V v', name: 'uve', phonetic: '/b/', soundTip: 'Pronounced nearly like "b"', exampleWord: 'Vino', exampleMeaning: 'Wine', category: 'Consonants'),
      AlphabetLetter(character: 'W w', name: 'uve doble', phonetic: '/w/', soundTip: 'Used in foreign loanwords', exampleWord: 'Wifi', exampleMeaning: 'Wi-Fi', category: 'Consonants'),
      AlphabetLetter(character: 'X x', name: 'equis', phonetic: '/ks/', soundTip: 'Usually "ks", or "h" in México', exampleWord: 'Examen', exampleMeaning: 'Exam', category: 'Consonants'),
      AlphabetLetter(character: 'Y y', name: 'ye', phonetic: '/ʝ/ or /i/', soundTip: '"y" in yes; standalone "y" means "and" (ee)', exampleWord: 'Yo', exampleMeaning: 'I', category: 'Consonants'),
      AlphabetLetter(character: 'Z z', name: 'zeta', phonetic: '/s/ or /θ/', soundTip: '"s" in Latin America, "th" in Spain', exampleWord: 'Zapato', exampleMeaning: 'Shoe', category: 'Consonants'),
      AlphabetLetter(character: 'Á É Í Ó Ú', name: 'Tildes', phonetic: 'stressed', soundTip: 'Accent mark shows which syllable carries the stress', exampleWord: 'Café', exampleMeaning: 'Coffee', category: 'Special'),
    ],
  );

  static const _french = LanguageScriptInfo(
    title: 'French Alphabet & Accents',
    subtitle: '26 letters plus accents (é, è, ê, ç) that shape French pronunciation.',
    letters: [
      AlphabetLetter(character: 'A a', name: 'a', phonetic: '/a/', soundTip: 'Open "ah" sound like in "cat/father"', exampleWord: 'Ami', exampleMeaning: 'Friend', category: 'Vowels'),
      AlphabetLetter(character: 'B b', name: 'bé', phonetic: '/b/', soundTip: 'Soft voiced "b"', exampleWord: 'Bonjour', exampleMeaning: 'Hello / Good day', category: 'Consonants'),
      AlphabetLetter(character: 'C c', name: 'cé', phonetic: '/k/ or /s/', soundTip: '"s" before e/i/y; "k" elsewhere', exampleWord: 'Café', exampleMeaning: 'Coffee', category: 'Consonants'),
      AlphabetLetter(character: 'Ç ç', name: 'cédille', phonetic: '/s/', soundTip: 'Cedilla makes C always sound like "s" before a/o/u', exampleWord: 'Garçon', exampleMeaning: 'Boy / Waiter', category: 'Special'),
      AlphabetLetter(character: 'D d', name: 'dé', phonetic: '/d/', soundTip: 'Clean "d", often silent at word endings', exampleWord: 'Demain', exampleMeaning: 'Tomorrow', category: 'Consonants'),
      AlphabetLetter(character: 'E e', name: 'e', phonetic: '/ə/', soundTip: 'Neutral "uh" in open syllables; often silent at end', exampleWord: 'Le', exampleMeaning: 'The (masc.)', category: 'Vowels'),
      AlphabetLetter(character: 'É é', name: 'e aigu', phonetic: '/e/', soundTip: 'Crisp "ay" sound like in "café"', exampleWord: 'École', exampleMeaning: 'School', category: 'Special'),
      AlphabetLetter(character: 'È è / Ê ê', name: 'e grave', phonetic: '/ɛ/', soundTip: 'Open "eh" sound like in "bed"', exampleWord: 'Frère', exampleMeaning: 'Brother', category: 'Special'),
      AlphabetLetter(character: 'F f', name: 'effe', phonetic: '/f/', soundTip: 'Same as English "f"', exampleWord: 'Famille', exampleMeaning: 'Family', category: 'Consonants'),
      AlphabetLetter(character: 'G g', name: 'gé', phonetic: '/ɡ/ or /ʒ/', soundTip: 'Soft "zh" (measure) before e/i; hard "g" elsewhere', exampleWord: 'Gâteau', exampleMeaning: 'Cake', category: 'Consonants'),
      AlphabetLetter(character: 'H h', name: 'ache', phonetic: 'silent', soundTip: 'Always SILENT in French', exampleWord: 'Hôtel', exampleMeaning: 'Hotel', category: 'Consonants'),
      AlphabetLetter(character: 'I i', name: 'i', phonetic: '/i/', soundTip: 'Bright "ee" like in "see"', exampleWord: 'Ici', exampleMeaning: 'Here', category: 'Vowels'),
      AlphabetLetter(character: 'J j', name: 'ji', phonetic: '/ʒ/', soundTip: 'Smooth "zh" sound like "s" in "treasure"', exampleWord: 'Jour', exampleMeaning: 'Day', category: 'Consonants'),
      AlphabetLetter(character: 'K k', name: 'ka', phonetic: '/k/', soundTip: 'Clean "k" sound', exampleWord: 'Kiwi', exampleMeaning: 'Kiwi', category: 'Consonants'),
      AlphabetLetter(character: 'L l', name: 'elle', phonetic: '/l/', soundTip: 'Light "l" near front of mouth', exampleWord: 'Livre', exampleMeaning: 'Book', category: 'Consonants'),
      AlphabetLetter(character: 'M m', name: 'emme', phonetic: '/m/', soundTip: 'Nasalizes preceding vowel when at syllable end', exampleWord: 'Merci', exampleMeaning: 'Thank you', category: 'Consonants'),
      AlphabetLetter(character: 'N n', name: 'enne', phonetic: '/n/', soundTip: 'Creates French nasal vowels (an, in, on, un)', exampleWord: 'Non', exampleMeaning: 'No', category: 'Consonants'),
      AlphabetLetter(character: 'O o', name: 'o', phonetic: '/o/ or /ɔ/', soundTip: 'Rounded "oh" with pursed lips', exampleWord: 'Oui', exampleMeaning: 'Yes', category: 'Vowels'),
      AlphabetLetter(character: 'P p', name: 'pé', phonetic: '/p/', soundTip: 'Crisp "p" without heavy puff of air', exampleWord: 'Pain', exampleMeaning: 'Bread', category: 'Consonants'),
      AlphabetLetter(character: 'Q q', name: 'qu', phonetic: '/k/', soundTip: 'Paired with silent u ("qu" = "k")', exampleWord: 'Quatre', exampleMeaning: 'Four', category: 'Consonants'),
      AlphabetLetter(character: 'R r', name: 'erre', phonetic: '/ʁ/', soundTip: 'Soft French uvular "r" from back of throat', exampleWord: 'Rouge', exampleMeaning: 'Red', category: 'Consonants'),
      AlphabetLetter(character: 'S s', name: 'esse', phonetic: '/s/ or /z/', soundTip: '"z" between two vowels; silent at most word ends', exampleWord: 'Soleil', exampleMeaning: 'Sun', category: 'Consonants'),
      AlphabetLetter(character: 'T t', name: 'té', phonetic: '/t/', soundTip: 'Crisp "t", usually silent at word ends', exampleWord: 'Train', exampleMeaning: 'Train', category: 'Consonants'),
      AlphabetLetter(character: 'U u', name: 'u', phonetic: '/y/', soundTip: 'Say "ee" while rounding your lips tight like "oo"', exampleWord: 'Une', exampleMeaning: 'One / A (fem.)', category: 'Vowels'),
      AlphabetLetter(character: 'V v', name: 'vé', phonetic: '/v/', soundTip: 'Same as English "v"', exampleWord: 'Vin', exampleMeaning: 'Wine', category: 'Consonants'),
      AlphabetLetter(character: 'W w', name: 'double vé', phonetic: '/w/ or /v/', soundTip: 'Used in loanwords', exampleWord: 'Wagon', exampleMeaning: 'Train car', category: 'Consonants'),
      AlphabetLetter(character: 'X x', name: 'ixe', phonetic: '/ks/ or /gz/', soundTip: 'Often silent at word ends (e.g. deux)', exampleWord: 'Taxi', exampleMeaning: 'Taxi', category: 'Consonants'),
      AlphabetLetter(character: 'Y y', name: 'i grec', phonetic: '/i/ or /j/', soundTip: 'Called "Greek i", sounds like "ee" or "y"', exampleWord: 'Yeux', exampleMeaning: 'Eyes', category: 'Vowels'),
      AlphabetLetter(character: 'Z z', name: 'zède', phonetic: '/z/', soundTip: 'Buzzing "z"; silent in "-ez" verb endings', exampleWord: 'Zéro', exampleMeaning: 'Zero', category: 'Consonants'),
    ],
  );

  static const _japanese = LanguageScriptInfo(
    title: 'Japanese Hiragana (ひらがな)',
    subtitle: 'All 46 foundational phonetic characters — the first step in Japanese!',
    letters: [
      // Vowels
      AlphabetLetter(character: 'あ', name: 'a', phonetic: 'ah', soundTip: 'Open "ah" as in "father"', exampleWord: 'あい (ai)', exampleMeaning: 'Love', category: 'Vowels'),
      AlphabetLetter(character: 'い', name: 'i', phonetic: 'ee', soundTip: 'Short "ee" as in "feet"', exampleWord: 'いぬ (inu)', exampleMeaning: 'Dog', category: 'Vowels'),
      AlphabetLetter(character: 'う', name: 'u', phonetic: 'oo', soundTip: 'Relaxed "oo" without puckering lips too much', exampleWord: 'うみ (umi)', exampleMeaning: 'Sea / Ocean', category: 'Vowels'),
      AlphabetLetter(character: 'え', name: 'e', phonetic: 'eh', soundTip: 'Clean "eh" as in "pet"', exampleWord: 'えき (eki)', exampleMeaning: 'Train station', category: 'Vowels'),
      AlphabetLetter(character: 'お', name: 'o', phonetic: 'oh', soundTip: 'Pure "oh" as in "more"', exampleWord: 'おちゃ (ocha)', exampleMeaning: 'Green tea', category: 'Vowels'),
      // K-row
      AlphabetLetter(character: 'か', name: 'ka', phonetic: 'kah', soundTip: 'k + ah', exampleWord: 'かさ (kasa)', exampleMeaning: 'Umbrella', category: 'K / S Rows'),
      AlphabetLetter(character: 'き', name: 'ki', phonetic: 'kee', soundTip: 'k + ee', exampleWord: 'き (ki)', exampleMeaning: 'Tree', category: 'K / S Rows'),
      AlphabetLetter(character: 'く', name: 'ku', phonetic: 'koo', soundTip: 'k + oo', exampleWord: 'くつ (kutsu)', exampleMeaning: 'Shoes', category: 'K / S Rows'),
      AlphabetLetter(character: 'け', name: 'ke', phonetic: 'keh', soundTip: 'k + eh', exampleWord: 'けさ (kesa)', exampleMeaning: 'This morning', category: 'K / S Rows'),
      AlphabetLetter(character: 'こ', name: 'ko', phonetic: 'koh', soundTip: 'k + oh', exampleWord: 'こども (kodomo)', exampleMeaning: 'Child', category: 'K / S Rows'),
      // S-row
      AlphabetLetter(character: 'さ', name: 'sa', phonetic: 'sah', soundTip: 's + ah', exampleWord: 'さかな (sakana)', exampleMeaning: 'Fish', category: 'K / S Rows'),
      AlphabetLetter(character: 'し', name: 'shi', phonetic: 'shee', soundTip: 'Always "shi", never "si"', exampleWord: 'しろ (shiro)', exampleMeaning: 'White', category: 'K / S Rows'),
      AlphabetLetter(character: 'す', name: 'su', phonetic: 'soo', soundTip: 's + oo', exampleWord: 'すし (sushi)', exampleMeaning: 'Sushi', category: 'K / S Rows'),
      AlphabetLetter(character: 'せ', name: 'se', phonetic: 'seh', soundTip: 's + eh', exampleWord: 'せんせい (sensei)', exampleMeaning: 'Teacher', category: 'K / S Rows'),
      AlphabetLetter(character: 'そ', name: 'so', phonetic: 'soh', soundTip: 's + oh', exampleWord: 'そら (sora)', exampleMeaning: 'Sky', category: 'K / S Rows'),
      // T-row
      AlphabetLetter(character: 'た', name: 'ta', phonetic: 'tah', soundTip: 't + ah', exampleWord: 'たべる (taberu)', exampleMeaning: 'To eat', category: 'T / N Rows'),
      AlphabetLetter(character: 'ち', name: 'chi', phonetic: 'chee', soundTip: 'Always "chi" as in "cheese"', exampleWord: 'ちず (chizu)', exampleMeaning: 'Map', category: 'T / N Rows'),
      AlphabetLetter(character: 'つ', name: 'tsu', phonetic: 'tsoo', soundTip: 'Sharp "ts" + oo like "cats"', exampleWord: 'つき (tsuki)', exampleMeaning: 'Moon', category: 'T / N Rows'),
      AlphabetLetter(character: 'て', name: 'te', phonetic: 'teh', soundTip: 't + eh', exampleWord: 'て (te)', exampleMeaning: 'Hand', category: 'T / N Rows'),
      AlphabetLetter(character: 'と', name: 'to', phonetic: 'toh', soundTip: 't + oh', exampleWord: 'ともだち (tomodachi)', exampleMeaning: 'Friend', category: 'T / N Rows'),
      // N-row
      AlphabetLetter(character: 'な', name: 'na', phonetic: 'nah', soundTip: 'n + ah', exampleWord: 'なまえ (namae)', exampleMeaning: 'Name', category: 'T / N Rows'),
      AlphabetLetter(character: 'に', name: 'ni', phonetic: 'nee', soundTip: 'n + ee', exampleWord: 'にほん (nihon)', exampleMeaning: 'Japan', category: 'T / N Rows'),
      AlphabetLetter(character: 'ぬ', name: 'nu', phonetic: 'noo', soundTip: 'n + oo', exampleWord: 'いぬ (inu)', exampleMeaning: 'Dog', category: 'T / N Rows'),
      AlphabetLetter(character: 'ね', name: 'ne', phonetic: 'neh', soundTip: 'n + eh', exampleWord: 'ねこ (neko)', exampleMeaning: 'Cat', category: 'T / N Rows'),
      AlphabetLetter(character: 'の', name: 'no', phonetic: 'noh', soundTip: 'n + oh (also possessive particle)', exampleWord: 'のみもの (nomimono)', exampleMeaning: 'Drink', category: 'T / N Rows'),
      // H-row
      AlphabetLetter(character: 'は', name: 'ha', phonetic: 'hah / wa', soundTip: '"ha" in words; "wa" when used as topic particle', exampleWord: 'はな (hana)', exampleMeaning: 'Flower', category: 'H / M Rows'),
      AlphabetLetter(character: 'ひ', name: 'hi', phonetic: 'hee', soundTip: 'h + ee', exampleWord: 'ひと (hito)', exampleMeaning: 'Person', category: 'H / M Rows'),
      AlphabetLetter(character: 'ふ', name: 'fu', phonetic: 'foo', soundTip: 'Softly blow air between both lips (between h & f)', exampleWord: 'ふゆ (fuyu)', exampleMeaning: 'Winter', category: 'H / M Rows'),
      AlphabetLetter(character: 'へ', name: 'he', phonetic: 'heh / e', soundTip: '"he" in words; "e" as direction particle', exampleWord: 'へや (heya)', exampleMeaning: 'Room', category: 'H / M Rows'),
      AlphabetLetter(character: 'ほ', name: 'ho', phonetic: 'hoh', soundTip: 'h + oh', exampleWord: 'ほん (hon)', exampleMeaning: 'Book', category: 'H / M Rows'),
      // M-row
      AlphabetLetter(character: 'ま', name: 'ma', phonetic: 'mah', soundTip: 'm + ah', exampleWord: 'まち (machi)', exampleMeaning: 'Town', category: 'H / M Rows'),
      AlphabetLetter(character: 'み', name: 'mi', phonetic: 'mee', soundTip: 'm + ee', exampleWord: 'みず (mizu)', exampleMeaning: 'Water', category: 'H / M Rows'),
      AlphabetLetter(character: 'む', name: 'mu', phonetic: 'moo', soundTip: 'm + oo', exampleWord: 'むし (mushi)', exampleMeaning: 'Insect', category: 'H / M Rows'),
      AlphabetLetter(character: 'め', name: 'me', phonetic: 'meh', soundTip: 'm + eh', exampleWord: 'め (me)', exampleMeaning: 'Eye', category: 'H / M Rows'),
      AlphabetLetter(character: 'も', name: 'mo', phonetic: 'moh', soundTip: 'm + oh', exampleWord: 'もり (mori)', exampleMeaning: 'Forest', category: 'H / M Rows'),
      // Y / R / W / N rows
      AlphabetLetter(character: 'や', name: 'ya', phonetic: 'yah', soundTip: 'y + ah', exampleWord: 'やま (yama)', exampleMeaning: 'Mountain', category: 'Y / R / W Rows'),
      AlphabetLetter(character: 'ゆ', name: 'yu', phonetic: 'yoo', soundTip: 'y + oo', exampleWord: 'ゆき (yuki)', exampleMeaning: 'Snow', category: 'Y / R / W Rows'),
      AlphabetLetter(character: 'よ', name: 'yo', phonetic: 'yoh', soundTip: 'y + oh', exampleWord: 'よる (yoru)', exampleMeaning: 'Night', category: 'Y / R / W Rows'),
      AlphabetLetter(character: 'ら', name: 'ra', phonetic: 'rah', soundTip: 'Light tap between English "r" and "l"', exampleWord: 'らいねん (rainen)', exampleMeaning: 'Next year', category: 'Y / R / W Rows'),
      AlphabetLetter(character: 'り', name: 'ri', phonetic: 'ree', soundTip: 'Light tapped r + ee', exampleWord: 'りんご (ringo)', exampleMeaning: 'Apple', category: 'Y / R / W Rows'),
      AlphabetLetter(character: 'る', name: 'ru', phonetic: 'roo', soundTip: 'Light tapped r + oo', exampleWord: 'くるま (kuruma)', exampleMeaning: 'Car', category: 'Y / R / W Rows'),
      AlphabetLetter(character: 'れ', name: 're', phonetic: 'reh', soundTip: 'Light tapped r + eh', exampleWord: 'れきし (rekishi)', exampleMeaning: 'History', category: 'Y / R / W Rows'),
      AlphabetLetter(character: 'ろ', name: 'ro', phonetic: 'roh', soundTip: 'Light tapped r + oh', exampleWord: 'ろく (roku)', exampleMeaning: 'Six', category: 'Y / R / W Rows'),
      AlphabetLetter(character: 'わ', name: 'wa', phonetic: 'wah', soundTip: 'w + ah', exampleWord: 'わたし (watashi)', exampleMeaning: 'I / Me', category: 'Y / R / W Rows'),
      AlphabetLetter(character: 'を', name: 'wo', phonetic: 'oh', soundTip: 'Used only as object particle, pronounced "o"', exampleWord: 'みずをのむ', exampleMeaning: 'Drink water', category: 'Y / R / W Rows'),
      AlphabetLetter(character: 'ん', name: 'n', phonetic: 'n / m', soundTip: 'Standalone nasal consonant ending a syllable', exampleWord: 'にほん (nihon)', exampleMeaning: 'Japan', category: 'Y / R / W Rows'),
    ],
  );

  static const _german = LanguageScriptInfo(
    title: 'German Alphabet (Das Alphabet)',
    subtitle: '26 standard letters plus Ä, Ö, Ü (Umlauts) & ß (Eszett).',
    letters: [
      AlphabetLetter(character: 'A a', name: 'a', phonetic: '/aː/', soundTip: 'Open "ah" as in "father"', exampleWord: 'Apfel', exampleMeaning: 'Apple', category: 'Vowels'),
      AlphabetLetter(character: 'Ä ä', name: 'a-Umlaut', phonetic: '/ɛː/', soundTip: 'Like "e" in "bed" or "a" in "care"', exampleWord: 'Käse', exampleMeaning: 'Cheese', category: 'Special'),
      AlphabetLetter(character: 'B b', name: 'be', phonetic: '/b/ or /p/', soundTip: 'Sounds like "p" at the end of a word', exampleWord: 'Brot', exampleMeaning: 'Bread', category: 'Consonants'),
      AlphabetLetter(character: 'C c', name: 'ce', phonetic: '/ts/ or /k/', soundTip: 'Usually appears in "ch" or "sch"', exampleWord: 'Café', exampleMeaning: 'Café', category: 'Consonants'),
      AlphabetLetter(character: 'D d', name: 'de', phonetic: '/d/ or /t/', soundTip: 'Sounds like "t" at word end (e.g. Hund)', exampleWord: 'Danke', exampleMeaning: 'Thank you', category: 'Consonants'),
      AlphabetLetter(character: 'E e', name: 'e', phonetic: '/eː/ or /ɛ/', soundTip: 'Clean "eh" or "ay" without glide', exampleWord: 'Essen', exampleMeaning: 'Food / To eat', category: 'Vowels'),
      AlphabetLetter(character: 'F f', name: 'ef', phonetic: '/f/', soundTip: 'Same as English "f"', exampleWord: 'Freund', exampleMeaning: 'Friend', category: 'Consonants'),
      AlphabetLetter(character: 'G g', name: 'ge', phonetic: '/ɡ/', soundTip: 'Always hard "g" as in "go"', exampleWord: 'Gut', exampleMeaning: 'Good', category: 'Consonants'),
      AlphabetLetter(character: 'H h', name: 'ha', phonetic: '/h/ or silent', soundTip: 'Breathy at start; silent when lengthening a vowel', exampleWord: 'Haus', exampleMeaning: 'House', category: 'Consonants'),
      AlphabetLetter(character: 'I i', name: 'i', phonetic: '/iː/ or /ɪ/', soundTip: '"ee" in see, or short "i" in sit', exampleWord: 'Ich', exampleMeaning: 'I', category: 'Vowels'),
      AlphabetLetter(character: 'J j', name: 'jot', phonetic: '/j/', soundTip: 'Always sounds like English "y" in "yes"!', exampleWord: 'Ja', exampleMeaning: 'Yes (yah)', category: 'Consonants'),
      AlphabetLetter(character: 'K k', name: 'ka', phonetic: '/k/', soundTip: 'Crisp "k" sound', exampleWord: 'Kaffee', exampleMeaning: 'Coffee', category: 'Consonants'),
      AlphabetLetter(character: 'L l', name: 'el', phonetic: '/l/', soundTip: 'Light front-of-mouth "l"', exampleWord: 'Liebe', exampleMeaning: 'Love', category: 'Consonants'),
      AlphabetLetter(character: 'M m', name: 'em', phonetic: '/m/', soundTip: 'Same as English "m"', exampleWord: 'Milch', exampleMeaning: 'Milk', category: 'Consonants'),
      AlphabetLetter(character: 'N n', name: 'en', phonetic: '/n/', soundTip: 'Same as English "n"', exampleWord: 'Name', exampleMeaning: 'Name', category: 'Consonants'),
      AlphabetLetter(character: 'O o', name: 'o', phonetic: '/oː/', soundTip: 'Pure rounded "oh"', exampleWord: 'Obst', exampleMeaning: 'Fruit', category: 'Vowels'),
      AlphabetLetter(character: 'Ö ö', name: 'o-Umlaut', phonetic: '/øː/', soundTip: 'Say "eh" while rounding lips like "oh"', exampleWord: 'Schön', exampleMeaning: 'Beautiful', category: 'Special'),
      AlphabetLetter(character: 'P p', name: 'pe', phonetic: '/p/', soundTip: 'Same as English "p"', exampleWord: 'Plan', exampleMeaning: 'Plan', category: 'Consonants'),
      AlphabetLetter(character: 'Q q', name: 'qu', phonetic: '/kv/', soundTip: '"qu" is pronounced "kv"', exampleWord: 'Quelle', exampleMeaning: 'Source', category: 'Consonants'),
      AlphabetLetter(character: 'R r', name: 'er', phonetic: '/ʁ/', soundTip: 'Gargled lightly at back of throat', exampleWord: 'Reise', exampleMeaning: 'Trip / Journey', category: 'Consonants'),
      AlphabetLetter(character: 'S s', name: 'es', phonetic: '/z/ or /s/', soundTip: '"z" at start before vowel; "sh" in sp-/st-', exampleWord: 'Sonne', exampleMeaning: 'Sun (zon-neh)', category: 'Consonants'),
      AlphabetLetter(character: 'ß', name: 'Eszett', phonetic: '/s/', soundTip: 'Sharp "ss" after long vowels or diphthongs', exampleWord: 'Straße', exampleMeaning: 'Street', category: 'Special'),
      AlphabetLetter(character: 'T t', name: 'te', phonetic: '/t/', soundTip: 'Crisp "t"', exampleWord: 'Tee', exampleMeaning: 'Tea', category: 'Consonants'),
      AlphabetLetter(character: 'U u', name: 'u', phonetic: '/uː/', soundTip: 'Deep "oo" as in "moon"', exampleWord: 'Uhr', exampleMeaning: 'Clock / Hour', category: 'Vowels'),
      AlphabetLetter(character: 'Ü ü', name: 'u-Umlaut', phonetic: '/yː/', soundTip: 'Say "ee" with tightly rounded lips', exampleWord: 'Tür', exampleMeaning: 'Door', category: 'Special'),
      AlphabetLetter(character: 'V v', name: 'vau', phonetic: '/f/', soundTip: 'Usually sounds like English "f"!', exampleWord: 'Vater', exampleMeaning: 'Father (fah-ter)', category: 'Consonants'),
      AlphabetLetter(character: 'W w', name: 'we', phonetic: '/v/', soundTip: 'Always sounds like English "v"!', exampleWord: 'Wasser', exampleMeaning: 'Water (vah-ser)', category: 'Consonants'),
      AlphabetLetter(character: 'X x', name: 'ix', phonetic: '/ks/', soundTip: 'Sounds like "ks"', exampleWord: 'Taxi', exampleMeaning: 'Taxi', category: 'Consonants'),
      AlphabetLetter(character: 'Y y', name: 'ypsilon', phonetic: '/yː/', soundTip: 'Like German "ü" in loanwords', exampleWord: 'Yoga', exampleMeaning: 'Yoga', category: 'Vowels'),
      AlphabetLetter(character: 'Z z', name: 'zet', phonetic: '/ts/', soundTip: 'Always sharp "ts" as in "cats"!', exampleWord: 'Zwei', exampleMeaning: 'Two (tsvy)', category: 'Consonants'),
    ],
  );
}
