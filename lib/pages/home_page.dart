// Page d'accueil avec navigation entre les sections
// Navigation par bottomNavigationBar vers livres, emprunts, statistiques

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../providers/loan_provider.dart';
import '../providers/statistics_provider.dart';
import 'books_list_page.dart';
import 'loans_page.dart';
import 'statistics_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    const BooksListPage(),
    const LoansPage(),
    const StatisticsPage(),
  ];

  @override
  void initState() {
    super.initState();
    // Charger les données au démarrage
    context.read<BookProvider>().fetchBooks();
    context.read<LoanProvider>().fetchLoans();
    context.read<StatisticsProvider>().loadAllStatistics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bibliothèque en Ligne"),
        centerTitle: true,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == "logout") {
                context.read<AuthProvider>().logout();
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem(
                value: "profile",
                child: Row(
                  children: [
                    const Icon(Icons.person),
                    const SizedBox(width: 8),
                    Text(
                      context.read<AuthProvider>().user?.username ?? "Utilisateur",
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: "logout",
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text("Déconnexion"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: "Livres",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: "Emprunts",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Stats",
          ),
        ],
      ),
    );
  }
}
