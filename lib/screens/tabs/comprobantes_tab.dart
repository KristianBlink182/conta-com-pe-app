import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';

class ComprobantesTab extends StatefulWidget {
  final int empresaId;
  final List<dynamic> ventas;
  final List<dynamic> compras;
  final List<dynamic> buzonGastos;
  final Future<void> Function() onRefresh;

  const ComprobantesTab({
    super.key,
    required this.empresaId,
    required this.ventas,
    required this.compras,
    required this.buzonGastos,
    required this.onRefresh,
  });

  @override
  State<ComprobantesTab> createState() => _ComprobantesTabState();
}

class _ComprobantesTabState extends State<ComprobantesTab> {
  int _sub = 2; // Muestra primero los Comprobantes Enviados al Contador (o Ventas/Compras)
  String _busqueda = '';
  final ImagePicker _picker = ImagePicker();

  void _abrirModalEnviarFoto() {
    final compCtrl = TextEditingController();
    final provCtrl = TextEditingController();
    final montCtrl = TextEditingController();
    final notaCtrl = TextEditingController();
    File? fotoElegida;
    bool enviando = false;
    bool leyendoIa = false;
    String estadoIa = '';

    Future<void> elegirYLeer(ImageSource src, StateSetter setModalState) async {
      final x = await _picker.pickImage(source: src, imageQuality: 80);
      if (x == null) return;
      final archivo = File(x.path);
      setModalState(() {
        fotoElegida = archivo;
        leyendoIa = true;
        estadoIa = 'Leyendo comprobante con IA...';
      });
      final res = await ApiService.leerComprobanteIa(archivo);
      if (!mounted) return;
      setModalState(() {
        leyendoIa = false;
        if (res['ok'] == true) {
          final d = Map<String, dynamic>.from(res['datos'] as Map);
          final comp = (d['comprobante'] ?? '').toString().trim();
          final prov = (d['proveedor'] ?? '').toString().trim();
          final ruc = (d['ruc'] ?? '').toString().trim();
          final monto = double.tryParse('${d['monto'] ?? 0}') ?? 0;
          final conc = (d['concepto'] ?? '').toString().trim();

          if (comp.isNotEmpty) compCtrl.text = comp;
          if (prov.isNotEmpty || ruc.isNotEmpty) {
            provCtrl.text = (prov.isNotEmpty && ruc.isNotEmpty) ? '$prov ($ruc)' : (prov.isNotEmpty ? prov : ruc);
          }
          if (monto > 0) montCtrl.text = monto.toStringAsFixed(2);
          if (conc.isNotEmpty) notaCtrl.text = conc;

          estadoIa = '✨ Datos detectados automáticamente. Revisa y envía.';
        } else {
          estadoIa = (res['mensaje'] ?? 'Completa manualmente o envía solo la foto.').toString();
        }
      });
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ContaColors.navyCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('📷 Enviar Comprobante con Foto al Contador', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 6),
                Text('Toma foto a tu factura o boleta, o elígela de tu galería. Tu contador la recibirá al instante en su panel.', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7))),
                const SizedBox(height: 14),

                // BOTONES CÁMARA / GALERÍA REALES + AUTO-LECTURA IA
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.camera_alt_rounded, color: ContaColors.tealGlow),
                        label: const Text('Tomar Foto', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: ContaColors.tealGlow), padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: leyendoIa ? null : () => elegirYLeer(ImageSource.camera, setModalState),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.photo_library_rounded, color: ContaColors.orangeAcc),
                        label: const Text('Galería', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: ContaColors.orangeAcc), padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: leyendoIa ? null : () => elegirYLeer(ImageSource.gallery, setModalState),
                      ),
                    ),
                  ],
                ),
                if (estadoIa.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: leyendoIa ? Colors.blueGrey.withOpacity(0.25) : (estadoIa.startsWith('✨') ? ContaColors.tealMain.withOpacity(0.22) : ContaColors.orangeAcc.withOpacity(0.18)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        if (leyendoIa) const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: ContaColors.tealGlow)),
                        if (leyendoIa) const SizedBox(width: 8),
                        Expanded(child: Text(estadoIa, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600))),
                      ],
                    ),
                  ),
                ],

                if (fotoElegida != null) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(fotoElegida!, height: 140, width: double.infinity, fit: BoxFit.cover),
                  ),
                ],
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: compCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(labelText: 'Serie-N° (F001-123)', filled: true, fillColor: ContaColors.navyDeep, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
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
                  decoration: InputDecoration(labelText: 'Proveedor o RUC', filled: true, fillColor: ContaColors.navyDeep, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notaCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(labelText: 'Concepto (Ej: Combustible / Mercadería)', filled: true, fillColor: ContaColors.navyDeep, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
                ),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  icon: enviando
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.cloud_upload_rounded),
                  label: Text(enviando ? 'Subiendo foto y datos...' : 'Enviar al Contador', style: const TextStyle(fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(backgroundColor: ContaColors.orangeAcc, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  onPressed: enviando ? null : () async {
                    final monto = double.tryParse(montCtrl.text) ?? 0;
                    if (fotoElegida == null && (compCtrl.text.trim().isEmpty || provCtrl.text.trim().isEmpty || monto <= 0)) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Toma una foto o completa Serie-N°, Proveedor y Total S/')));
                      return;
                    }
                    setModalState(() => enviando = true);
                    final msg = await ApiService.enviarGastoRemoto(
                      empresaId: widget.empresaId,
                      comprobante: compCtrl.text.trim(),
                      proveedor: provCtrl.text.trim(),
                      monto: monto,
                      nota: notaCtrl.text.trim(),
                      foto: fotoElegida,
                    );
                    if (!mounted) return;
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ $msg'), backgroundColor: ContaColors.tealMain));
                    setState(() => _sub = 2);
                    widget.onRefresh();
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
    final lista = _sub == 0 ? widget.ventas : (_sub == 1 ? widget.compras : widget.buzonGastos);
    final filtrados = lista.where((it) => it.toString().toLowerCase().contains(_busqueda.toLowerCase())).toList();

    return Column(
      children: [
        // BOTÓN INTEGRADO ARRIBA (NO FLOTA NI TAPA NINGUNA TARJETA)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _abrirModalEnviarFoto,
              icon: const Icon(Icons.camera_alt_rounded),
              label: const Text('Fotografiar / Enviar Comprobante al Contador', style: TextStyle(fontWeight: FontWeight.w800)),
              style: ElevatedButton.styleFrom(
                backgroundColor: ContaColors.orangeAcc,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: Row(
            children: [
              _chipBtn('Enviados (${widget.buzonGastos.length})', 2),
              const SizedBox(width: 8),
              _chipBtn('Ventas (${widget.ventas.length})', 0),
              const SizedBox(width: 8),
              _chipBtn('Compras (${widget.compras.length})', 1),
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
              ? const Center(child: Text('No hay comprobantes registrados en esta vista.', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  itemCount: filtrados.length,
                  itemBuilder: (_, i) {
                    final x = filtrados[i] as Map<String, dynamic>;
                    if (_sub == 2) {
                      final listo = (x['estado'] ?? '') == 'CONTABILIZADO';
                      final tieneFoto = (x['foto_url'] ?? '').toString().isNotEmpty;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: listo ? ContaColors.tealMain : ContaColors.orangeAcc,
                            child: Icon(tieneFoto ? Icons.photo_camera_rounded : Icons.receipt_rounded, color: Colors.white, size: 18),
                          ),
                          title: Text('${x['comprobante']} • ${x['proveedor']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text('${x['fecha']} • ${x['estado']}${tieneFoto ? ' • 📷 Foto adjunta' : ''}', style: TextStyle(fontSize: 11, color: listo ? ContaColors.tealGlow : ContaColors.orangeAcc)),
                          trailing: Text('S/ ${((x['monto'] ?? 0) as num).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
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
          decoration: BoxDecoration(color: active ? ContaColors.tealMain : Colors.white10, borderRadius: BorderRadius.circular(12)),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: active ? Colors.white : Colors.grey)),
        ),
      ),
    );
  }
}