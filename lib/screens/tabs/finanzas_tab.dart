import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';

class FinanzasTab extends StatefulWidget {
  final int empresaId;
  final String periodo;
  final Map<String, dynamic> pyg;
  final Map<String, dynamic> resumenApp;

  const FinanzasTab({super.key, required this.empresaId, required this.periodo, required this.pyg, required this.resumenApp});

  @override
  State<FinanzasTab> createState() => _FinanzasTabState();
}

class _FinanzasTabState extends State<FinanzasTab> {
  final _iaCtrl = TextEditingController();
  String _respuestaIa = 'Pregúntame sobre tus impuestos, utilidad, detracciones o flujo del mes.';
  bool _pensando = false;

  Future<void> _preguntarIa() async {
    if (_iaCtrl.text.trim().isEmpty) return;
    setState(() => _pensando = true);
    final resp = await ApiService.consultarCfoIa(widget.empresaId, widget.periodo, _iaCtrl.text.trim());
    if (!mounted) return;
    setState(() {
      _respuestaIa = resp;
      _pensando = false;
      _iaCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ing = (widget.pyg['ingresos_operacionales'] ?? 0).toDouble();
    final gas = (widget.pyg['costos_gastos'] ?? 0).toDouble();
    final uti = (widget.pyg['utilidad_neta'] ?? 0).toDouble();
    final cobrar = (widget.resumenApp['por_cobrar'] as List<dynamic>?) ?? [];
    final pagar  = (widget.resumenApp['por_pagar'] as List<dynamic>?) ?? [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 95),
      children: [
        // 1. PYG EJECUTIVO
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('📊 Estado de Resultados (PyG)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 14),
                _filaPyg('Ingresos Totales', ing, ContaColors.tealGlow),
                _filaPyg('Costos y Gastos', gas, ContaColors.roseAlert),
                const Divider(),
                _filaPyg('UTILIDAD NETA DEL MES', uti, uti >= 0 ? ContaColors.tealGlow : ContaColors.roseAlert, grande: true),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 2. QUIÉN ME DEBE / A QUIÉN DEBO
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('💸 Por Cobrar (${cobrar.length}) / Por Pagar (${pagar.length})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 10),
                if (cobrar.isEmpty && pagar.isEmpty)
                  const Text('Sin facturas pendientes registradas en este periodo.', style: TextStyle(fontSize: 12, color: Colors.grey))
                else ...[
                  ...cobrar.take(4).map((c) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.call_received, color: ContaColors.tealGlow, size: 18),
                        title: Text('${c['entidad']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                        subtitle: Text('Cobrar • ${c['doc']} (${c['fecha']})', style: const TextStyle(fontSize: 11)),
                        trailing: Text('S/ ${(c['monto'] ?? 0).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800, color: ContaColors.tealGlow)),
                      )),
                  ...pagar.take(4).map((p) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.call_made, color: ContaColors.orangeAcc, size: 18),
                        title: Text('${p['entidad']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                        subtitle: Text('Pagar • ${p['doc']} (${p['fecha']})', style: const TextStyle(fontSize: 11)),
                        trailing: Text('S/ ${(p['monto'] ?? 0).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800, color: ContaColors.orangeAcc)),
                      )),
                ]
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 3. CFO VIRTUAL IA 24/7
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🤖 CFO Virtual IA (24/7)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: ContaColors.tealGlow)),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
                  child: Text(_pensando ? 'Analizando tus estados financieros...' : _respuestaIa, style: const TextStyle(fontSize: 12.5, height: 1.4)),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _iaCtrl,
                        decoration: InputDecoration(
                          hintText: 'Ej: ¿Cómo bajo mi IGV este mes?',
                          filled: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _pensando ? null : _preguntarIa,
                      style: IconButton.styleFrom(backgroundColor: ContaColors.tealMain),
                      icon: const Icon(Icons.send_rounded, color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _filaPyg(String label, double val, Color c, {bool grande = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: grande ? 13.5 : 12.5, fontWeight: grande ? FontWeight.w900 : FontWeight.w600)),
          Text('S/ ${val.toStringAsFixed(2)}', style: TextStyle(fontSize: grande ? 18 : 14, fontWeight: FontWeight.w900, color: c)),
        ],
      ),
    );
  }
}