import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class StatisticsWidget extends StatelessWidget {
  final Map<String, dynamic> stats;
  const StatisticsWidget({required this.stats, super.key});

  @override
  Widget build(BuildContext context) {
    final categories = stats["categories"] as Map<String, dynamic>? ?? {};
    final totalBooks = stats["total_books"] ?? 0;
    final booksRead = stats["books_read"] ?? 0;
    final activeLoans = stats["active_loans"] ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Statistiques", style: Theme.of(context).textTheme.headline6),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _statCard("Total Livres", totalBooks.toString()),
            _statCard("Livres lus", booksRead.toString()),
            _statCard("Prêts actifs", activeLoans.toString()),
          ],
        ),
        const SizedBox(height: 20),
        Text("Répartition par catégorie", style: Theme.of(context).textTheme.subtitle1),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sections: categories.entries.map((e) {
                return PieChartSectionData(
                  value: (e.value as num).toDouble(),
                  title: e.key,
                  radius: 50,
                  titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                );
              }).toList(),
              sectionsSpace: 4,
              centerSpaceRadius: 30,
            ),
          ),
        )
      ],
    );
  }

  Widget _statCard(String label, String value) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 100,
        height: 80,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}