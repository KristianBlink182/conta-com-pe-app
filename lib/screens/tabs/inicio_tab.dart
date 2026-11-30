import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';

class InicioTab extends StatefulWidget {
  final Map<String, dynamic>? empresa;
  final String periodo;
  final Map<String, dynamic> liquidacion;
  final Map<String, dynamic> resumenApp;
  final Future<void> Function() onRefresh;
  final VoidCallback onIrAMiEstudio;

  const InicioTab({
    super.key,
    required this.empresa,
    required this.periodo,
    required this.liquidacion,
    required this.resumenApp,
    required this.onRefresh,
    required this.onIrAMiEstudio,
  });

  @override
  State<InicioTab> createState() => _InicioTabState();
}

class _InicioTabState extends State<InicioTab> {
  final _simVentaCtrl = TextEditingController(text: '10000');
  double _simIgv = 0;
  double _simDet = 0;
  double _simLiquido = 0;

  @override
  void initState() {
    super.initState();
    _calcularSimulador();
  }

  void _calcularSimulador() {
    final total = double.tryParse(_simVentaCtrl.text) ?? 0;
    final base = total / 1.18;
    final igvVenta = total - base;
    final det = total > 700 ? (total * 0.12).roundToDouble() : 0.0;
    setState(() {
      _simIgv = igvVenta;
      _simDet = det;
      _simLiquido = total - det;
    });
  }

  Future<void> _aprobar(String decision) async {
    final empId = int.tryParse('${widget.empresa?['id'] ?? 1}') ?? 1;
    final msg = await ApiService.aprobarDeclaracion(empId, widget.periodo, decision, '');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ $msg'), backgroundColor: ContaColors.tealMain));
    widget.onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    final trib = (widget.liquidacion['tributos_estimados'] as Map<String, dynamic>?) ?? {};
    final rv   = (widget.liquidacion['resumen_ventas'] as Map<String, dynamic>?) ?? {};
    final rc   = (widget.liquidacion['resumen_compras'] as Map<String, dynamic>?) ?? {};
    final al   = (widget.liquidacion['alerta_sunat'] as Map<String, dynamic>?) ?? {};

    final totalSunat = (trib['total_a_pagar_sunat'] ?? 0).toDouble();
    final igvPagar   = (trib['igv_a_pagar'] ?? 0).toDouble();
    final rentaPagar = (trib['renta_a_pagar'] ?? 0).toDouble();
    final ventasTot  = (rv['total'] ?? 0).toDouble();
    final comprasTot = (rc['total'] ?? 0).toDouble();
    final fechaLim   = (al['fecha_limite'] ?? '--/--/----').toString();
    final puntaje    = (widget.resumenApp['puntaje_salud'] ?? 100) as int;
    final alertas    = (widget.resumenApp['alertas'] as List<dynamic>?) ?? [];
    final aprobacion = widget.resumenApp['aprobacion'] as Map<String, dynamic>?;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 95),
      children: [
        // 1. HERO CARD TRIBUTOS SUNAT
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [ContaColors.navyBrand, ContaColors.tealMain],
            ),
            boxShadow: [BoxShadow(color: ContaColors.tealMain.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('TOTAL TRIBUTOS SUNAT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white70, letterSpacing: 1)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(20)),
                    child: Text('Vence: $fechaLim', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: ContaColors.orangeAcc)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text('S/ ${totalSunat.toStringAsFixed(2)}', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: Text('IGV: S/ ${igvPagar.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
                  Expanded(child: Text('Renta: S/ ${rentaPagar.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13), textAlign: TextAlign.right)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. VENTAS VS COMPRAS
        Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('VENTAS DEL MES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: ContaColors.tealGlow)),
                    const SizedBox(height: 6),
                    Text('S/ ${ventasTot.toStringAsFixed(2)}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                  ]),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('COMPRAS / GASTOS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: ContaColors.orangeAcc)),
                    const SizedBox(height: 6),
                    Text('S/ ${comprasTot.toStringAsFixed(2)}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                  ]),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 3. APROBACIÓN REMOTA DE DECLARACIÓN (1 TAP)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_user_rounded, color: ContaColors.tealGlow, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(child: Text('Luz Verde al Contador (PDT 621)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
                    if (aprobacion != null)
                      Chip(
                        label: Text(aprobacion['decision'].toString(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                        backgroundColor: aprobacion['decision'] == 'APROBADO' ? ContaColors.tealMain : ContaColors.orangeAcc,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  aprobacion != null
                      ? 'Registrado el ${aprobacion['fecha']} por ${aprobacion['usuario']}'
                      : 'Revisa tus tributos estimados de ${widget.periodo} y da luz verde a tu contador a distancia.',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _aprobar('APROBADO'),
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: const Text('Aprobar SUNAT', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(backgroundColor: ContaColors.tealMain, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () => _aprobar('OBSERVADO'),
                      style: OutlinedButton.styleFrom(foregroundColor: ContaColors.orangeAcc, side: const BorderSide(color: ContaColors.orangeAcc), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: const Text('Observar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 4. RADAR ANTI-MULTAS SUNAT (SALUD TRIBUTARIA 0-100)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('🚨 Salud Tributaria SUNAT', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    Text('$puntaje / 100', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: puntaje >= 80 ? ContaColors.tealGlow : ContaColors.orangeAcc)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: puntaje / 100, minHeight: 7, color: puntaje >= 80 ? ContaColors.tealGlow : ContaColors.orangeAcc, backgroundColor: Colors.white12),
                ),
                const SizedBox(height: 10),
                ...alertas.map((a) => Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            a['nivel'] == 'ok' ? Icons.check_circle : Icons.warning_amber_rounded,
                            size: 16,
                            color: a['nivel'] == 'ok' ? ContaColors.tealGlow : ContaColors.orangeAcc,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text('${a['titulo']}: ${a['detalle']}', style: const TextStyle(fontSize: 11.5))),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 5. SIMULADOR CEO: ¿SI FACTURO HOY?
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💰 Simulador CEO: ¿Si facturo hoy?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  controller: _simVentaCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _calcularSimulador(),
                  decoration: InputDecoration(
                    labelText: 'Monto de Factura a Emitir (Inc. IGV S/)',
                    filled: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('IGV Venta: S/ ${_simIgv.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: ContaColors.tealGlow, fontWeight: FontWeight.bold)),
                    Text('Detr. 12%: S/ ${_simDet.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: ContaColors.orangeAcc, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Líquido en tu cuenta bancaria: S/ ${_simLiquido.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        ListTile(
          tileColor: ContaColors.orangeAcc.withOpacity(0.14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: ContaColors.orangeAcc.withOpacity(0.4))),
          leading: const Icon(Icons.account_balance_wallet_rounded, color: ContaColors.orangeAcc),
          title: const Text('Pagos Mensuales a tu Estudio Contable', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          subtitle: const Text('Ver estado de cuenta, Yape/Plin y enviar voucher', style: TextStyle(fontSize: 11)),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
          onTap: widget.onIrAMiEstudio,
        ),
      ],
    );
  }
}