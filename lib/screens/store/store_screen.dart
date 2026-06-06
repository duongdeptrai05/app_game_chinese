import 'package:flutter/material.dart';

import '../../data/store_catalog.dart';
import '../../models/book_item.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, this.profile});

  final UserProfile? profile;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  Set<String> purchasedIds = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadPurchases();
  }

  Future<void> _loadPurchases() async {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return;
    final ids = await AuthService.instance.getPurchasedBookIds(uid);
    if (!mounted) return;
    setState(() {
      purchasedIds = ids;
      loading = false;
    });
  }

  Future<void> _buyBook(String bookId, int price, String title) async {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return;

    if (purchasedIds.contains(bookId)) {
      _showSnack('Bạn đã sở hữu "$title".');
      return;
    }

    final success = await AuthService.instance.purchaseWithCoins(uid, price);
    if (!success) {
      _showSnack('Không đủ xu để mua.');
      return;
    }

    await AuthService.instance.savePurchase(uid, bookId);
    await _loadPurchases();
    _showSnack('Đã mua "$title" thành công!');
  }

  Future<void> _buyCoins(CoinPackage pack) async {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return;
    // Demo: mô phỏng mua xu bằng tiền thật
    await AuthService.instance.addCoins(uid, pack.coins);
    _showSnack('Đã nạp ${pack.coins} xu (${pack.priceLabel})');
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cửa hàng'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _CoinsBanner(coins: widget.profile?.coins ?? 0),
                const SizedBox(height: 24),
                const Text('Nạp xu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...StoreCatalog.coinPackages.map((pack) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.monetization_on, color: Colors.amber),
                        title: Text(pack.title),
                        subtitle: Text(pack.priceLabel),
                        trailing: ElevatedButton(
                          onPressed: () => _buyCoins(pack),
                          child: const Text('Mua'),
                        ),
                      ),
                    )),
                const SizedBox(height: 24),
                const Text('Sách / Truyện', style: TextStyle(fontStyle: FontStyle.normal, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...StoreCatalog.books.where((b) => !b.isFree).map((book) {
                  final owned = purchasedIds.contains(book.id);
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.menu_book, color: Colors.indigo),
                      title: Text(book.title),
                      subtitle: Text('${book.description}\n${book.words.length} từ • ${book.price} xu'),
                      isThreeLine: true,
                      trailing: owned
                          ? const Chip(label: Text('Đã mua'))
                          : ElevatedButton(
                              onPressed: () => _buyBook(book.id, book.price, book.title),
                              child: Text('${book.price} xu'),
                            ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}

class _CoinsBanner extends StatelessWidget {
  const _CoinsBanner({required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.amber.shade600, Colors.orange.shade400]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.account_balance_wallet, color: Colors.white, size: 40),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Số xu hiện có', style: TextStyle(color: Colors.white70)),
              Text('$coins xu', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
