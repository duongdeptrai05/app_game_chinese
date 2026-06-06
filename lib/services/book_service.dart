import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/hsk1_words_data.dart';
import '../data/store_catalog.dart';
import '../models/book_item.dart';
import '../models/vocabulary_word.dart';

class BookService {
  BookService._();
  static final BookService instance = BookService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Đọc sách từ Firestore; nếu chưa seed thì dùng dữ liệu cục bộ.
  Future<BookItem?> getBook(String bookId) async {
    try {
      final doc = await _db.collection('books').doc(bookId).get();
      if (!doc.exists) return _localBook(bookId);

      final data = doc.data()!;
      final rawWords = data['words'] as List<dynamic>? ?? [];
      final words = rawWords
          .map(
            (w) => VocabularyWord(
              chinese: w['chinese'] as String,
              pinyin: w['pinyin'] as String? ?? '',
              meaning: w['meaning'] as String? ?? '',
              source: w['source'] as String? ?? 'hsk',
            ),
          )
          .toList();

      return BookItem(
        id: bookId,
        title: data['title'] as String? ?? bookId,
        description: data['description'] as String? ?? '',
        price: (data['price'] as num?)?.toInt() ?? 0,
        level: data['level'] as String? ?? '',
        words: words,
      );
    } catch (_) {
      return _localBook(bookId);
    }
  }

  BookItem? _localBook(String bookId) {
    for (final book in StoreCatalog.books) {
      if (book.id == bookId) return book;
    }
    return null;
  }

  /// Danh sách sách cục bộ (metadata); từ vựng HSK1 luôn có 200 từ sẵn.
  List<BookItem> get localBooks => StoreCatalog.books;

  int get hsk1WordCount => hsk1Words200.length;
}
