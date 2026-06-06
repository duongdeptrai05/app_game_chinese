import 'package:flutter/material.dart';

import '../../data/store_catalog.dart';
import '../../models/book_item.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/book_service.dart';
import 'book_words_screen.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key, this.profile});

  final UserProfile? profile;

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  Set<String> purchasedIds = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return;
    final ids = await AuthService.instance.getPurchasedBookIds(uid);
    if (!mounted) return;
    setState(() {
      purchasedIds = ids;
      loading = false;
    });
  }

  bool _canAccess(BookItem book) => book.isFree || purchasedIds.contains(book.id);

  @override
  Widget build(BuildContext context) {
    final books = StoreCatalog.books;
    final purchased = books.where((b) => _canAccess(b) && !b.isFree).toList();
    final hskBooks = books.where((b) => b.level.startsWith('HSK')).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sách'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (purchased.isNotEmpty) ...[
                  const Text('Sách / Truyện đã mua', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ...purchased.map((b) => _BookTile(book: b, owned: true, onTap: () => _openBook(b))),
                  const SizedBox(height: 24),
                ],
                const Text('Theo cấp độ HSK', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...hskBooks.map((b) {
                  final owned = _canAccess(b);
                  return _BookTile(
                    book: b,
                    owned: owned,
                    onTap: owned ? () => _openBook(b) : () => _showLocked(b),
                  );
                }),
              ],
            ),
    );
  }

  Future<void> _openBook(BookItem book) async {
    final loaded = await BookService.instance.getBook(book.id) ?? book;
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookWordsScreen(book: loaded)),
    );
  }

  void _showLocked(BookItem book) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Mua "${book.title}" tại Cửa hàng (${book.price} xu)')),
    );
  }
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book, required this.owned, required this.onTap});

  final BookItem book;
  final bool owned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(Icons.menu_book, color: owned ? Colors.green : Colors.grey),
        title: Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${book.words.length} từ • ${book.level}'),
        trailing: owned
            ? const Icon(Icons.chevron_right)
            : Icon(Icons.lock, color: Colors.grey[400]),
        onTap: onTap,
      ),
    );
  }
}
