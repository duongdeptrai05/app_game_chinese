import 'package:flutter/material.dart';

import '../../data/quiz_data.dart';

class ChineseQuizScreen extends StatefulWidget {
  const ChineseQuizScreen({super.key});

  @override
  State<ChineseQuizScreen> createState() => _ChineseQuizScreenState();
}

class _ChineseQuizScreenState extends State<ChineseQuizScreen> {
  List<QuizQuestion> vocabularyPool = [];
  List<QuizQuestion> questions = [];
  List<String> currentOptions = [];
  int currentIndex = 0;
  int score = 0;
  bool answered = false;
  String? selectedAnswer;
  bool? isCorrect;
  bool isLoading = true;
  bool canPlay = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final pool = await QuizData.loadMergedQuestions();
    if (!mounted) return;

    final playable = QuizData.canRunQuiz(pool);
    final round = playable ? await QuizData.loadQuizRound() : <QuizQuestion>[];

    setState(() {
      vocabularyPool = pool;
      questions = round;
      canPlay = playable;
      currentIndex = 0;
      score = 0;
      answered = false;
      selectedAnswer = null;
      isCorrect = null;
      currentOptions = round.isEmpty
          ? []
          : QuizData.generateOptions(round.first, pool);
      isLoading = false;
    });
  }

  void _prepareQuestion(int index) {
    currentOptions = QuizData.generateOptions(questions[index], vocabularyPool);
    answered = false;
    selectedAnswer = null;
    isCorrect = null;
  }

  void _answerQuestion(String answer) {
    if (answered) return;

    setState(() {
      answered = true;
      selectedAnswer = answer;
      isCorrect = answer == questions[currentIndex].correctAnswer;
      if (isCorrect!) {
        score++;
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      if (currentIndex < questions.length - 1) {
        currentIndex++;
        _prepareQuestion(currentIndex);
      } else {
        _showResults();
      }
    });
  }

  void _showResults() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Kết quả bài kiểm tra'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Bạn đã trả lời đúng $score/${questions.length} câu',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                'Tỉ lệ đúng: ${((score / questions.length) * 100).toStringAsFixed(0)}%',
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _resetQuiz();
              },
              child: const Text('Chơi lại'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Quay về'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _resetQuiz() async {
    setState(() => isLoading = true);
    await _loadQuestions();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!canPlay || questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kiểm tra từ vựng'), centerTitle: true),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.info_outline, size: 48, color: Colors.deepOrange),
                const SizedBox(height: 16),
                const Text(
                  'Cần ít nhất 4 từ có nghĩa tiếng Việt khác nhau để làm bài kiểm tra.',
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

    final question = questions[currentIndex];
    final progress = (currentIndex + 1) / questions.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kiểm tra từ vựng'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: progress, minHeight: 10),
            const SizedBox(height: 24),
            Text(
              'Câu ${currentIndex + 1} / ${questions.length}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: Colors.amber[100],
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Text(
                    question.chinese,
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                  ),
                  if (question.hasPinyin) ...[
                    const SizedBox(height: 12),
                    Text(question.pinyin, style: TextStyle(fontSize: 20, color: Colors.grey[700])),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Chọn đáp án đúng', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.separated(
                itemBuilder: (context, index) {
                  final option = currentOptions[index];
                  final isSelected = selectedAnswer == option;
                  final isCorrectOption = option == question.correctAnswer;
                  Color backgroundColor = Colors.white;
                  Color borderColor = Colors.grey.shade300;
                  Color textColor = Colors.black;

                  if (answered) {
                    if (isCorrectOption) {
                      backgroundColor = Colors.green[100]!;
                      borderColor = Colors.green;
                      textColor = Colors.green[900]!;
                    } else if (isSelected && !isCorrect!) {
                      backgroundColor = Colors.red[100]!;
                      borderColor = Colors.red;
                      textColor = Colors.red[900]!;
                    }
                  }

                  return ElevatedButton(
                    onPressed: answered ? null : () => _answerQuestion(option),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: backgroundColor,
                      foregroundColor: textColor,
                      side: BorderSide(color: borderColor, width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(option, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  );
                },
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemCount: currentOptions.length,
              ),
            ),
            if (answered) ...[
              const SizedBox(height: 16),
              Text(
                isCorrect! ? '🎉 Bạn đã chọn đúng!' : '❌ Sai rồi. Đáp án đúng là ${question.correctAnswer}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isCorrect! ? Colors.green[800] : Colors.red[800],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _nextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  currentIndex == questions.length - 1 ? 'Xem kết quả' : 'Câu tiếp theo',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
