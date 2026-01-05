// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/services/api_service.dart';
import 'providers/cat_breed_provider.dart';
import 'ui/screens/master/breeds_list_screen.dart';

/// Entry point of the Cat Breeds application
void main() {
  // Set system UI overlay style for status bar
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const CatBreedsApp());
}

/// Root application widget
///
/// Sets up MultiProvider with ApiService and CatBreedProvider
/// Configures modern Material 3 theme with Google Fonts and custom styling
class CatBreedsApp extends StatelessWidget {
  const CatBreedsApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create API service instance
    final apiService = ApiService();

    return MultiProvider(
      providers: [
        // Register ApiService (non-ChangeNotifier)
        // Available to all providers via dependency injection
        Provider<ApiService>.value(value: apiService),

        // Register CatBreedProvider (ChangeNotifier)
        // Automatically fetches breeds on initialization using cascade notation
        ChangeNotifierProvider(
          create: (_) => CatBreedProvider(apiService)..fetchBreeds(),
        ),
      ],
      child: MaterialApp(
        title: 'Cat Breeds',
        debugShowCheckedModeBanner: false,

        // Use custom theme with Material 3, Google Fonts, and gradients
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,

        home: const BreedsListScreen(),
      ),
    );
  }
}
