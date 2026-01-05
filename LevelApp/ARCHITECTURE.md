# Flutter MVVM Architecture Guide - Cat Breeds App

## Overview
This document defines the architectural standards for building a **Cat Breeds Flutter application** using the **MVVM (Model-View-ViewModel)** pattern with **Provider** for state management. The app fetches cat breed data from [The Cat API](https://api.thecatapi.com/v1) and displays it in a Master-Detail flow with Hero transitions. The architecture enforces strict separation of concerns, Clean Code principles, and strong typing throughout.

---

## Table of Contents
1. [Application Overview](#application-overview)
2. [Core Principles](#core-principles)
3. [Folder Structure](#folder-structure)
4. [Layer Responsibilities](#layer-responsibilities)
5. [CatBreed Model Specification](#catbreed-model-specification)
6. [Implementation Guidelines](#implementation-guidelines)
7. [Code Examples](#code-examples)
8. [Best Practices](#best-practices)

---

## Application Overview

### **The Cat API Integration**
- **Base URL**: `https://api.thecatapi.com/v1`
- **Main Endpoint**: `/breeds` - Returns a list of all cat breeds
- **Features**:
  - Master Screen: Grid/List view of cat breeds with images
  - Detail Screen: Detailed information about selected breed with Hero transitions
  - Cached images for optimal performance
  - Error handling and loading states

### **Data Flow**
```
The Cat API → ApiService → CatBreed Model → CatBreedProvider → UI Screens
```

---

## Core Principles

### 1. **Separation of Concerns**
- **NO business logic in UI widgets** - UI only renders and forwards user interactions
- Business logic lives exclusively in **Providers (ViewModels)**
- Data fetching and API communication handled by **Services**

### 2. **Strong Typing**
- **NEVER use `dynamic` types** - always specify explicit types
- All data models must have `fromJson` factory constructors
- Type-safe error handling with custom exception classes

### 3. **DRY (Don't Repeat Yourself)**
- Extract repeated UI patterns into reusable widgets
- Centralize common logic in services and providers
- No code duplication across the application

### 4. **Clean Code**
- Single Responsibility Principle for all classes
- Meaningful, descriptive names (no abbreviations)
- Immutable data models (use `final` fields)
- Proper documentation comments

---

## Folder Structure

```
lib/
├── main.dart                          # App entry point, Provider setup
├── core/                              # Core utilities, constants, exceptions
│   ├── constants/
│   │   └── api_constants.dart         # Cat API URLs, endpoints, timeouts
│   ├── exceptions/
│   │   └── api_exception.dart         # Network exception types
│   └── utils/
│       └── logger.dart                # Logging utility (optional)
├── data/                              # Data layer (Models & Services)
│   ├── models/
│   │   ├── cat_breed_model.dart       # CatBreed entity (strongly typed)
│   │   └── cat_image_model.dart       # CatImage nested entity (optional)
│   └── services/
│       └── api_service.dart           # Generic HTTP client
├── providers/                         # Business logic layer (ViewModels)
│   └── cat_breed_provider.dart        # Cat breed business logic
└── ui/                                # Presentation layer
    ├── screens/
    │   ├── master/
    │   │   └── breeds_list_screen.dart    # Cat breeds list view
    │   └── detail/
    │       └── breed_detail_screen.dart   # Breed detail view
    └── widgets/
        ├── common/
        │   ├── loading_widget.dart        # Reusable loading indicator
        │   ├── error_widget.dart          # Reusable error display
        │   └── empty_state_widget.dart    # Empty state display
        └── breed/
            └── breed_card_widget.dart     # Cat breed card component
```

---

## Layer Responsibilities

### **1. Core Layer** (`lib/core/`)
**Purpose**: Foundation utilities, constants, and shared logic

**Responsibilities**:
- Define API endpoints, base URLs, and timeout durations
- Create custom exception types for error handling
- Provide utility functions (logging, validation)

**Rules**:
- No dependencies on other layers (UI, Data, Providers)
- Purely functional - no state management
- Reusable across different features

---

### **2. Data Layer** (`lib/data/`)

#### **Models** (`lib/data/models/`)
**Purpose**: Represent data entities with strong typing

**Responsibilities**:
- Define immutable data structures with `final` fields
- Provide `fromJson` factory for deserialization
- Provide `toJson` method for serialization
- NO business logic or validation
- Handle nullable fields from API safely

**See [CatBreed Model Specification](#catbreed-model-specification) for the actual implementation required for this app.**

#### **Services** (`lib/data/services/`)
**Purpose**: Handle data fetching and external communication

**Responsibilities**:
- Generic HTTP methods (GET, POST, PUT, DELETE)
- Error handling and exception throwing
- Response parsing
- NO state management or UI references

**Rules**:
- Services return raw data (Models or Lists)
- Throw typed exceptions (ApiException, NetworkException)
- No knowledge of Providers or UI

---

### **3. Providers Layer** (`lib/providers/`)
**Purpose**: Business logic and state management (ViewModel in MVVM)

**Responsibilities**:
- Fetch data using Services
- Manage loading/error/success states
- Transform data for UI consumption
- Handle user actions and business rules
- Notify UI of state changes via `notifyListeners()`

**Rules**:
- Extend `ChangeNotifier` from Provider package
- NO UI imports (no Flutter widgets)
- Expose typed data and states to UI
- Handle ALL business logic

**Example Structure**:
```dart
class UserProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<UserModel> _users = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  UserProvider(this._apiService);

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _apiService.getUsers();
      _isLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
```

---

### **4. UI Layer** (`lib/ui/`)

#### **Screens** (`lib/ui/screens/`)
**Purpose**: Full-page views (routes)

**Responsibilities**:
- Build screen layout structure
- Listen to Provider state changes
- Trigger Provider methods on user actions
- Display data from Providers
- NO business logic or data fetching

**Rules**:
- Use `Consumer<T>` or `context.watch<T>()` to read Provider state
- Use `context.read<T>()` to trigger Provider methods
- Keep `build()` method clean by extracting widgets
- NO `setState()` - all state managed by Providers

#### **Widgets** (`lib/ui/widgets/`)
**Purpose**: Reusable UI components

**Responsibilities**:
- Render small, focused UI pieces
- Accept data via constructor parameters
- Emit events via callbacks (e.g., `onTap`, `onChanged`)
- Be stateless whenever possible

**Rules**:
- Small, single-purpose widgets (< 100 lines)
- NO Provider dependencies unless necessary
- Extract repeated UI patterns
- Use `const` constructors when possible

---

## CatBreed Model Specification

### **Overview**
The `CatBreed` model is the core data entity for this application. It must be **strictly typed** with **NO `dynamic` types** and handle the exact API response structure from The Cat API.

### **API Response Structure**
The Cat API `/breeds` endpoint returns an array of breed objects with this structure:
```json
{
  "id": "abys",
  "name": "Abyssinian",
  "description": "The Abyssinian is easy to care for...",
  "temperament": "Active, Energetic, Independent, Intelligent, Gentle",
  "origin": "Egypt",
  "life_span": "14 - 15",
  "weight": {
    "imperial": "7 - 10",
    "metric": "3 - 5"
  },
  "wikipedia_url": "https://en.wikipedia.org/wiki/Abyssinian_(cat)",
  "image": {
    "id": "0XYvRd7oD",
    "width": 1204,
    "height": 1445,
    "url": "https://cdn2.thecatapi.com/images/0XYvRd7oD.jpg"
  }
}
```

### **Required Fields**
The CatBreed model MUST include these strictly typed fields:

1. **id** (`String`) - Unique breed identifier
2. **name** (`String`) - Breed name
3. **description** (`String`) - Detailed breed description
4. **temperament** (`String`) - Personality traits (comma-separated)
5. **imageUrl** (`String?`) - Image URL (nullable - some breeds may not have images)

### **Optional Fields** (for enhanced functionality)
You may also include:
- **origin** (`String?`) - Country of origin
- **lifeSpan** (`String?`) - Life expectancy range
- **wikipediaUrl** (`String?`) - Wikipedia article link

### **Complete CatBreed Model Implementation**

```dart
// lib/data/models/cat_breed_model.dart

/// Represents a cat breed entity from The Cat API
///
/// This model strictly types all fields and handles the API response structure
/// including nested objects like 'image'. All fields are immutable (final).
class CatBreed {
  /// Unique identifier for the breed (e.g., "abys", "beng")
  final String id;

  /// Display name of the breed (e.g., "Abyssinian", "Bengal")
  final String name;

  /// Detailed description of the breed's characteristics and history
  final String description;

  /// Comma-separated personality traits (e.g., "Active, Energetic, Intelligent")
  final String temperament;

  /// URL to the breed's image (nullable - some breeds may not have images)
  final String? imageUrl;

  /// Country or region of origin (optional)
  final String? origin;

  /// Life expectancy range (e.g., "14 - 15") (optional)
  final String? lifeSpan;

  /// Wikipedia article URL for the breed (optional)
  final String? wikipediaUrl;

  const CatBreed({
    required this.id,
    required this.name,
    required this.description,
    required this.temperament,
    this.imageUrl,
    this.origin,
    this.lifeSpan,
    this.wikipediaUrl,
  });

  /// Factory constructor to create a CatBreed from JSON
  ///
  /// Handles the nested 'image' object and safely extracts the URL.
  /// All type casts are explicit - NO dynamic types used.
  factory CatBreed.fromJson(Map<String, dynamic> json) {
    // Safely extract image URL from nested object
    String? extractedImageUrl;
    if (json['image'] != null) {
      final imageData = json['image'] as Map<String, dynamic>;
      extractedImageUrl = imageData['url'] as String?;
    }

    return CatBreed(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      temperament: json['temperament'] as String? ?? '',
      imageUrl: extractedImageUrl,
      origin: json['origin'] as String?,
      lifeSpan: json['life_span'] as String?,
      wikipediaUrl: json['wikipedia_url'] as String?,
    );
  }

  /// Converts the CatBreed instance to JSON
  ///
  /// Useful for caching or sending data back to an API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'temperament': temperament,
      'image_url': imageUrl,
      'origin': origin,
      'life_span': lifeSpan,
      'wikipedia_url': wikipediaUrl,
    };
  }

  /// Create a copy of this CatBreed with modified fields
  ///
  /// Useful for state updates or testing
  CatBreed copyWith({
    String? id,
    String? name,
    String? description,
    String? temperament,
    String? imageUrl,
    String? origin,
    String? lifeSpan,
    String? wikipediaUrl,
  }) {
    return CatBreed(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      temperament: temperament ?? this.temperament,
      imageUrl: imageUrl ?? this.imageUrl,
      origin: origin ?? this.origin,
      lifeSpan: lifeSpan ?? this.lifeSpan,
      wikipediaUrl: wikipediaUrl ?? this.wikipediaUrl,
    );
  }

  @override
  String toString() {
    return 'CatBreed(id: $id, name: $name, imageUrl: $imageUrl)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CatBreed && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
```

### **Key Implementation Notes**

#### **1. Strict Type Safety**
```dart
// ✅ CORRECT - Explicit type casting
final String id = json['id'] as String;
final String? origin = json['origin'] as String?;

// ❌ WRONG - Using dynamic
dynamic id = json['id'];
var origin = json['origin'];
```

#### **2. Nullable Field Handling**
```dart
// ✅ CORRECT - Provide default for required fields
description: json['description'] as String? ?? '',
temperament: json['temperament'] as String? ?? '',

// ✅ CORRECT - Allow null for truly optional fields
origin: json['origin'] as String?,
```

#### **3. Nested Object Extraction**
```dart
// ✅ CORRECT - Safely extract nested image URL
String? extractedImageUrl;
if (json['image'] != null) {
  final imageData = json['image'] as Map<String, dynamic>;
  extractedImageUrl = imageData['url'] as String?;
}

// ❌ WRONG - Direct access without null check
final imageUrl = json['image']['url']; // Crashes if image is null
```

#### **4. Immutability**
```dart
// ✅ CORRECT - All fields are final
final String id;
final String name;

// ❌ WRONG - Mutable fields
String id;
String name;
```

### **Usage Examples**

#### **Parsing Single Breed**
```dart
final Map<String, dynamic> jsonData = {
  'id': 'abys',
  'name': 'Abyssinian',
  'description': 'Active and playful breed',
  'temperament': 'Active, Energetic',
  'image': {'url': 'https://example.com/cat.jpg'}
};

final breed = CatBreed.fromJson(jsonData);
print(breed.name); // "Abyssinian"
print(breed.imageUrl); // "https://example.com/cat.jpg"
```

#### **Parsing List of Breeds**
```dart
final List<dynamic> jsonList = [...]; // From API response

final List<CatBreed> breeds = jsonList
    .map((json) => CatBreed.fromJson(json as Map<String, dynamic>))
    .toList();
```

---

## Implementation Guidelines

### **Master-Detail Flow with Hero Transitions**

#### Master Screen (List View)
```dart
class MasterScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Users')),
      body: Consumer<UserProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return LoadingWidget();
          }

          if (provider.hasError) {
            return ErrorWidget(
              message: provider.errorMessage!,
              onRetry: () => provider.fetchUsers(),
            );
          }

          if (provider.users.isEmpty) {
            return EmptyStateWidget(message: 'No users found');
          }

          return ListView.builder(
            itemCount: provider.users.length,
            itemBuilder: (context, index) {
              final user = provider.users[index];
              return UserItemCard(
                user: user,
                onTap: () => _navigateToDetail(context, user),
              );
            },
          );
        },
      ),
    );
  }

  void _navigateToDetail(BuildContext context, UserModel user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(user: user),
      ),
    );
  }
}
```

#### Detail Screen with Hero Widget
```dart
class DetailScreen extends StatelessWidget {
  final UserModel user;

  const DetailScreen({required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: Column(
        children: [
          Hero(
            tag: 'user_avatar_${user.id}',
            child: CachedNetworkImage(
              imageUrl: user.avatarUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => CircularProgressIndicator(),
              errorWidget: (context, url, error) => Icon(Icons.error),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: UserDetailsWidget(user: user),
          ),
        ],
      ),
    );
  }
}
```

#### Reusable Widget with Hero
```dart
class UserItemCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onTap;

  const UserItemCard({
    required this.user,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Hero(
          tag: 'user_avatar_${user.id}',
          child: CachedNetworkImage(
            imageUrl: user.avatarUrl,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            placeholder: (context, url) => CircularProgressIndicator(),
            errorWidget: (context, url, error) => Icon(Icons.error),
          ),
        ),
        title: Text(user.name),
        subtitle: Text(user.email),
        onTap: onTap,
      ),
    );
  }
}
```

---

### **Generic API Service**

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/exceptions/api_exception.dart';
import '../core/constants/api_constants.dart';

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  // Generic GET request
  Future<T> get<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final response = await _client
          .get(uri, headers: headers)
          .timeout(Duration(seconds: ApiConstants.timeout));

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Generic GET request for lists
  Future<List<T>> getList<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final response = await _client
          .get(uri, headers: headers)
          .timeout(Duration(seconds: ApiConstants.timeout));

      return _handleListResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Generic POST request
  Future<T> post<T>({
    required String endpoint,
    required Map<String, dynamic> body,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              ...?headers,
            },
            body: jsonEncode(body),
          )
          .timeout(Duration(seconds: ApiConstants.timeout));

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Response handler for single object
  T _handleResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final Map<String, dynamic> jsonData = jsonDecode(response.body);
      return fromJson(jsonData);
    } else {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Request failed with status: ${response.statusCode}',
      );
    }
  }

  // Response handler for list
  List<T> _handleListResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList
          .map((json) => fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Request failed with status: ${response.statusCode}',
      );
    }
  }

  // Error handler
  ApiException _handleError(dynamic error) {
    if (error is ApiException) {
      return error;
    } else {
      return ApiException(
        statusCode: 0,
        message: 'Network error: ${error.toString()}',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
```

---

### **Custom Exception Classes**

```dart
// lib/core/exceptions/api_exception.dart
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class NetworkException extends ApiException {
  NetworkException({required String message})
      : super(statusCode: 0, message: message);
}

class ParseException extends ApiException {
  ParseException({required String message})
      : super(statusCode: -1, message: message);
}

class UnauthorizedException extends ApiException {
  UnauthorizedException()
      : super(statusCode: 401, message: 'Unauthorized access');
}

class NotFoundException extends ApiException {
  NotFoundException()
      : super(statusCode: 404, message: 'Resource not found');
}
```

---

### **API Constants for Cat API**

```dart
// lib/core/constants/api_constants.dart

/// Constants for The Cat API integration
///
/// Contains all API-related configuration including base URLs,
/// endpoints, timeouts, and headers.
class ApiConstants {
  // Prevent instantiation
  ApiConstants._();

  /// Base URL for The Cat API
  static const String baseUrl = 'https://api.thecatapi.com/v1';

  /// Request timeout duration in seconds
  static const int timeout = 30;

  // Endpoints
  /// Get all cat breeds
  static const String breedsEndpoint = '/breeds';

  /// Get specific breed by ID (append breed ID to this endpoint)
  static const String breedByIdEndpoint = '/breeds';

  // Headers
  /// Default headers for all API requests
  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  // Optional: Add API key if you have one from thecatapi.com
  // static const String apiKey = 'YOUR_API_KEY_HERE';
}
```

---

## Provider Setup in main.dart

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/services/api_service.dart';
import 'providers/cat_breed_provider.dart';
import 'ui/screens/master/breeds_list_screen.dart';

void main() {
  runApp(const CatBreedsApp());
}

class CatBreedsApp extends StatelessWidget {
  const CatBreedsApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Create services
    final apiService = ApiService();

    return MultiProvider(
      providers: [
        // Register services (non-ChangeNotifier)
        Provider<ApiService>.value(value: apiService),

        // Register providers (ChangeNotifier)
        ChangeNotifierProvider(
          create: (_) => CatBreedProvider(apiService)..fetchBreeds(),
        ),
      ],
      child: MaterialApp(
        title: 'Cat Breeds',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.orange,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          useMaterial3: true,
        ),
        home: const BreedsListScreen(),
      ),
    );
  }
}
```

### **CatBreedProvider Implementation**

```dart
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
class CatBreedProvider extends ChangeNotifier {
  final ApiService _apiService;

  // Private state
  List<CatBreed> _breeds = [];
  bool _isLoading = false;
  String? _errorMessage;
  CatBreed? _selectedBreed;

  // Public getters (read-only access to state)
  List<CatBreed> get breeds => _breeds;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  CatBreed? get selectedBreed => _selectedBreed;

  CatBreedProvider(this._apiService);

  /// Fetch all cat breeds from The Cat API
  Future<void> fetchBreeds() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _breeds = await _apiService.getList<CatBreed>(
        endpoint: ApiConstants.breedsEndpoint,
        fromJson: CatBreed.fromJson,
      );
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

  /// Select a breed (for navigation to detail screen)
  void selectBreed(CatBreed breed) {
    _selectedBreed = breed;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Search/filter breeds by name or temperament
  List<CatBreed> searchBreeds(String query) {
    if (query.isEmpty) return _breeds;

    final lowerQuery = query.toLowerCase();
    return _breeds.where((breed) {
      return breed.name.toLowerCase().contains(lowerQuery) ||
          breed.temperament.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}
```

---

## Best Practices

### **1. Widget Extraction**
Extract widgets when:
- Code exceeds 50-100 lines
- UI pattern is repeated
- Logic becomes complex
- Build method has multiple levels of nesting

```dart
// BAD: Large build method
class UserScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(/* ... */),
                Column(/* ... */),
              ],
            ),
          ),
          // 100+ more lines...
        ],
      ),
    );
  }
}

// GOOD: Extracted widgets
class UserScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          UserHeaderWidget(),
          UserContentWidget(),
          UserActionsWidget(),
        ],
      ),
    );
  }
}
```

### **2. Avoid Dynamic Types**
```dart
// BAD
dynamic userData = getUserData();
var name = userData['name']; // No type safety

// GOOD
UserModel userData = getUserData();
String name = userData.name; // Type-safe
```

### **3. Immutable Models**
```dart
// GOOD
class UserModel {
  final int id;
  final String name;

  const UserModel({required this.id, required this.name});
}

// BAD
class UserModel {
  int id;
  String name;

  UserModel({required this.id, required this.name});
}
```

### **4. Error Handling Pattern**
```dart
Future<void> fetchData() async {
  _isLoading = true;
  _errorMessage = null;
  notifyListeners();

  try {
    final data = await _apiService.getData();
    _data = data;
  } on ApiException catch (e) {
    _errorMessage = e.message;
  } on NetworkException catch (e) {
    _errorMessage = 'Network error: ${e.message}';
  } catch (e) {
    _errorMessage = 'Unexpected error occurred';
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
```

### **5. Cached Network Images**
Always use `cached_network_image` for network images:

```dart
CachedNetworkImage(
  imageUrl: imageUrl,
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.error),
  fadeInDuration: Duration(milliseconds: 300),
  fit: BoxFit.cover,
)
```

---

## Dependencies (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter

  # State Management
  provider: ^6.1.1

  # Networking
  http: ^1.1.0

  # Image Caching
  cached_network_image: ^3.3.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
```

---

## Summary

This architecture ensures:
- ✅ **Clear separation of concerns** (UI, Business Logic, Data)
- ✅ **No business logic in widgets** (all in Providers)
- ✅ **Strong typing everywhere** (no `dynamic` types)
- ✅ **Reusable, maintainable code** (DRY principle)
- ✅ **Scalable structure** (easy to add features)
- ✅ **Clean Code principles** (readable, testable)
- ✅ **Performance optimizations** (cached images, efficient state management)

Follow this guide strictly to maintain consistency and quality throughout the application.

---

**Author**: Generated Architecture Documentation
**Last Updated**: January 2026
**Version**: 1.0
