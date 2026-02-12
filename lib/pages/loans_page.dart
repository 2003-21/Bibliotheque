// Page d'emprunts - Liste et gestion des emprunts
// Affiche emprunts actifs, retournés, et en retard

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/loan_provider.dart';
import '../models/loan_model.dart';

class LoansPage extends StatefulWidget {
  const LoansPage({super.key});

  @override
  State<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends State<LoansPage> {
  String _filter = "active";

  @override
  void initState() {
    super.initState();
    context.read<LoanProvider>().fetchActiveLoans();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LoanProvider>(
      builder: (context, loanProvider, _) {
        List<LoanModel> loansToShow;

        if (_filter == "active") {
          loansToShow = loanProvider.activeLoans;
        } else if (_filter == "returned") {
          loansToShow = loanProvider.returnedLoans;
        } else if (_filter == "overdue") {
          loansToShow = loanProvider.overdueLoans;
        } else {
          loansToShow = loanProvider.loans;
        }

        return Scaffold(
          body: Column(
            children: [
              // Filtres
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip("Actifs", "active",
                          "${loanProvider.activeLoans.length}"),
                      _filterChip("Retournés", "returned",
                          "${loanProvider.returnedLoans.length}"),
                      _filterChip("En retard", "overdue",
                          "${loanProvider.overdueLoans.length}"),
                    ],
                  ),
                ),
              ),

              // Liste
              Expanded(
                child: loanProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : loansToShow.isEmpty
                        ? const Center(child: Text("Aucun emprunt"))
                        : ListView.builder(
                            itemCount: loansToShow.length,
                            itemBuilder: (context, index) {
                              final loan = loansToShow[index];
                              return _loanCard(context, loan, loanProvider);
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _filterChip(String label, String value, String count) {
    final isSelected = _filter == value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        label: Text("$label ($count)"),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _filter = value);
        },
      ),
    );
  }

  Widget _loanCard(BuildContext context, LoanModel loan,
      LoanProvider loanProvider) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: loan.isOverdue ? Colors.red[50] : null,
      child: ListTile(
        leadingAndTrailingTextStyle:
            TextStyle(color: Colors.grey[600], fontSize: 12),
        leading: Icon(
          loan.isActive ? Icons.history : Icons.check_circle,
          color: loan.isOverdue ? Colors.red : Colors.green,
        ),
        title: Text("Livre ID: ${loan.bookId}"),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Emprunté: ${loan.borrowedAt.toString().split(' ')[0]}"),
            if (loan.dueDate != null)
              Text(
                "Retour prévu: ${loan.dueDate.toString().split(' ')[0]}",
                style: TextStyle(
                  color: loan.isOverdue ? Colors.red : Colors.grey,
                ),
              ),
            if (loan.returnedAt != null)
              Text("Retourné: ${loan.returnedAt.toString().split(' ')[0]}"),
          ],
        ),
        trailing: loan.isActive
            ? ElevatedButton(
                onPressed: () async {
                  await loanProvider.returnLoan(loan.id);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Livre retourné!")),
                    );
                  }
                },
                child: const Text("Retourner"),
              )
            : null,
      ),
    );
  }
}
