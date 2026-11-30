enum LanguageId { en, es, fr, ja, de }

extension LanguageIdExt on LanguageId {
  String get code => name;
}

class ScriptItem {
  final String symbol;
  final String name;
  final String ipa;
  final String articulationTip;
  final String exampleWord;
  final String exampleMeaning;
  final String category;

  const ScriptItem({
    required this.symbol,
    required this.name,
    required this.ipa,
    required this.articulationTip,
    required this.exampleWord,
    required this.exampleMeaning,
    required this.category,
  });
}

class GrammarNote {
  final String title;
  final String summary;
  final String englishComparison;
  final List<(String pattern, String meaning)> examples;

  const GrammarNote({
    required this.title,
    required this.summary,
    required this.englishComparison,
    required this.examples,
  });
}

class VocabItem {
  final String id;
  final String word;
  final String pronunciation;
  final String translation;
  final String literalNote;
  final String exampleSentence;
  final String examplePronunciation;
  final String exampleTranslation;
  final String emoji;
  final String mnemonic;

  const VocabItem({
    required this.id,
    required this.word,
    required this.pronunciation,
    required this.translation,
    required this.literalNote,
    required this.exampleSentence,
    this.examplePronunciation = '',
    required this.exampleTranslation,
    this.emoji = '📘',
    this.mnemonic = '',
  });
}

class LearningUnit {
  final int index;
  final String title;
  final String subtitle;
  final String cefr;
  final GrammarNote grammar;
  final List<VocabItem> items;

  const LearningUnit({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.cefr,
    required this.grammar,
    required this.items,
  });
}

class ScenarioChoice {
  final String text;
  final String pronunciation;
  final String translation;
  final String register; // e.g. 'Polite', 'Casual', 'Unnatural'
  final bool isAppropriate;
  final String coachFeedback;

  const ScenarioChoice({
    required this.text,
    required this.pronunciation,
    required this.translation,
    required this.register,
    required this.isAppropriate,
    required this.coachFeedback,
  });
}

class ScenarioStep {
  final String speakerLine;
  final String speakerPronunciation;
  final String speakerTranslation;
  final String culturalNote;
  final List<ScenarioChoice> choices;

  const ScenarioStep({
    required this.speakerLine,
    required this.speakerPronunciation,
    required this.speakerTranslation,
    required this.culturalNote,
    required this.choices,
  });
}

class ConversationScenario {
  final String id;
  final String title;
  final String setting;
  final String emoji;
  final List<ScenarioStep> steps;

  const ConversationScenario({
    required this.id,
    required this.title,
    required this.setting,
    required this.emoji,
    required this.steps,
  });
}

class LanguageCourse {
  final String code;
  final String name;
  final String nativeName;
  final String flag;
  final String globalRank;
  final String scriptTitle;
  final String scriptSubtitle;
  final List<ScriptItem> scriptItems;
  final List<LearningUnit> units;
  final List<ConversationScenario> scenarios;

  const LanguageCourse({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flag,
    required this.globalRank,
    required this.scriptTitle,
    required this.scriptSubtitle,
    required this.scriptItems,
    required this.units,
    required this.scenarios,
  });
}
