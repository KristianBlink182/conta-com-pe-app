import 'package:flutter/material.dart';
import 'config/app_theme.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ContaClienteApp());
}

class ContaClienteApp extends StatefulWidget {
  const ContaClienteApp({super.key});

  @override
  State<ContaClienteApp> createState() => _ContaClienteAppState();
}

class _ContaClienteAppState extends State<ContaClienteApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'conta.com.pe — Mi Empresa',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ContaTheme.lightTheme,
      darkTheme: ContaTheme.darkTheme,
      home: SplashScreen(onToggleTheme: _toggleTheme),
    );
  }
}