// lib/providers/cat_breed_provider.dart

import 'package:flutter/foundation.dart';
import '../data/models/cat_breed_model.dart';
import '../data/services/api_service.dart';
import '../core/exceptions/api_exception.dart';
import '../core/constants/api_constants.dart';

/// Provider for managing cat breed data and state
///
/// This is the ViewModel in MVVM - contains ALL business logic.
/// NO business logic should exist in UI widgets.
///
/// Responsibilities:
/// - Fetch cat breeds from API
/// - Manage loading/error/success states
/// - Handle user actions (selection, search)
/// - Notify UI of state changes
class CatBreedProvider extends ChangeNotifier {
  final ApiService _apiService;

  // Private state - only accessible through getters
  List<CatBreed> _breeds = [];
  List<CatBreed> _filteredBreeds = [];
  bool _isLoading = false;
  String? _errorMessage;
  CatBreed? _selectedBreed;
  String _searchQuery = '';

  // Public getters - provide read-only access to state
  /// List of all fetched cat breeds (original, unfiltered)
  List<CatBreed> get breeds => _breeds;

  /// List of filtered breeds based on search query
  List<CatBreed> get filteredBreeds => _searchQuery.isEmpty ? _breeds : _filteredBreeds;

  /// Current search query
  String get searchQuery => _searchQuery;

  /// Whether search is active (query is not empty)
  bool get isSearching => _searchQuery.isNotEmpty;

  /// Whether data is currently being loaded
  bool get isLoading => _isLoading;

  /// Current error message (null if no error)
  String? get errorMessage => _errorMessage;

  /// Whether an error has occurred
  bool get hasError => _errorMessage != null;

  /// Currently selected breed (for navigation/detail view)
  CatBreed? get selectedBreed => _selectedBreed;

  /// Whether we have successfully loaded breeds
  bool get hasBreeds => _breeds.isNotEmpty;

  /// Whether filtered results have any breeds
  bool get hasFilteredBreeds => filteredBreeds.isNotEmpty;

  CatBreedProvider(this._apiService);

  /// Fetch all cat breeds from The Cat API
  ///
  /// This method handles all states:
  /// 1. Sets loading to true
  /// 2. Clears previous errors
  /// 3. Fetches data from API
  /// 4. Updates breeds list on success
  /// 5. Sets error message on failure
  /// 6. Always sets loading to false when done
  ///
  /// Notifies listeners after each state change
  Future<void> fetchBreeds() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _breeds = await _apiService.getList<CatBreed>(
        endpoint: ApiConstants.breedsEndpoint,
        fromJson: CatBreed.fromJson,
      );
      // Apply current search filter to new data
      _applySearchFilter();
      _isLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _errorMessage = 'Failed to load breeds: ${e.message}';
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update search query and filter breeds
  ///
  /// [query] - Search query string
  /// Filters breeds by name, temperament, and origin in real-time
  void updateSearchQuery(String query) {
    _searchQuery = query;
    _applySearchFilter();
    notifyListeners();
  }

  /// Clear search query and show all breeds
  void clearSearch() {
    _searchQuery = '';
    _filteredBreeds = [];
    notifyListeners();
  }

  /// Apply search filter to breeds list
  ///
  /// Internal method to update _filteredBreeds based on _searchQuery
  void _applySearchFilter() {
    if (_searchQuery.isEmpty) {
      _filteredBreeds = [];
      return;
    }

    final lowerQuery = _searchQuery.toLowerCase();
    _filteredBreeds = _breeds.where((breed) {
      return breed.name.toLowerCase().contains(lowerQuery) ||
          breed.temperament.toLowerCase().contains(lowerQuery) ||
          (breed.origin?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  /// Select a breed (for navigation to detail screen)
  ///
  /// [breed] - The breed to select
  void selectBreed(CatBreed breed) {
    _selectedBreed = breed;
    notifyListeners();
  }

  /// Clear the currently selected breed
  void clearSelection() {
    _selectedBreed = null;
    notifyListeners();
  }

  /// Clear error message
  ///
  /// Useful for dismissing error dialogs/messages
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Search/filter breeds by name or temperament
  ///
  /// [query] - Search query string
  /// Returns filtered list of breeds matching the query
  ///
  /// Note: This does not modify the internal state, just returns filtered results
  List<CatBreed> searchBreeds(String query) {
    if (query.isEmpty) return _breeds;

    final lowerQuery = query.toLowerCase();
    return _breeds.where((breed) {
      return breed.name.toLowerCase().contains(lowerQuery) ||
          breed.temperament.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Get breeds by origin
  ///
  /// [origin] - Country/region of origin
  /// Returns list of breeds from the specified origin
  List<CatBreed> getBreedsByOrigin(String origin) {
    return _breeds.where((breed) {
      return breed.origin?.toLowerCase() == origin.toLowerCase();
    }).toList();
  }

  /// Get a specific breed by ID
  ///
  /// [id] - Breed identifier
  /// Returns the breed if found, null otherwise
  CatBreed? getBreedById(String id) {
    try {
      return _breeds.firstWhere((breed) => breed.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Retry fetching breeds after an error
  ///
  /// Convenience method that clears error and fetches again
  Future<void> retry() async {
    clearError();
    await fetchBreeds();
  }
}
