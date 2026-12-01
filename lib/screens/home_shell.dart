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
        empresaId: empId,
        ventas: _ventas,
        compras: _compras,
        buzonGastos: (_resumenApp['buzon_gastos'] as List<dynamic>?) ?? [],
        onRefresh: _cargarTodo,
      ),
      FinanzasTab(
        pyg: _pyg,
        resumenApp: _resumenApp,
        liquidacion: _liquidacion,
      ),
      MiEstudioTab(
        empresaId: empId,
        empresa: _empresaActiva,
        estudio: (_resumenApp['estudio'] as Map<String, dynamic>?) ?? {},
        onRefresh: _cargarTodo,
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        indicatorColor: ContaColors.tealBright.withOpacity(0.22),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded, color: ContaColors.tealGlow), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.document_scanner_outlined), selectedIcon: Icon(Icons.document_scanner_rounded, color: ContaColors.tealGlow), label: 'Comprob.'),
          NavigationDestination(icon: Icon(Icons.auto_graph_outlined), selectedIcon: Icon(Icons.auto_graph_rounded, color: ContaColors.tealGlow), label: 'Finanzas'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet_rounded, color: ContaColors.tealGlow), label: 'Mi Estudio'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded, color: ContaColors.tealGlow), label: 'Perfil'),
        ],
      ),
    );
  }
}