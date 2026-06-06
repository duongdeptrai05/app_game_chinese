import 'dart:math';

import '../models/vocabulary_word.dart';
import '../services/vocabulary_service.dart';

export '../models/vocabulary_word.dart';

class QuizData {
  static const int _optionCount = 4;

  static Future<List<VocabularyWord>> loadMergedQuestions() async {
    return VocabularyService.instance.getAllWords();
  }

  static Future<List<VocabularyWord>> loadMatchingRound({int pairCount = 6}) async {
    final all = await loadMergedQuestions();
    if (all.isEmpty) return [];
    final random = Random();
    final shuffled = List<VocabularyWord>.from(all)..shuffle(random);
    final count = pairCount.clamp(1, shuffled.length);
    return shuffled.take(count).toList();
  }

  static Future<List<VocabularyWord>> loadQuizRound() async {
    final merged = await loadMergedQuestions();
    final shuffled = List<VocabularyWord>.from(merged)..shuffle(Random());
    return shuffled;
  }

  static bool canRunQuiz(List<VocabularyWord> pool) {
    return uniqueVietnameseMeanings(pool).length >= _optionCount;
  }

  static Set<String> uniqueVietnameseMeanings(List<VocabularyWord> pool) {
    return pool.map((q) => q.meaning.trim()).where((m) => m.isNotEmpty).toSet();
  }

  static List<String> generateOptions(VocabularyWord question, List<VocabularyWord> pool) {
    final random = Random();
    final correct = question.meaning.trim();

    final distractors = pool
        .where((q) => q.meaning.trim() != correct)
        .map((q) => q.meaning.trim())
        .toSet()
        .toList()
      ..shuffle(random);

    final wrongCount = _optionCount - 1;
    final selectedWrongs = distractors.take(wrongCount).toList();

    while (selectedWrongs.length < wrongCount && distractors.isNotEmpty) {
      for (final d in distractors) {
        if (selectedWrongs.length >= wrongCount) break;
        if (!selectedWrongs.contains(d)) selectedWrongs.add(d);
      }
      break;
    }

    final options = [correct, ...selectedWrongs];
    options.shuffle(random);
    return options;
  }
}
