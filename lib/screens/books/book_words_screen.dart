import 'package:flutter/material.dart';

import '../../models/book_item.dart';
import '../../models/vocabulary_word.dart';
import '../../services/vocabulary_service.dart';

class BookWordsScreen extends StatelessWidget {
  const BookWordsScreen({super.key, required this.book});

  final BookItem book;

  Future<void> _addWord(BuildContext context, VocabularyWord word) async {
    final result = await VocabularyService.instance.addWordFromBook(word, book.id);
    if (!context.mounted) return;

    final message = switch (result) {
      AddWordResult.added => 'Đã thêm "${word.chinese}" vào danh sách chung',
      AddWordResult.duplicateMeaning => 'Từ "${word.chinese}" đã tồn tại với cùng nghĩa',
      AddWordResult.duplicateChinese => 'Đã thêm nghĩa mới cho "${word.chinese}"',
    };

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addAll(BuildContext context) async {
    var added = 0;
    var skipped = 0;
    for (final word in book.words) {
      final result = await VocabularyService.instance.addWordFromBook(word, book.id);
      if (result == AddWordResult.added || result == AddWordResult.duplicateChinese) {
        added++;
      } else {
        skipped++;
      }
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã thêm $added từ, bỏ qua $skipped từ trùng nghĩa')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => _addAll(context),
            child: const Text('Thêm tất cả', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: book.words.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final word = book.words[index];
          return Card(
            child: ListTile(
              title: Text(word.chinese, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              subtitle: Text(
                word.hasPinyin ? '${word.pinyin} → ${word.meaning}' : word.meaning,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.add_circle_outline, color: Colors.indigo),
                onPressed: () => _addWord(context, word),
              ),
            ),
          );
        },
      ),
    );
  }
}
