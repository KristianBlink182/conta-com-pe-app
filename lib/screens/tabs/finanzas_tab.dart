import 'package:flutter/material.dart';
import '../../config/app_theme.dart';

class FinanzasTab extends StatelessWidget {
  final Map<String, dynamic> pyg;
  final Map<String, dynamic> resumenApp;
  final Map<String, dynamic> liquidacion;

  const FinanzasTab({super.key, required this.pyg, required this.resumenApp, required this.liquidacion});

  @override
  Widget build(BuildContext context) {
    final ing = (pyg['ingresos_operacionales'] ?? 0).toDouble();
    final gas = (pyg['costos_gastos'] ?? 0).toDouble();
    final uti = (pyg['utilidad_neta'] ?? 0).toDouble();
    final margen = ing > 0 ? (uti / ing) * 100 : 0.0;
    final cobrar = (resumenApp['por_cobrar'] as List<dynamic>?) ?? [];
    final pagar  = (resumenApp['por_pagar'] as List<dynamic>?) ?? [];
    final trib   = (liquidacion['tributos_estimados'] as Map<String, dynamic>?) ?? {};
    final totalSunat = (trib['total_a_pagar_sunat'] ?? 0).toDouble();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('📊 Estado de Resultados (PyG)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    Text('${margen.toStringAsFixed(1)}% margen', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: ContaColors.tealGlow)),
                  ],
                ),
                const SizedBox(height: 14),
                _filaPyg('Ingresos Operacionales', ing, ContaColors.tealGlow),
                _filaPyg('Costos y Gastos', gas, ContaColors.roseAlert),
                _filaPyg('Impuestos SUNAT Estimados', totalSunat, ContaColors.orangeAcc),
                const Divider(),
                _filaPyg('UTILIDAD NETA DEL MES', uti, uti >= 0 ? ContaColors.tealGlow : ContaColors.roseAlert, grande: true),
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
                Text('💸 Cuentas por Cobrar (${cobrar.length})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: ContaColors.tealGlow)),
                const SizedBox(height: 8),
                if (cobrar.isEmpty)
                  const Text('No tienes facturas pendientes de cobro en este periodo.', style: TextStyle(fontSize: 12, color: Colors.grey))
                else
                  ...cobrar.map((c) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.call_received, color: ContaColors.tealGlow, size: 18),
                        title: Text('${c['entidad']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                        subtitle: Text('${c['doc']} • ${c['fecha']}', style: const TextStyle(fontSize: 11)),
                        trailing: Text('S/ ${((c['monto'] ?? 0) as num).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800, color: ContaColors.tealGlow)),
                      )),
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
                Text('🏦 Cuentas por Pagar (${pagar.length})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: ContaColors.orangeAcc)),
                const SizedBox(height: 8),
                if (pagar.isEmpty)
                  const Text('No tienes facturas pendientes de pago a proveedores.', style: TextStyle(fontSize: 12, color: Colors.grey))
                else
                  ...pagar.map((p) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.call_made, color: ContaColors.orangeAcc, size: 18),
                        title: Text('${p['entidad']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                        subtitle: Text('${p['doc']} • ${p['fecha']}', style: const TextStyle(fontSize: 11)),
                        trailing: Text('S/ ${((p['monto'] ?? 0) as num).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800, color: ContaColors.orangeAcc)),
                      )),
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