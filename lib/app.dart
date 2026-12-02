import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';

class LifeOrganizerApp extends StatefulWidget {
  const LifeOrganizerApp({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<LifeOrganizerApp> createState() => LifeOrganizerAppState();
}

class LifeOrganizerAppState extends State<LifeOrganizerApp> {
  late ThemeMode themeMode =
      widget.prefs.getBool('dark_mode') == true ? ThemeMode.dark : ThemeMode.light;

  Future<void> toggleTheme() async {
    setState(() => themeMode =
        themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
    await widget.prefs.setBool('dark_mode', themeMode == ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF6558C8);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Life Organizer',
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
        cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
      ),
      home: HomeScreen(onToggleTheme: toggleTheme, isDark: themeMode == ThemeMode.dark),
    );
  }
}
