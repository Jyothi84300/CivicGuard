import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/language_selection_screen.dart';
import 'screens/login_screen.dart';
import 'screens/user_details_screen.dart';
import 'screens/home_screen.dart';
import 'providers/app_state_provider.dart';
import 'providers/language_provider.dart';
import 'providers/location_provider.dart';
import 'providers/crowd_management_provider.dart';
import 'providers/issues_provider.dart';
import 'providers/women_safety_provider.dart';
import 'providers/voting_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/polls_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize shared preferences
  final prefs = await SharedPreferences.getInstance();

  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;

  const MyApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider(prefs)),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => CrowdManagementProvider()),
        ChangeNotifierProvider(create: (_) => IssuesProvider()),
        ChangeNotifierProvider(create: (_) => WomenSafetyProvider()),
        ChangeNotifierProvider(create: (_) => VotingProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => PollsProvider()),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return MaterialApp(
            title: 'Civic Engagement App',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              primarySwatch: Colors.blue,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.light,
              ),
              useMaterial3: true,
              appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
            ),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', 'US'), // English
              Locale('hi', 'IN'), // Hindi
              Locale('ta', 'IN'), // Tamil
              Locale('te', 'IN'), // Telugu
              Locale('bn', 'IN'), // Bengali
              Locale('gu', 'IN'), // Gujarati
              Locale('kn', 'IN'), // Kannada
              Locale('ml', 'IN'), // Malayalam
              Locale('mr', 'IN'), // Marathi
              Locale('pa', 'IN'), // Punjabi
            ],
            locale: languageProvider.currentLocale,
            home: const AppNavigator(),
            routes: {
              '/login': (_) => const LoginScreen(),
            },
          );
        },
      ),
    );
  }
}

class AppNavigator extends StatelessWidget {
  const AppNavigator({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        // Check if user has selected language
        if (!appState.hasSelectedLanguage) {
          return const LanguageSelectionScreen();
        }

        // Check if user is logged in
        if (!appState.isLoggedIn) {
          return const LoginScreen();
        }

        // Check if user has completed profile
        if (!appState.hasCompletedProfile) {
          return const UserDetailsScreen();
        }

        // User is fully set up, show home screen
        return const HomeScreen();
      },
    );
  }
}

// Remove this section from the Dart file as it belongs in pubspec.yaml
