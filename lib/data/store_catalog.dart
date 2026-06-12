import '../data/hsk_data.dart';
import '../models/book_item.dart';

class StoreCatalog {
  static const coinPackages = [
    CoinPackage(id: 'coins_100', title: '100 xu', coins: 100, priceLabel: '22.000đ'),
    CoinPackage(id: 'coins_500', title: '500 xu', coins: 500, priceLabel: '99.000đ'),
    CoinPackage(id: 'coins_1000', title: '1000 xu', coins: 1000, priceLabel: '179.000đ'),
  ];

  static List<BookItem> get books => [
        BookItem(
          id: 'hsk1',
          title: 'HSK 1 - Cơ bản',
          description: '200 từ vựng HSK 1 chuẩn cho người mới bắt đầu.',
          price: 0,
          level: 'HSK 1',
          words: HskData.levelWords['HSK 1']!,
        ),
        BookItem(
          id: 'hsk2',
          title: 'HSK 2 - Sơ cấp',
          description: 'Mở rộng vốn từ giao tiếp hàng ngày.',
          price: 50,
          level: 'HSK 2',
          words: HskData.levelWords['HSK 2']!,
        ),
        BookItem(
          id: 'hsk3',
          title: 'HSK 3 - Trung cấp',
          description: 'Từ vựng trung cấp cho giao tiếp tự tin hơn.',
          price: 80,
          level: 'HSK 3',
          words: HskData.levelWords['HSK 3']!,
        ),
        BookItem(
          id: 'hsk4',
          title: 'HSK 4 - Nâng cao',
          description: '600 từ vựng HSK 4',
          price: 0,
          level: 'HSK 4',
          words: HskData.levelWords['HSK 4']!,
        ),
        BookItem(
          id: 'comic_daily',
          title: 'Truyện tranh giao tiếp',
          description: 'Học từ qua hội thoại đời sống hàng ngày.',
          price: 120,
          level: 'Truyện',
          words: [
            ...HskData.levelWords['HSK 1']!,
            ...HskData.levelWords['HSK 2']!.take(3),
          ],
        ),
      ];

  static List<StoreItem> get storeItems => [
        for (final book in books.where((b) => !b.isFree))
          StoreItem(
            id: 'store_${book.id}',
            title: book.title,
            description: book.description,
            price: book.price,
            type: 'book',
            bookId: book.id,
          ),
      ];
}
