import 'vocabulary_word.dart';

class BookItem {
  final String id;
  final String title;
  final String description;
  final int price;
  final String level;
  final List<VocabularyWord> words;

  const BookItem({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.level,
    required this.words,
  });

  bool get isFree => price == 0;
}

class StoreItem {
  final String id;
  final String title;
  final String description;
  final int price;
  final String type;
  final String? bookId;

  const StoreItem({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.type,
    this.bookId,
  });
}

class CoinPackage {
  final String id;
  final String title;
  final int coins;
  final String priceLabel;

  const CoinPackage({
    required this.id,
    required this.title,
    required this.coins,
    required this.priceLabel,
  });
}
