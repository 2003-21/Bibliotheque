// Page de statistiques - Affiche les analytics et graphiques
// Total livres, emprunts, catégories, top livres

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/statistics_provider.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  @override
  void initState() {
    super.initState();
    context.read<StatisticsProvider>().loadAllStatistics();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StatisticsProvider>(
      builder: (context, statsProvider, _) {
        return RefreshIndicator(
          onRefresh: () => statsProvider.loadAllStatistics(),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Voir les quatre KPIs
                  Row(
                    children: [
                      _statCard(
                        "Livres",
                        "${statsProvider.totalBooks}",
                        Icons.library_books,
                      ),
                      _statCard(
                        "Emprunts actifs",
                        "${statsProvider.activeLoans}",
                        Icons.local_shipping,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _statCard(
                        "Retournés",
                        "${statsProvider.returnedLoans}",
                        Icons.check_circle,
                      ),
                      _statCard(
                        "Taux",
                        "${statsProvider.totalBooks > 0 ? ((statsProvider.activeLoans / statsProvider.totalBooks) * 100).toStringAsFixed(1) : 0}%",
                        Icons.percent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Par Statut
                  const Text(
                    "Livres par Statut",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  for (final status in statsProvider.booksByStatus)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(status['status']),
                          Text("${status['count']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Top livres empruntés
                  const Text(
                    "Livres les plus empruntés",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (statsProvider.topBooks.isEmpty)
                    const Text("Aucune donnée")
                  else
                    for (int i = 0; i < statsProvider.topBooks.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                "${i + 1}. ${statsProvider.topBooks[i]['title']}",
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              "${statsProvider.topBooks[i]['loanCount']} emprunts",
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                  const SizedBox(height: 24),

                  // Par catégorie
                  if (statsProvider.categoryStats.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Livres par Catégorie",
                          style:
                              TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        for (final cat in statsProvider.categoryStats)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(cat['category'] ?? "Sans catégorie"),
                                Text("${cat['count']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, size: 32, color: Colors.blue),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
