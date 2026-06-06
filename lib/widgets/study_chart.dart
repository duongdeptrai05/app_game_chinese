import 'package:flutter/material.dart';

class StudyChart extends StatelessWidget {
  const StudyChart({super.key, required this.data});

  final Map<String, int> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 160,
        child: Center(child: Text('Chưa có dữ liệu học tập')),
      );
    }

    final maxVal = data.values.fold(1, (a, b) => a > b ? a : b);
    final entries = data.entries.toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 160,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final entry in entries)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('${entry.value}', style: const TextStyle(fontSize: 11)),
                        const SizedBox(height: 4),
                        Container(
                          height: 100 * (entry.value / maxVal),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.indigo.withAlpha(180),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(entry.key.substring(8), style: const TextStyle(fontSize: 10)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
