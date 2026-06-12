import 'hsk1_words_data.dart';
import 'hsk2_words_data.dart';
import 'hsk3_words_data.dart';
import 'hsk4_words_data.dart';
import '../models/vocabulary_word.dart';

class HskData {
  static List<VocabularyWord> get starterWords =>
      hsk1Words200.take(8).map((w) => w.copyWith(source: 'starter')).toList();

  static final Map<String, List<VocabularyWord>> levelWords = {
    'HSK 1': hsk1Words200,
    'HSK 2': hsk2Words145,
    'HSK 3': hsk3Words300,
    'HSK 4': hsk4Words600,
  };

  static List<VocabularyWord> wordsForLevel(String level) {
    return levelWords[level] ?? [];
  }
}
