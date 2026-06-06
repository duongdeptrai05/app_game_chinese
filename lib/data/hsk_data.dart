import 'hsk1_words_data.dart';
import '../models/vocabulary_word.dart';

class HskData {
  static List<VocabularyWord> get starterWords =>
      hsk1Words200.take(8).map((w) => w.copyWith(source: 'starter')).toList();

  static final Map<String, List<VocabularyWord>> levelWords = {
    'HSK 1': hsk1Words200,
    'HSK 2': [
      VocabularyWord(chinese: '学校', pinyin: 'Xuéxiào', meaning: 'Trường học', source: 'hsk'),
      VocabularyWord(chinese: '老师', pinyin: 'Lǎoshī', meaning: 'Giáo viên', source: 'hsk'),
      VocabularyWord(chinese: '学生', pinyin: 'Xuéshēng', meaning: 'Học sinh', source: 'hsk'),
      VocabularyWord(chinese: '电脑', pinyin: 'Diànnǎo', meaning: 'Máy tính', source: 'hsk'),
      VocabularyWord(chinese: '天气', pinyin: 'Tiānqì', meaning: 'Thời tiết', source: 'hsk'),
      VocabularyWord(chinese: '喜欢', pinyin: 'Xǐhuan', meaning: 'Thích', source: 'hsk'),
    ],
    'HSK 3': [
      VocabularyWord(chinese: '机场', pinyin: 'Jīchǎng', meaning: 'Sân bay', source: 'hsk'),
      VocabularyWord(chinese: '医院', pinyin: 'Yīyuàn', meaning: 'Bệnh viện', source: 'hsk'),
      VocabularyWord(chinese: '事情', pinyin: 'Shìqing', meaning: 'Việc', source: 'hsk'),
      VocabularyWord(chinese: '应该', pinyin: 'Yīnggāi', meaning: 'Nên', source: 'hsk'),
      VocabularyWord(chinese: '可能', pinyin: 'Kěnéng', meaning: 'Có thể', source: 'hsk'),
      VocabularyWord(chinese: '继续', pinyin: 'Jìxù', meaning: 'Tiếp tục', source: 'hsk'),
    ],
  };

  static List<VocabularyWord> wordsForLevel(String level) {
    return levelWords[level] ?? [];
  }
}
