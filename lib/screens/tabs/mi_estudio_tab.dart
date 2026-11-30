import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/app_theme.dart';

class MiEstudioTab extends StatelessWidget {
  final Map<String, dynamic>? empresa;
  final Map<String, dynamic> estudio;

  const MiEstudioTab({super.key, required this.empresa, required this.estudio});

  void _copiarContactoWhatsapp(BuildContext context, String tel, String mensaje) {
    Clipboard.setData(ClipboardData(text: 'WhatsApp: $tel\n$mensaje'));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: ContaColors.tealMain,
        content: Text('✅ Copiado ($tel). Pégalo en tu WhatsApp para enviarlo a tu contador.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nombre = (estudio['nombre'] ?? 'Tu Estudio Contable').toString();
    final rep    = (estudio['representante'] ?? 'Contador Senior').toString();
    final wsp    = (estudio['whatsapp'] ?? '999888777').toString();
    final ctas   = (estudio['cuentas_pago'] ?? 'Solicitar cuentas a tu estudio').toString();
    final cuotas = (estudio['mensualidades'] as List<dynamic>?) ?? [];

    final deudaTotal = cuotas
        .where((c) => (c['estado'] ?? '').toString().toUpperCase() != 'PAGADO')
        .fold<double>(0, (s, c) => s + ((c['monto'] ?? 0) as num).toDouble());

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 95),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: deudaTotal > 0
                  ? [const Color(0xFF9A3412), ContaColors.orangeAcc]
                  : [ContaColors.navyBrand, ContaColors.tealMain],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nombre.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white70)),
              const SizedBox(height: 8),
              Text(
                deudaTotal > 0 ? 'S/ ${deudaTotal.toStringAsFixed(2)}' : '¡Estás al día!',
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white),
              ),
              Text(
                deudaTotal > 0 ? 'Honorarios contables pendientes de pago' : 'Sin mensualidades pendientes con tu estudio',
                style: const TextStyle(fontSize: 12, color: Colors.white),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _copiarContactoWhatsapp(
                    context,
                    wsp,
                    'Hola $rep, soy de ${empresa?['razon_social'] ?? 'mi empresa'}. Adjunto mi constancia de pago de honorarios contables (S/ ${deudaTotal.toStringAsFixed(2)}).',
                  ),
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: const Text('Notificar Pago al Estudio', style: TextStyle(fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: ContaColors.navyBrand, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('💳 Cuentas Oficiales / Yape / Plin', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: ctas));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Cuentas copiadas al portapapeles')));
                      },
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text('Copiar'),
                    ),
                  ],
                ),
                Text(ctas, style: const TextStyle(fontSize: 12.5, height: 1.5)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('📅 Historial de Honorarios Mensuales', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 8),
                ...cuotas.map((c) {
                  final pagado = (c['estado'] ?? '').toString().toUpperCase() == 'PAGADO';
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(pagado ? Icons.check_circle : Icons.schedule, color: pagado ? ContaColors.tealGlow : ContaColors.orangeAcc),
                    title: Text('${c['periodo']} • ${c['comprobante']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text(pagado ? 'PAGADO' : 'PENDIENTE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: pagado ? ContaColors.tealGlow : ContaColors.orangeAcc)),
                    trailing: Text('S/ ${((c['monto'] ?? 0) as num).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () => _copiarContactoWhatsapp(context, wsp, 'Hola $rep, tengo una consulta contable sobre ${empresa?['razon_social'] ?? 'mi empresa'}.'),
          icon: const Icon(Icons.chat_rounded),
          label: Text('Contactar Contador ($wsp)', style: const TextStyle(fontWeight: FontWeight.w800)),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        ),
      ],
    );
  }
}