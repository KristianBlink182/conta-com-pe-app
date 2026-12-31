import 'dart:async';
import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/api_service.dart';
import 'home_shell.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const SplashScreen({super.key, required this.onToggleTheme});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _progress;
  late Animation<double> _scaleLogo;

  @override
  void initState() {
    super.initState();
    // Exactamente 4 segundos de Splash animado
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _progress = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutCubic);
    _scaleLogo = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack)),
    );
    _ctrl.forward();

    Timer(const Duration(seconds: 4), _irASiguientePantalla);
  }

  Future<void> _irASiguientePantalla() async {
    if (!mounted) return;
    final token = await ApiService.getToken();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 550),
        pageBuilder: (_, __, ___) => token != null
            ? HomeShell(onToggleTheme: widget.onToggleTheme)
            : LoginScreen(onToggleTheme: widget.onToggleTheme),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  String _textoEstado(double v) {
    if (v < 0.28) return 'Conectando con Conta Perú Servidor...';
    if (v < 0.58) return 'Sincronizando indicadores SUNAT en vivo...';
    if (v < 0.86) return 'Verificando bóveda de comprobantes...';
    return '¡Inteligencia Financiera lista!';
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.25),
            radius: 1.15,
            colors: [Color(0xFF0E3A5D), ContaColors.navyDeep],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              final pct = (_progress.value * 100).round();
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),
                  ScaleTransition(
                    scale: _scaleLogo,
                   child: Container(
                    width: 120,
                    height: 120,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: ContaColors.navyBrand.withOpacity(0.75),
                      border: Border.all(color: ContaColors.tealGlow.withOpacity(0.45), width: 1.5),
                      boxShadow: [
                        BoxShadow(color: ContaColors.tealBright.withOpacity(0.28), blurRadius: 34, spreadRadius: 2),
                      ],
                    ),
                    child: Image.asset('assets/images/icono-conta.png', fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 24),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: -0.8),
                    children: [
                      TextSpan(text: 'Conta ', style: TextStyle(color: Colors.white)),
                      TextSpan(text: 'Perú', style: TextStyle(color: ContaColors.tealGlow)),
                    ],
                  ),
                ),
                  const SizedBox(height: 6),
                  Text(
                    'Inteligencia Financiera en Tiempo Real',
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.72), letterSpacing: 0.4),
                  ),
                  const Spacer(flex: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 42),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _textoEstado(_progress.value),
                                style: const TextStyle(fontSize: 11.5, color: ContaColors.tealGlow, fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text('$pct%', style: const TextStyle(fontSize: 11.5, color: ContaColors.orangeAcc, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _progress.value,
                            minHeight: 6,
                            backgroundColor: ContaColors.navyBorder,
                            valueColor: const AlwaysStoppedAnimation<Color>(ContaColors.tealGlow),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}