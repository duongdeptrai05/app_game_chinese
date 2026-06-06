import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/hsk_data.dart';
import '../models/vocabulary_word.dart';

enum AddWordResult { added, duplicateChinese, duplicateMeaning }

class VocabularyService {
  VocabularyService._();
  static final VocabularyService instance = VocabularyService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>>? get _collection {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('vocabulary');
  }

  Future<void> seedStarterWordsIfEmpty() async {
    final col = _collection;
    if (col == null) return;
    final existing = await col.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = _db.batch();
    for (final word in HskData.starterWords) {
      final doc = col.doc();
      batch.set(doc, word.toMap());
    }
    await batch.commit();
  }

  Future<List<VocabularyWord>> getAllWords() async {
    final col = _collection;
    if (col == null) return [];
    final snap = await col.orderBy('addedAt', descending: false).get();
    return snap.docs.map((d) => VocabularyWord.fromMap(d.id, d.data())).toList();
  }

  Stream<List<VocabularyWord>> watchAllWords() {
    final col = _collection;
    if (col == null) return Stream.value([]);
    return col.orderBy('addedAt', descending: false).snapshots().map(
          (snap) => snap.docs.map((d) => VocabularyWord.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<AddWordResult> addWord(VocabularyWord word) async {
    final col = _collection;
    if (col == null) return AddWordResult.duplicateChinese;

    final normalizedChinese = word.chinese.trim().toLowerCase();
    final normalizedMeaning = word.meaning.trim().toLowerCase();

    final existing = await col.get();
    for (final doc in existing.docs) {
      final data = doc.data();
      final existingChinese = (data['chinese'] as String? ?? '').trim().toLowerCase();
      final existingMeaning = (data['meaning'] as String? ?? '').trim().toLowerCase();

      if (existingChinese == normalizedChinese) {
        if (existingMeaning == normalizedMeaning) {
          return AddWordResult.duplicateMeaning;
        }
        // Cùng chữ Trung, nghĩa khác → thêm mới (theo sơ đồ Sách)
      }
    }

    await col.add(word.toMap());
    return AddWordResult.added;
  }

  Future<AddWordResult> addWordFromBook(VocabularyWord word, String bookId) async {
    return addWord(word.copyWith(source: 'book', bookId: bookId));
  }

  Future<void> deleteWord(String id) async {
    final col = _collection;
    if (col == null) return;
    await col.doc(id).delete();
  }
}
