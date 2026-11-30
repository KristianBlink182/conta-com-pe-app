import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/api_service.dart';
import 'home_shell.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const LoginScreen({super.key, required this.onToggleTheme});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _cargando = false;
  bool _verPass = false;
  String? _error;

  Future<void> _ingresar() async {
    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Ingresa tu correo y contraseña');
      return;
    }
    setState(() { _cargando = true; _error = null; });
    try {
      final res = await ApiService.login(_emailCtrl.text, _passCtrl.text);
      if (!mounted) return;
      if (res['ok'] == true) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => HomeShell(onToggleTheme: widget.onToggleTheme)),
        );
      } else {
        setState(() => _error = res['mensaje']?.toString());
      }
    } catch (e) {
      setState(() => _error = 'Error de conexión con conta.com.pe');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A2A47), ContaColors.navyDeep],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(colors: [ContaColors.navyBrand, ContaColors.tealMain]),
                        border: Border.all(color: ContaColors.tealGlow.withOpacity(0.5)),
                      ),
                      child: const Icon(Icons.insights_rounded, size: 38, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Center(
                    child: Text.rich(
                      TextSpan(
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                        children: [
                          TextSpan(text: 'conta', style: TextStyle(color: Colors.white)),
                          TextSpan(text: '.com.pe', style: TextStyle(color: ContaColors.tealGlow)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Portal Móvil para Gerentes y Dueños de Empresa',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: Colors.white.withOpacity(0.68)),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: ContaColors.navyCard.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: ContaColors.navyBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Iniciar Sesión', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Correo electrónico',
                            prefixIcon: const Icon(Icons.email_outlined, color: ContaColors.tealGlow),
                            filled: true,
                            fillColor: ContaColors.navyDeep,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _passCtrl,
                          obscureText: !_verPass,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Contraseña',
                            prefixIcon: const Icon(Icons.lock_outline, color: ContaColors.tealGlow),
                            suffixIcon: IconButton(
                              icon: Icon(_verPass ? Icons.visibility_off : Icons.visibility, color: Colors.white54),
                              onPressed: () => setState(() => _verPass = !_verPass),
                            ),
                            filled: true,
                            fillColor: ContaColors.navyDeep,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(_error!, style: const TextStyle(color: ContaColors.roseAlert, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _cargando ? null : _ingresar,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ContaColors.tealBright,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: _cargando
                                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                                : const Text('Ingresar a Mi Empresa', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}