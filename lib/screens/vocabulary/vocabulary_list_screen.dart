import 'package:flutter/material.dart';

import '../../models/vocabulary_word.dart';
import 'vocabulary_screen.dart';

class VocabularyListScreen extends StatelessWidget {
  const VocabularyListScreen({super.key, required this.words});

  final List<VocabularyWord> words;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Từ vựng đã học'),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: words.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) => VocabularyFlipCard(question: words[index]),
      ),
    );
  }
}
