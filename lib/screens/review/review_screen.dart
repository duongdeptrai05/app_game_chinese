import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../widgets/stats_header.dart';
import '../../widgets/study_chart.dart';
import '../../models/vocabulary_word.dart';
import '../../services/vocabulary_service.dart';
import '../quiz/quiz_hub_screen.dart';
import '../vocabulary/vocabulary_list_screen.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, this.profile});

  final UserProfile? profile;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  Map<String, int> studyLogs = {};
  bool loadingLogs = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return;
    final logs = await AuthService.instance.getStudyLogsLast7Days(uid);
    if (!mounted) return;
    setState(() {
      studyLogs = logs;
      loadingLogs = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, dd/MM/yyyy').format(DateTime.now());

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: const Text('Kiểm tra'),
            centerTitle: true,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Hôm nay — $today', style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 12),
                  StatsHeader(profile: widget.profile),
                  const SizedBox(height: 20),
                  const Text(
                    'Thống kê thời gian học (7 ngày)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (loadingLogs)
                    const SizedBox(height: 160, child: Center(child: CircularProgressIndicator()))
                  else
                    StudyChart(data: studyLogs),
                ],
              ),
            ),
          ),
          StreamBuilder<List<VocabularyWord>>(
            stream: VocabularyService.instance.watchAllWords(),
            builder: (context, snapshot) {
              final words = snapshot.data ?? [];
              final loading = snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData;

              if (loading) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Card(
                      color: Colors.indigo.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Danh sách từ vựng đã học (Chung)',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo.shade900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('${words.length} từ trong kho'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: words.isEmpty
                          ? null
                          : () async {
                              final uid = AuthService.instance.currentUser?.uid;
                              if (uid != null) {
                                await AuthService.instance.recordStudySession(uid);
                                await _loadLogs();
                              }
                              if (context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const QuizHubScreen()),
                                );
                              }
                            },
                      icon: const Icon(Icons.quiz),
                      label: const Text('Bắt đầu kiểm tra'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: words.isEmpty
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => VocabularyListScreen(words: words),
                                ),
                              );
                            },
                      icon: const Icon(Icons.list),
                      label: const Text('Xem danh sách từ vựng'),
                    ),
                    if (words.isEmpty) ...[
                      const SizedBox(height: 32),
                      const Center(
                        child: Text(
                          'Chưa có từ vựng.\nThêm từ hoặc học từ sách để bắt đầu kiểm tra.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
