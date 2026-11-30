import 'package:flutter/material.dart';
import '../../config/app_theme.dart';

class ComprobantesTab extends StatefulWidget {
  final List<dynamic> ventas;
  final List<dynamic> compras;
  final List<dynamic> buzonGastos;
  final VoidCallback onEnviarGasto;

  const ComprobantesTab({
    super.key,
    required this.ventas,
    required this.compras,
    required this.buzonGastos,
    required this.onEnviarGasto,
  });

  @override
  State<ComprobantesTab> createState() => _ComprobantesTabState();
}

class _ComprobantesTabState extends State<ComprobantesTab> {
  int _sub = 0; // 0 Ventas, 1 Compras, 2 Buzón Remoto
  String _busqueda = '';

  @override
  Widget build(BuildContext context) {
    final lista = _sub == 0 ? widget.ventas : (_sub == 1 ? widget.compras : widget.buzonGastos);
    final filtrados = lista.where((it) => it.toString().toLowerCase().contains(_busqueda.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              _chipBtn('Ventas (${widget.ventas.length})', 0),
              const SizedBox(width: 8),
              _chipBtn('Compras (${widget.compras.length})', 1),
              const SizedBox(width: 8),
              _chipBtn('Enviados (${widget.buzonGastos.length})', 2),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: TextField(
            onChanged: (v) => setState(() => _busqueda = v),
            decoration: InputDecoration(
              hintText: 'Buscar por serie E001/F001 o Razón Social...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(
          child: filtrados.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.receipt_long_rounded, size: 48, color: Colors.grey),
                      const SizedBox(height: 10),
                      const Text('No hay comprobantes en esta vista'),
                      if (_sub == 2) ...[
                        const SizedBox(height: 10),
                        ElevatedButton(onPressed: widget.onEnviarGasto, child: const Text('Enviar mi primer gasto / QR')),
                      ]
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 95),
                  itemCount: filtrados.length,
                  itemBuilder: (_, i) {
                    final x = filtrados[i] as Map<String, dynamic>;
                    if (_sub == 2) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const CircleAvatar(backgroundColor: ContaColors.orangeAcc, child: Icon(Icons.cloud_upload_rounded, color: Colors.white, size: 18)),
                          title: Text('${x['comprobante']} • ${x['proveedor']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text('${x['fecha']} • ${x['estado']}', style: const TextStyle(fontSize: 11, color: ContaColors.tealGlow)),
                          trailing: Text('S/ ${(x['monto'] ?? 0).toString()}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                        ),
                      );
                    }
                    final doc = '${x['serie'] ?? ''}-${x['numero'] ?? ''}';
                    final nom = (_sub == 0 ? x['cliente_razon_social'] : x['proveedor_razon_social']) ?? 'Entidad';
                    final fec = (x['fecha_emision'] ?? '').toString();
                    final tot = double.tryParse('${x['total'] ?? 0}') ?? 0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _sub == 0 ? ContaColors.tealMain : ContaColors.navyBrand,
                          child: Icon(_sub == 0 ? Icons.arrow_upward : Icons.arrow_downward, color: Colors.white, size: 18),
                        ),
                        title: Text(doc, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                        subtitle: Text('$nom\n${fec.length >= 10 ? fec.substring(0, 10) : fec}', style: const TextStyle(fontSize: 11)),
                        isThreeLine: true,
                        trailing: Text('S/ ${tot.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: _sub == 0 ? ContaColors.tealGlow : ContaColors.orangeAcc)),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _chipBtn(String label, int idx) {
    final active = _sub == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _sub = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? ContaColors.tealMain : Colors.white10,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: active ? Colors.white : Colors.grey)),
        ),
      ),
    );
  }
}