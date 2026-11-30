import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/api_service.dart';
import 'tabs/inicio_tab.dart';
import 'tabs/comprobantes_tab.dart';
import 'tabs/finanzas_tab.dart';
import 'tabs/mi_estudio_tab.dart';
import 'tabs/perfil_tab.dart';

class HomeShell extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const HomeShell({super.key, required this.onToggleTheme});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;
  bool _cargando = true;
  String _periodo = '202405';
  List<dynamic> _empresas = [];
  Map<String, dynamic>? _empresaActiva;
  Map<String, dynamic> _liquidacion = {};
  Map<String, dynamic> _resumenApp = {};
  Map<String, dynamic> _pyg = {};
  List<dynamic> _ventas = [];
  List<dynamic> _compras = [];

  final List<String> _periodos = ['202405', '202609', '202608', '202607', '202512'];

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  Future<void> _cargarTodo() async {
    setState(() => _cargando = true);
    try {
      if (_empresas.isEmpty) {
        _empresas = await ApiService.getEmpresas();
        if (_empresas.isNotEmpty) _empresaActiva = Map<String, dynamic>.from(_empresas.first);
      }
      final empId = int.tryParse('${_empresaActiva?['id'] ?? 1}') ?? 1;

      final results = await Future.wait([
        ApiService.getLiquidacion(empId, _periodo),
        ApiService.getResumenApp(empId, _periodo),
        ApiService.getVentas(empId, _periodo),
        ApiService.getCompras(empId, _periodo),
        ApiService.getEstadoResultados(empId, _periodo),
      ]);

      if (!mounted) return;
      setState(() {
        _liquidacion = results[0] as Map<String, dynamic>;
        _resumenApp  = results[1] as Map<String, dynamic>;
        _ventas      = results[2] as List<dynamic>;
        _compras     = results[3] as List<dynamic>;
        _pyg         = results[4] as Map<String, dynamic>;
      });
    } catch (_) {} finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _abrirModalEnviarGasto() {
    final qrCtrl   = TextEditingController();
    final compCtrl = TextEditingController();
    final provCtrl = TextEditingController();
    final montCtrl = TextEditingController();
    final notaCtrl = TextEditingController();

    void parsearQr(String raw) {
      // Formato oficial QR SUNAT: RUC|TIPO|SERIE|NUM|IGV|TOTAL|FECHA|...
      final partes = raw.split('|');
      if (partes.length >= 6) {
        provCtrl.text = 'RUC ${partes[0]}';
        compCtrl.text = '${partes[2]}-${partes[3]}';
        montCtrl.text = partes[5];
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ContaColors.navyCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('📷 Enviar Gasto / QR SUNAT al Contador', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 6),
              Text('Pega la lectura del código QR SUNAT o llena los datos para que tu contador lo contabilice al instante.', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7))),
              const SizedBox(height: 14),
              TextField(
                controller: qrCtrl,
                onChanged: parsearQr,
                style: const TextStyle(color: ContaColors.tealGlow, fontSize: 12),
                decoration: InputDecoration(
                  labelText: 'Código QR SUNAT (opcional — autocompleta)',
                  hintText: '20123456789|01|F001|00452|18.00|118.00|2026-05-10',
                  filled: true, fillColor: ContaColors.navyDeep,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: compCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(labelText: 'Comprobante (F001-123)', filled: true, fillColor: ContaColors.navyDeep, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: montCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: ContaColors.tealGlow, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(labelText: 'Total S/', filled: true, fillColor: ContaColors.navyDeep, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: provCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(labelText: 'Proveedor / RUC', filled: true, fillColor: ContaColors.navyDeep, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notaCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(labelText: 'Nota para tu contador (Ej: Almuerzo clientes)', filled: true, fillColor: ContaColors.navyDeep, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.send_rounded),
                label: const Text('Enviar al Buzón de mi Contador', style: TextStyle(fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(backgroundColor: ContaColors.orangeAcc, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: () async {
                  final empId = int.tryParse('${_empresaActiva?['id'] ?? 1}') ?? 1;
                  final monto = double.tryParse(montCtrl.text) ?? 0;
                  if (compCtrl.text.isEmpty || provCtrl.text.isEmpty || monto <= 0) return;
                  final msg = await ApiService.enviarGastoRemoto(
                    empresaId: empId,
                    comprobante: compCtrl.text,
                    proveedor: provCtrl.text,
                    monto: monto,
                    qrRaw: qrCtrl.text,
                    nota: notaCtrl.text,
                  );
                  if (!mounted) return;
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ $msg'), backgroundColor: ContaColors.tealMain));
                  _cargarTodo();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final empId = int.tryParse('${_empresaActiva?['id'] ?? 1}') ?? 1;

    final tabs = [
      InicioTab(
        empresa: _empresaActiva,
        periodo: _periodo,
        liquidacion: _liquidacion,
        resumenApp: _resumenApp,
        onRefresh: _cargarTodo,
        onIrAMiEstudio: () => setState(() => _tabIndex = 3),
      ),
      ComprobantesTab(
        ventas: _ventas,
        compras: _compras,
        buzonGastos: (_resumenApp['buzon_gastos'] as List<dynamic>?) ?? [],
        onEnviarGasto: _abrirModalEnviarGasto,
      ),
      FinanzasTab(
        empresaId: empId,
        periodo: _periodo,
        pyg: _pyg,
        resumenApp: _resumenApp,
      ),
      MiEstudioTab(
        empresa: _empresaActiva,
        estudio: (_resumenApp['estudio'] as Map<String, dynamic>?) ?? {},
      ),
      PerfilTab(
        empresa: _empresaActiva,
        empresas: _empresas,
        onCambiarEmpresa: (emp) {
          setState(() => _empresaActiva = emp);
          _cargarTodo();
        },
        onToggleTheme: widget.onToggleTheme,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                children: [
                  TextSpan(text: 'conta'),
                  TextSpan(text: '.com.pe', style: TextStyle(color: ContaColors.tealGlow)),
                ],
              ),
            ),
            Text(
              (_empresaActiva?['razon_social'] ?? 'Mi Empresa').toString(),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: ContaColors.tealGlow),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _periodo,
              dropdownColor: ContaColors.navyCard,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: ContaColors.orangeAcc),
              items: _periodos.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() => _periodo = v);
                  _cargarTodo();
                }
              },
            ),
          ),
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _cargarTodo),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator(color: ContaColors.tealGlow))
          : RefreshIndicator(onRefresh: _cargarTodo, color: ContaColors.tealGlow, child: tabs[_tabIndex]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirModalEnviarGasto,
        backgroundColor: ContaColors.orangeAcc,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: const Text('Enviar Gasto', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        indicatorColor: ContaColors.tealBright.withOpacity(0.22),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded, color: ContaColors.tealGlow), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded, color: ContaColors.tealGlow), label: 'Facturas'),
          NavigationDestination(icon: Icon(Icons.auto_graph_outlined), selectedIcon: Icon(Icons.auto_graph_rounded, color: ContaColors.tealGlow), label: 'Finanzas'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet_rounded, color: ContaColors.tealGlow), label: 'Mi Estudio'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded, color: ContaColors.tealGlow), label: 'Perfil'),
        ],
      ),
    );
  }
}