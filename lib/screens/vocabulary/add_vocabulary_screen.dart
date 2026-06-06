import 'package:flutter/material.dart';

import '../../models/vocabulary_word.dart';
import '../../services/vocabulary_service.dart';

class AddVocabularyScreen extends StatefulWidget {
  const AddVocabularyScreen({super.key});

  @override
  State<AddVocabularyScreen> createState() => _AddVocabularyScreenState();
}

class _AddVocabularyScreenState extends State<AddVocabularyScreen> {
  final _formKey = GlobalKey<FormState>();
  final chineseController = TextEditingController();
  final pinyinController = TextEditingController();
  final meaningController = TextEditingController();
  bool isSaving = false;

  @override
  void dispose() {
    chineseController.dispose();
    pinyinController.dispose();
    meaningController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isSaving = true);

    final word = VocabularyWord(
      chinese: chineseController.text.trim(),
      pinyin: pinyinController.text.trim(),
      meaning: meaningController.text.trim(),
      source: 'custom',
    );

    final result = await VocabularyService.instance.addWord(word);

    if (!mounted) return;
    setState(() => isSaving = false);

    switch (result) {
      case AddWordResult.added:
        chineseController.clear();
        pinyinController.clear();
        meaningController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã thêm vào danh sách từ vựng đã học')),
        );
      case AddWordResult.duplicateMeaning:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Từ đã tồn tại với cùng nghĩa')),
        );
      case AddWordResult.duplicateChinese:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm thẻ từ vựng'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Thêm từ mới vào danh sách từ vựng đã học (chung)',
                style: TextStyle(fontSize: 15, color: Colors.black54),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: chineseController,
                decoration: const InputDecoration(
                  labelText: 'Từ tiếng Trung *',
                  prefixIcon: Icon(Icons.translate),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Nhập từ tiếng Trung' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: pinyinController,
                decoration: const InputDecoration(
                  labelText: 'Phiên âm (Pinyin)',
                  hintText: 'Không bắt buộc',
                  prefixIcon: Icon(Icons.record_voice_over),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: meaningController,
                decoration: const InputDecoration(
                  labelText: 'Nghĩa tiếng Việt *',
                  prefixIcon: Icon(Icons.check_circle_outline),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Nhập nghĩa tiếng Việt' : null,
              ),
              const SizedBox(height: 12),
              Text(
                'Hệ thống kiểm tra trùng lặp tiếng Trung. Nếu trùng nghĩa sẽ thông báo từ đã tồn tại.',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                child: Text(isSaving ? 'Đang lưu...' : 'Thêm từ vựng'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
