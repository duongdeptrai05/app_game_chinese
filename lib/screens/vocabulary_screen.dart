import 'package:flutter/material.dart';

import '../data/quiz_data.dart';

class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({super.key});

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  List<QuizQuestion>? vocabulary;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await QuizData.loadMergedQuestions();
    if (!mounted) return;
    setState(() {
      vocabulary = loaded;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final items = vocabulary!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Học từ vựng'),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          return VocabularyFlipCard(question: items[index]);
        },
      ),
    );
  }
}

class VocabularyFlipCard extends StatefulWidget {
  const VocabularyFlipCard({super.key, required this.question});

  final QuizQuestion question;

  @override
  State<VocabularyFlipCard> createState() => _VocabularyFlipCardState();
}

class _VocabularyFlipCardState extends State<VocabularyFlipCard> {
  bool flipped = false;

  void _toggle() {
    setState(() {
      flipped = !flipped;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFFFFF7E6), Color(0xFFFFF1D0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: flipped ? _buildBack(key: const ValueKey('back')) : _buildFront(key: const ValueKey('front')),
        ),
      ),
    );
  }

  Widget _buildFront({required Key key}) {
    return Container(
      key: key,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.question.chinese,
            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (widget.question.hasPinyin) ...[
            const SizedBox(height: 16),
            Text(
              widget.question.pinyin,
              style: const TextStyle(fontSize: 20, color: Colors.black87, fontStyle: FontStyle.italic),
            ),
          ],
          const SizedBox(height: 24),
          const Text('Chạm để xem nghĩa', style: TextStyle(fontSize: 14, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildBack({required Key key}) {
    return Container(
      key: key,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Nghĩa tiếng Việt', style: TextStyle(fontSize: 14, color: Colors.black54)),
          const SizedBox(height: 16),
          Text(
            widget.question.correctAnswer,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          const Text('Chạm để quay lại', style: TextStyle(fontSize: 14, color: Colors.black54)),
        ],
      ),
    );
  }
}

