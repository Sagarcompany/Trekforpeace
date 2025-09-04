import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trekkers/screens/treks_bookings_screen.dart';
import '../providers/treks_provider.dart';
import '../models/trek.dart';

class ManageBookingsScreen extends StatefulWidget {
  const ManageBookingsScreen({super.key});

  @override
  State<ManageBookingsScreen> createState() => _ManageBookingsScreenState();
}

class _ManageBookingsScreenState extends State<ManageBookingsScreen> {
  late Future<void> _treksFuture;

  @override
  void initState() {
    super.initState();
    _treksFuture = Provider.of<TreksProvider>(
      context,
      listen: false,
    ).fetchTreks();
  }

  Future<void> _refreshTreks(BuildContext context) async {
    await Provider.of<TreksProvider>(context, listen: false).fetchTreks();
  }

  @override
  Widget build(BuildContext context) {
    final treksProvider = Provider.of<TreksProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Manage Bookings",
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        elevation: 2,
      ),
      body: FutureBuilder(
        future: _treksFuture,
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (treksProvider.treks.isEmpty) {
            return const Center(
              child: Text(
                "No treks found.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => _refreshTreks(context),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: treksProvider.treks.length,
              itemBuilder: (ctx, i) {
                final Trek trek = treksProvider.treks[i];
                return Card(
                  elevation: 3,
                  shadowColor: Colors.green.withOpacity(0.2),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    title: Text(
                      trek.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade800,
                      ),
                    ),
                    subtitle: Text(
                      trek.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[700],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                      child: const Text(
                        "View Bookings",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => TrekBookingsScreen(trek: trek),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
