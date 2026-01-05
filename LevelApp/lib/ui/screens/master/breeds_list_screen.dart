// lib/ui/screens/master/breeds_list_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/cat_breed_provider.dart';
import '../../../data/models/cat_breed_model.dart';
import '../../widgets/common/shimmer_loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/search_bar_widget.dart';
import '../../widgets/breed/breed_card_widget.dart';
import '../detail/breed_detail_screen.dart';

/// Master screen displaying list of cat breeds
///
/// This is the main screen of the app showing all cat breeds in a grid.
/// Uses Consumer to listen to CatBreedProvider state changes.
/// Enhanced with staggered animations for grid items.
///
/// NO business logic - only displays data from provider and forwards user actions.
class BreedsListScreen extends StatelessWidget {
  const BreedsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        title: const Text('Cat Breeds'),
        actions: [
          // Refresh button with enhanced styling
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              // Trigger provider method - NO direct API call
              context.read<CatBreedProvider>().fetchBreeds();
            },
            tooltip: 'Refresh breeds',
          ),
        ],
      ),
      body: Consumer<CatBreedProvider>(
        builder: (context, provider, child) {
          // Loading state with shimmer effect
          if (provider.isLoading) {
            return const ShimmerLoadingWidget();
          }

          // Error state
          if (provider.hasError) {
            return ErrorDisplayWidget(
              message: provider.errorMessage!,
              onRetry: () {
                // Trigger provider retry method - NO direct API call
                provider.retry();
              },
            );
          }

          // Empty state
          if (!provider.hasBreeds) {
            return const EmptyStateWidget(
              message: 'No cat breeds available',
            );
          }

          // Success state - display search bar and breeds grid
          return Column(
            children: [
              // Search bar with real-time filtering
              AnimatedSearchBar(
                initialQuery: provider.searchQuery,
                onSearchChanged: (query) {
                  // Update search query in provider
                  provider.updateSearchQuery(query);
                },
                onSearchCleared: () {
                  // Clear search in provider
                  provider.clearSearch();
                },
                hintText: 'Search by name, temperament, or origin...',
              ),

              // Search results counter (only shown when searching)
              if (provider.isSearching)
                _buildSearchResultsCounter(context, provider),

              // Breeds grid (filtered)
              Expanded(
                child: _buildBreedGrid(context, provider),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Build search results counter
  Widget _buildSearchResultsCounter(BuildContext context, CatBreedProvider provider) {
    final resultCount = provider.filteredBreeds.length;
    final totalCount = provider.breeds.length;

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 300),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 10 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.orange[50]!,
              Colors.orange[100]!,
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.orange[200]!,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.filter_list_rounded,
              size: 18,
              color: Colors.orange[700],
            ),
            const SizedBox(width: 8),
            Text(
              'Found $resultCount of $totalCount breeds',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.orange[900],
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build grid of breed cards with staggered animations
  Widget _buildBreedGrid(BuildContext context, CatBreedProvider provider) {
    // Use filtered breeds list
    final displayBreeds = provider.filteredBreeds;

    // Show empty state if no results after filtering
    if (displayBreeds.isEmpty && provider.isSearching) {
      return RefreshIndicator(
        onRefresh: () async {
          await provider.fetchBreeds();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No breeds found',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try a different search term',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        // Pull-to-refresh - trigger provider method
        await provider.fetchBreeds();
      },
      color: Theme.of(context).colorScheme.primary,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: displayBreeds.length,
        itemBuilder: (context, index) {
          final breed = displayBreeds[index];
          // Add staggered animation effect (limit to first 10 items for performance)
          final animationDelay = index < 10 ? index * 100 : 0;
          return TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 400 + animationDelay),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 30 * (1 - value)),
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              );
            },
            child: BreedCardWidget(
              breed: breed,
              onTap: () => _navigateToDetail(context, breed, provider),
            ),
          );
        },
      ),
    );
  }

  /// Navigate to breed detail screen
  ///
  /// Selects breed in provider and navigates with Hero animation
  void _navigateToDetail(
    BuildContext context,
    CatBreed breed,
    CatBreedProvider provider,
  ) {
    // Update provider state - business logic in provider
    provider.selectBreed(breed);

    // Navigate to detail screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BreedDetailScreen(breed: breed),
      ),
    );
  }
}
