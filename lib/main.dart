// Application Flutter - Bibliothèque en ligne
// Point d'entrée avec tous les providers (Auth, Books, Loans, Statistics)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/book_provider.dart';
import 'providers/loan_provider.dart';
import 'providers/statistics_provider.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';

void main() async {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provider d'authentification
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        // Provider des livres
        ChangeNotifierProvider(
          create: (_) => BookProvider(),
        ),
        // Provider des emprunts
        ChangeNotifierProvider(
          create: (_) => LoanProvider(),
        ),
        // Provider des statistiques
        ChangeNotifierProvider(
          create: (_) => StatisticsProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Bibliothèque en Ligne',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          primarySwatch: Colors.blue,
          primaryColor: Colors.blue,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: false,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            selectedItemColor: Colors.blue,
            unselectedItemColor: Colors.grey,
          ),
        ),
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            // Restaurer la session au démarrage
            if (auth.user == null && !auth.isLoading) {
              auth.restoreSession();
            }

            return auth.isLoggedIn ? const HomePage() : const LoginPage();
          },
        ),
      ),
    );
  }
}
