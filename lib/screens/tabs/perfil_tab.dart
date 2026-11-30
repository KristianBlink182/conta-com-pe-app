import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../login_screen.dart';

class PerfilTab extends StatelessWidget {
  final Map<String, dynamic>? empresa;
  final List<dynamic> empresas;
  final Function(Map<String, dynamic>) onCambiarEmpresa;
  final VoidCallback onToggleTheme;

  const PerfilTab({
    super.key,
    required this.empresa,
    required this.empresas,
    required this.onCambiarEmpresa,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final ruc   = (empresa?['ruc'] ?? '-').toString();
    final razon = (empresa?['razon_social'] ?? '-').toString();
    final dir   = (empresa?['direccion'] ?? '-').toString();
    final reg   = (empresa?['regimen_tributario'] ?? 'MYPE TRIBUTARIO').toString();
    final est   = (empresa?['estado_contribuyente'] ?? 'ACTIVO').toString();
    final cond  = (empresa?['situacion_sunat'] ?? 'HABIDO').toString();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 95),
      children: [
        // FICHA RUC 360° COPIABLE (BÓVEDA BANCARIA / PROVEEDORES)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('🪪 Ficha RUC SUNAT 360°', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: ContaColors.tealGlow)),
                    TextButton.icon(
                      onPressed: () {
                        final txt = 'RUC: $ruc\nRazón Social: $razon\nDirección: $dir\nEstado: $est / $cond';
                        Clipboard.setData(ClipboardData(text: txt));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Ficha RUC copiada para pegar en WhatsApp')));
                      },
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text('Copiar'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('RUC: $ruc', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                Text(razon, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                const SizedBox(height: 6),
                Text('Dirección: $dir', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Régimen: $reg • $est / $cond', style: const TextStyle(fontSize: 12, color: ContaColors.tealGlow, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // CAMBIAR DE EMPRESA (MULTI-RUC)
        if (empresas.length > 1)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🏢 Cambiar de Empresa (Multi-RUC)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 8),
                  ...empresas.map((e) => ListTile(
                        dense: true,
                        title: Text('${e['razon_social']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text('RUC: ${e['ruc']}', style: const TextStyle(fontSize: 11)),
                        trailing: e['id'] == empresa?['id'] ? const Icon(Icons.check_circle, color: ContaColors.tealGlow) : null,
                        onTap: () => onCambiarEmpresa(Map<String, dynamic>.from(e)),
                      )),
                ],
              ),
            ),
          ),
        const SizedBox(height: 10),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.palette_outlined, color: ContaColors.orangeAcc),
                title: const Text('Cambiar Tema (Claro / Oscuro)', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Paleta oficial conta.com.pe'),
                trailing: const Icon(Icons.swap_horiz_rounded),
                onTap: onToggleTheme,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: ContaColors.roseAlert),
                title: const Text('Cerrar Sesión', style: TextStyle(fontWeight: FontWeight.bold, color: ContaColors.roseAlert)),
                onTap: () async {
                  await ApiService.logout();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => LoginScreen(onToggleTheme: onToggleTheme)),
                    (_) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}