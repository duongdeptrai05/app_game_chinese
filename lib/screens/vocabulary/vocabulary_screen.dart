import 'package:flutter/material.dart';

import '../../models/vocabulary_word.dart';

class VocabularyFlipCard extends StatefulWidget {
  const VocabularyFlipCard({super.key, required this.question});

  final VocabularyWord question;

  @override
  State<VocabularyFlipCard> createState() => _VocabularyFlipCardState();
}

class _VocabularyFlipCardState extends State<VocabularyFlipCard> {
  bool flipped = false;

  void _toggle() => setState(() => flipped = !flipped);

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
          transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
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
          Text(widget.question.chinese, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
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
          Text(widget.question.meaning, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          const Text('Chạm để quay lại', style: TextStyle(fontSize: 14, color: Colors.black54)),
        ],
      ),
    );
  }
}
