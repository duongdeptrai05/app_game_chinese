import 'package:flutter/material.dart';

import '../models/user_profile.dart';

class StatsHeader extends StatelessWidget {
  const StatsHeader({super.key, this.profile});

  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _StatCard(
          icon: Icons.local_fire_department,
          color: Colors.orange,
          label: 'Chuỗi ngày',
          value: '${profile?.streak ?? 0}',
        )),
        const SizedBox(width: 12),
        Expanded(child: _StatCard(
          icon: Icons.military_tech,
          color: Colors.indigo,
          label: 'Cấp độ',
          value: '${profile?.level ?? 1}',
        )),
        const SizedBox(width: 12),
        Expanded(child: _StatCard(
          icon: Icons.monetization_on,
          color: Colors.amber,
          label: 'Xu',
          value: '${profile?.coins ?? 0}',
        )),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}
