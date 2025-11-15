import 'package:flutter/material.dart';

class SummaryStatsCard extends StatelessWidget {
  final int ayamMati;
  final double pakanKg;
  final double airL;
  final int vitaminBotol;

  const SummaryStatsCard({
    super.key,
    required this.ayamMati,
    required this.pakanKg,
    required this.airL,
    required this.vitaminBotol,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    Widget item(IconData icon, Color color, String title, String value) {
      return Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: t.labelMedium?.copyWith(color: Colors.black54)),
                const SizedBox(height: 2),
                Text(value,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            item(Icons.warning_amber_rounded, Colors.red, 'Ayam Mati (akumulasi)',
                '$ayamMati ekor'),
            const SizedBox(height: 12),
            item(Icons.local_dining_rounded, Colors.brown, 'Pakan Terpakai (akumulasi)',
                '${pakanKg.toStringAsFixed(1)} kg'),
            const SizedBox(height: 12),
            item(Icons.water_drop, Colors.blue, 'Air Terpakai (akumulasi)',
                '${airL.toStringAsFixed(1)} L'),
            const SizedBox(height: 12),
            item(Icons.medication_liquid, Colors.purple, 'Vitamin Terpakai (akumulasi)',
                '$vitaminBotol botol'),
          ],
        ),
      ),
    );
  }
}