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
  static const List<String> _mesesCortos = [
    'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
    'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
  ];

  static String _periodoActual() {
    final now = DateTime.now();
    return '${now.year}${now.month.toString().padLeft(2, '0')}';
  }

  static String _etiquetaPeriodo(String per) {
    if (per.length != 6) return per;
    final y = per.substring(0, 4);
    final m = int.tryParse(per.substring(4, 6)) ?? 1;
    final idx = (m - 1).clamp(0, 11);
    return '${_mesesCortos[idx]} $y';
  }

  int _tabIndex = 0;
  bool _cargando = true;
  String _periodo = _periodoActual();
  List<dynamic> _empresas = [];
  Map<String, dynamic>? _empresaActiva;
  Map<String, dynamic> _liquidacion = {};
  Map<String, dynamic> _resumenApp = {};
  Map<String, dynamic> _pyg = {};
  List<dynamic> _ventas = [];
  List<dynamic> _compras = [];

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
    } catch (_) {
      // Silencio
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _abrirSelectorPeriodo() {
    int anioSel = int.tryParse(_periodo.substring(0, 4)) ?? DateTime.now().year;
    int mesSel = int.tryParse(_periodo.substring(4, 6)) ?? DateTime.now().month;

    showModalBottomSheet(
      context: context,
      backgroundColor: ContaColors.navyCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Seleccionar Periodo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left_rounded, color: Colors.white),
                          onPressed: () => setModalState(() => anioSel--),
                        ),
                        Text('$anioSel', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ContaColors.tealGlow)),
                        IconButton(
                          icon: const Icon(Icons.chevron_right_rounded, color: Colors.white),
                          onPressed: () => setModalState(() => anioSel++),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.1,
                  ),
                  itemCount: 12,
                  itemBuilder: (_, idx) {
                    final m = idx + 1;
                    final per = '$anioSel${m.toString().padLeft(2, '0')}';
                    final activo = per == _periodo;
                    final preSel = (m == mesSel && anioSel.toString() == _periodo.substring(0, 4));
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.pop(ctx);
                        if (per != _periodo) {
                          setState(() => _periodo = per);
                          _cargarTodo();
                        }
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: (activo || preSel) ? ContaColors.tealMain : ContaColors.navyDeep,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: (activo || preSel) ? ContaColors.tealGlow : Colors.white12),
                        ),
                        child: Text(
                          _mesesCortos[idx],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: (activo || preSel) ? FontWeight.w900 : FontWeight.w600,
                            color: (activo || preSel) ? Colors.white : Colors.white70,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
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
        title: Row(
          children: [
            Image.asset('assets/images/icono-conta.png', width: 28, height: 28),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                      children: [
                        TextSpan(text: 'Conta '),
                        TextSpan(text: 'Perú', style: TextStyle(color: ContaColors.tealGlow)),
                      ],
                    ),
                  ),
                  Text(
                    (_empresaActiva?['razon_social'] ?? 'Mi Empresa').toString(),
                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: ContaColors.tealGlow),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _abrirSelectorPeriodo,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ContaColors.navyCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ContaColors.tealGlow.withOpacity(0.45)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_month_rounded, size: 13, color: ContaColors.tealGlow),
                    const SizedBox(width: 5),
                    Text(_etiquetaPeriodo(_periodo), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: ContaColors.orangeAcc)),
                    const Icon(Icons.arrow_drop_down_rounded, size: 16, color: ContaColors.orangeAcc),
                  ],
                ),
              ),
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