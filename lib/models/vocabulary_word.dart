class VocabularyWord {
  final String? id;
  final String chinese;
  final String pinyin;
  final String meaning;
  final String source;
  final String? bookId;
  final DateTime? addedAt;

  const VocabularyWord({
    this.id,
    required this.chinese,
    this.pinyin = '',
    required this.meaning,
    this.source = 'custom',
    this.bookId,
    this.addedAt,
  });

  bool get hasPinyin => pinyin.trim().isNotEmpty;

  /// Alias tương thích quiz cũ.
  String get correctAnswer => meaning;

  Map<String, dynamic> toMap() {
    return {
      'chinese': chinese,
      'pinyin': pinyin,
      'meaning': meaning,
      'source': source,
      if (bookId != null) 'bookId': bookId,
      'addedAt': addedAt ?? DateTime.now(),
    };
  }

  factory VocabularyWord.fromMap(String id, Map<String, dynamic> map) {
    return VocabularyWord(
      id: id,
      chinese: map['chinese'] as String,
      pinyin: map['pinyin'] as String? ?? '',
      meaning: map['meaning'] as String? ?? map['correct_answer'] as String? ?? '',
      source: map['source'] as String? ?? 'custom',
      bookId: map['bookId'] as String?,
      addedAt: _parseDate(map['addedAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  VocabularyWord copyWith({
    String? id,
    String? chinese,
    String? pinyin,
    String? meaning,
    String? source,
    String? bookId,
    DateTime? addedAt,
  }) {
    return VocabularyWord(
      id: id ?? this.id,
      chinese: chinese ?? this.chinese,
      pinyin: pinyin ?? this.pinyin,
      meaning: meaning ?? this.meaning,
      source: source ?? this.source,
      bookId: bookId ?? this.bookId,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}

/// Alias giữ tương thích import cũ trong quiz screens.
typedef QuizQuestion = VocabularyWord;
