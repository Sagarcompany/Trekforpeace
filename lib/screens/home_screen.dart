import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../models/trek.dart';
import '../providers/treks_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/trek_item.dart';
import '../screens/add_trek_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  late Future<void> _treksFuture;
  String? _userRole;
  String _searchQuery = '';
  String _selectedFilter = 'All';
  String _difficulty = "Easy";

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);

    // Fetch treks
    _treksFuture = Provider.of<TreksProvider>(
      context,
      listen: false,
    ).fetchTheTreks();

    // Fetch user role
    if (auth.user != null) {
      auth.fetchUserById(auth.user!.uid).then((data) {
        if (data != null && mounted) {
          setState(() {
            _userRole = data['role'];
          });
        }
      });
    }
  }

  @override
  bool get wantKeepAlive => true; // Keep state alive

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    // final auth = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32), // trekking green
        title: const Text('Explore Treks'),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Find cities',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                filled: true,
                fillColor: Colors.grey.shade900, // dark search box
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.toLowerCase();
                });
              },
            ),
          ),

          // Filter chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildFilterChip('All'),
                _buildFilterChip('Active'),
                _buildFilterChip('Featured'),
                SizedBox(
                  width: 120,
                  child: SizedBox(
                    width: 150, // Increased width to fit text properly
                    child: SizedBox(
                      width: 150,
                      child: DropdownButtonFormField<String>(
                        dropdownColor: Colors.grey.shade900,
                        initialValue: _difficulty,
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.white,
                        ), // ✅ only symbol
                        decoration: InputDecoration(
                          labelStyle: const TextStyle(color: Colors.white70),
                          filled: true,
                          fillColor: Colors.grey.shade900,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                        items: ["Easy", "Moderate", "Hard"]
                            .map(
                              (d) => DropdownMenuItem(
                                value: d,
                                child: Text(
                                  d,
                                  style: const TextStyle(color: Colors.white),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) => setState(() => _difficulty = val!),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Trek list
          Expanded(
            child: FutureBuilder(
              future: _treksFuture,
              builder: (ctx, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  // Show shimmer placeholders
                  return ListView.builder(
                    itemCount: 4,
                    itemBuilder: (ctx, i) => _buildGlassShimmerPlaceholder(),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  );
                } else {
                  return Consumer<TreksProvider>(
                    builder: (ctx, treksProvider, _) {
                      final treks = treksProvider.fetchedTreks.where((t) {
                        final matchesSearch = t.name.toLowerCase().contains(
                          _searchQuery,
                        );
                        final matchesDifficulty =
                            t.difficulty.toLowerCase() ==
                            _difficulty.toLowerCase();

                        switch (_selectedFilter) {
                          case 'Active':
                            return matchesSearch &&
                                t.isActive &&
                                matchesDifficulty;
                          case 'Featured':
                            return matchesSearch &&
                                t.featured &&
                                matchesDifficulty;
                          case 'All':
                          default:
                            return matchesSearch;
                        }
                      }).toList();

                      if (treks.isEmpty) {
                        return const Center(
                          child: Text(
                            'No treks available.',
                            style: TextStyle(color: Colors.white70),
                          ),
                        );
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: treks.length,
                        itemBuilder: (ctx, i) {
                          return ChangeNotifierProvider<FetchedTrek>.value(
                            value: treks[i],
                            child: const TrekItem(),
                          );
                        },
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _userRole == 'admin'
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF2E7D32), // trekking green
              onPressed: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const AddTrekPage()));
              },
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: const Color(0xFF2E7D32), // trekking green
        backgroundColor: Colors.grey.shade800,
        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.green),
        onSelected: (_) {
          setState(() {
            _selectedFilter = label;
          });
        },
      ),
    );
  }

  Widget _buildGlassShimmerPlaceholder() {
    return Card(
      color: Colors.grey.shade900,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade800,
        highlightColor: Colors.grey.shade700,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(height: 200, color: Colors.black.withOpacity(0.2)),
          ),
        ),
      ),
    );
  }
}
