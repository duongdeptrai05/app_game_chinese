import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/quiz_data.dart';

class ChineseMatchingQuizScreen extends StatefulWidget {
  const ChineseMatchingQuizScreen({super.key});

  @override
  State<ChineseMatchingQuizScreen> createState() => _ChineseMatchingQuizScreenState();
}

class _ChineseMatchingQuizScreenState extends State<ChineseMatchingQuizScreen> {
  static const int _pairCount = 6;
  static const int _timeLimitSeconds = 90;
  static const double _matchTileHeight = 76;

  List<QuizQuestion> roundQuestions = [];
  List<_MatchCard> chineseCards = [];
  List<_MatchCard> vietnameseCards = [];
  int? selectedChineseIndex;
  int? selectedVietnameseIndex;
  int matchedPairs = 0;
  int secondsLeft = _timeLimitSeconds;
  bool isLoading = true;
  bool gameOver = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _startRound() async {
    _timer?.cancel();
    final pairs = await QuizData.loadMatchingRound(pairCount: _pairCount);
    if (!mounted) return;

    if (pairs.length < 2) {
      setState(() {
        roundQuestions = pairs;
        isLoading = false;
      });
      return;
    }

    final chinese = <_MatchCard>[];
    final vietnamese = <_MatchCard>[];
    for (var i = 0; i < pairs.length; i++) {
      chinese.add(_MatchCard(pairId: i, label: pairs[i].chinese, sublabel: pairs[i].pinyin, isChinese: true));
      vietnamese.add(_MatchCard(pairId: i, label: pairs[i].correctAnswer, isChinese: false));
    }
    chinese.shuffle();
    vietnamese.shuffle();

    setState(() {
      roundQuestions = pairs;
      chineseCards = chinese;
      vietnameseCards = vietnamese;
      selectedChineseIndex = null;
      selectedVietnameseIndex = null;
      matchedPairs = 0;
      secondsLeft = _timeLimitSeconds;
      isLoading = false;
      gameOver = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || gameOver) return;
      if (secondsLeft <= 1) {
        _timer?.cancel();
        setState(() {
          secondsLeft = 0;
          gameOver = true;
        });
        _showResultDialog(won: false, timedOut: true);
      } else {
        setState(() => secondsLeft--);
      }
    });
  }

  void _onSelectChinese(int index) {
    if (gameOver || chineseCards[index].matched) return;
    setState(() {
      selectedChineseIndex = index;
      selectedVietnameseIndex = null;
    });
  }

  void _onSelectVietnamese(int index) {
    if (gameOver || vietnameseCards[index].matched) return;
    final chineseIdx = selectedChineseIndex;
    if (chineseIdx == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chọn từ tiếng Trung trước'), duration: Duration(seconds: 1)),
      );
      return;
    }

    final chineseCard = chineseCards[chineseIdx];
    final vietCard = vietnameseCards[index];

    if (chineseCard.pairId == vietCard.pairId) {
      setState(() {
        chineseCards[chineseIdx] = chineseCard.copyWith(matched: true);
        vietnameseCards[index] = vietCard.copyWith(matched: true);
        selectedChineseIndex = null;
        selectedVietnameseIndex = null;
        matchedPairs++;
      });

      if (matchedPairs == roundQuestions.length) {
        _timer?.cancel();
        setState(() => gameOver = true);
        _showResultDialog(won: true, timedOut: false);
      }
    } else {
      setState(() {
        selectedVietnameseIndex = index;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted || gameOver) return;
        setState(() {
          selectedChineseIndex = null;
          selectedVietnameseIndex = null;
        });
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không khớp, thử lại!'), duration: Duration(milliseconds: 800)),
      );
    }
  }

  void _showResultDialog({required bool won, required bool timedOut}) {
    final total = roundQuestions.length;
    final elapsed = _timeLimitSeconds - secondsLeft;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: Text(won ? 'Chúc mừng!' : 'Hết giờ!'),
          content: Text(
            won
                ? 'Bạn đã ghép đúng $matchedPairs/$total cặp trong $elapsed giây.'
                : timedOut
                    ? 'Bạn ghép được $matchedPairs/$total cặp. Hãy thử lại!'
                    : 'Cần ít nhất 2 từ để chơi ghép cặp.',
          ),
          actions: [
            if (roundQuestions.length >= 2)
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() => isLoading = true);
                  _startRound();
                },
                child: const Text('Chơi lại'),
              ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                if (mounted) Navigator.pop(context);
              },
              child: const Text('Quay về'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (roundQuestions.length < 2) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ghép từ'), centerTitle: true),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.info_outline, size: 48, color: Colors.teal),
                const SizedBox(height: 16),
                const Text(
                  'Cần ít nhất 2 từ để chơi.\nThêm từ vựng tùy chỉnh hoặc dùng bộ mặc định.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Quay về'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final progress = matchedPairs / roundQuestions.length;
    final timerColor = secondsLeft <= 15 ? Colors.red : Colors.teal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ghép từ'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Đã ghép: $matchedPairs/${roundQuestions.length}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: timerColor.withAlpha(40),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: timerColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer, size: 18, color: timerColor),
                      const SizedBox(width: 6),
                      Text(
                        '${secondsLeft}s',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: timerColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: progress, minHeight: 8, color: Colors.teal),
            const SizedBox(height: 8),
            Text(
              'Chọn chữ Trung, rồi chọn nghĩa tiếng Việt tương ứng',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildColumn('Tiếng Trung', chineseCards, true)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildColumn('Tiếng Việt', vietnameseCards, false)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColumn(String title, List<_MatchCard> cards, bool isChinese) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            itemCount: cards.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _buildMatchTile(
              context,
              card: cards[index],
              isChinese: isChinese,
              index: index,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMatchTile(
    BuildContext context, {
    required _MatchCard card,
    required bool isChinese,
    required int index,
  }) {
    final isSelected = isChinese ? selectedChineseIndex == index : selectedVietnameseIndex == index;
    final scheme = Theme.of(context).colorScheme;
    Color bg = scheme.surfaceContainerHighest;
    Color border = scheme.outline.withAlpha(128);
    if (card.matched) {
      bg = Colors.green.withAlpha(60);
      border = Colors.green;
    } else if (isSelected) {
      bg = Colors.teal.withAlpha(60);
      border = Colors.teal;
    }

    return SizedBox(
      height: _matchTileHeight,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: card.matched || gameOver ? null : () => isChinese ? _onSelectChinese(index) : _onSelectVietnamese(index),
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    card.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: scheme.onSurface,
                      decoration: card.matched ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    card.sublabel ?? '',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.2,
                      color: card.sublabel != null ? scheme.onSurface.withAlpha(180) : Colors.transparent,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchCard {
  const _MatchCard({
    required this.pairId,
    required this.label,
    this.sublabel,
    required this.isChinese,
    this.matched = false,
  });

  final int pairId;
  final String label;
  final String? sublabel;
  final bool isChinese;
  final bool matched;

  _MatchCard copyWith({bool? matched}) {
    return _MatchCard(
      pairId: pairId,
      label: label,
      sublabel: sublabel,
      isChinese: isChinese,
      matched: matched ?? this.matched,
    );
  }
}

