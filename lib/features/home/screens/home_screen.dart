import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_journal/core/theme/app_theme.dart';
import 'package:travel_journal/core/widgets/primary_button.dart';
import 'package:travel_journal/core/widgets/stat_card.dart';
import 'package:travel_journal/features/home/models/trip.dart';
import 'package:travel_journal/features/home/providers/trip_provider.dart';
import 'package:travel_journal/features/home/widgets/trip_card.dart';
import 'package:travel_journal/features/home/screens/add_edit_trip_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  static const String routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ScrollController _scrollController;
  bool _showFab = false;

  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  
  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TripProvider>().startListeningToTrips();
    });

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  void _scrollListener() {
    if (_scrollController.offset > 200 && !_showFab) {
      setState(() => _showFab = true);
    } else if (_scrollController.offset <= 200 && _showFab) {
      setState(() => _showFab = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToAddTrip() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddEditTripScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: _showFab
          ? FloatingActionButton(
              onPressed: _navigateToAddTrip,
              backgroundColor: AppColors.accentOrange,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,

      body: Consumer<TripProvider>(
        builder: (context, provider, child) {
          final List<Trip> displayTrips = _searchQuery.isEmpty
              ? provider.trips
              : provider.trips.where((trip) {
                  final titleMatch = trip.title.toLowerCase().contains(
                    _searchQuery,
                  );
                  final tagMatch = trip.tags.any(
                    (tag) => tag.toLowerCase().contains(_searchQuery),
                  );
                  return titleMatch || tagMatch;
                }).toList();

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverAppBar(
                floating: true,
                pinned: true,
                flexibleSpace: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryPurpleLight,
                        AppColors.primaryPurpleDark,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
                
                title: _isSearching
                    ? TextField(
                        controller: _searchController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: 'Пошук за назвою або тегом...',
                          hintStyle: TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                        autofocus: true,
                      )
                    : const Text('Мої подорожі'),

                actions: [
                  if (_isSearching)
                    IconButton(
                      icon: const Icon(Icons.close, size: 28),
                      onPressed: () {
                        setState(() {
                          _isSearching = false;
                          _searchQuery = '';
                          _searchController.clear();
                        });
                      },
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.search, size: 28),
                      onPressed: () {
                        setState(() {
                          _isSearching = true;
                        });
                      },
                    ),
                ],
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              label: 'Подорожей',
                              value: provider.trips.length.toString(),
                              color: AppColors.accentYellowLight,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: StatCard(
                              label: 'Фото',
                              value: provider.totalPhotos.toString(),
                              color: AppColors.accentYellowLight,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        text: 'Додати подорож',
                        icon: Icons.add,
                        onPressed: _navigateToAddTrip,
                      ),
                    ],
                  ),
                ),
              ),

              if (provider.isLoading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (displayTrips.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Text(
                      _searchQuery.isEmpty
                          ? 'Поки що немає подорожей'
                          : 'Нічого не знайдено',
                      style: const TextStyle(color: AppColors.secondaryText),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(
                    left: 20,
                    right: 20,
                    bottom: 80,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final Trip trip =
                          displayTrips[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20.0),
                        child: TripCard(trip: trip),
                      );
                    }, childCount: displayTrips.length),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
