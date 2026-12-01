import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';

class MiEstudioTab extends StatefulWidget {
  final int empresaId;
  final Map<String, dynamic>? empresa;
  final Map<String, dynamic> estudio;
  final Future<void> Function() onRefresh;

  const MiEstudioTab({super.key, required this.empresaId, required this.empresa, required this.estudio, required this.onRefresh});

  @override
  State<MiEstudioTab> createState() => _MiEstudioTabState();
}

class _MiEstudioTabState extends State<MiEstudioTab> {
  final ImagePicker _picker = ImagePicker();

  void _copiar(String etiqueta, String valor) {
    Clipboard.setData(ClipboardData(text: valor));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: ContaColors.tealMain, content: Text('✅ $etiqueta copiado: $valor')));
  }

  void _abrirModalSubirVoucher(double montoSugerido) {
    final perCtrl = TextEditingController(text: 'Mensualidad Actual');
    final monCtrl = TextEditingController(text: montoSugerido > 0 ? montoSugerido.toStringAsFixed(2) : '');
    String medio = 'Yape';
    File? fotoVoucher;
    bool enviando = false;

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
                const Text('📤 Enviar Constancia de Pago al Estudio', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 6),
                Text('Adjunta la captura de tu Yape, Plin o transferencia bancaria para que el estudio verifique tu pago.', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7))),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.photo_library_rounded, color: ContaColors.tealGlow),
                        label: const Text('Captura Galería', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: ContaColors.tealGlow), padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          final x = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
                          if (x != null) setModalState(() => fotoVoucher = File(x.path));
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.camera_alt_rounded, color: ContaColors.orangeAcc),
                        label: const Text('Tomar Foto', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: ContaColors.orangeAcc), padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          final x = await _picker.pickImage(source: ImageSource.camera, imageQuality: 75);
                          if (x != null) setModalState(() => fotoVoucher = File(x.path));
                        },
                      ),
                    ),
                  ],
                ),
                if (fotoVoucher != null) ...[
                  const SizedBox(height: 12),
                  ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(fotoVoucher!, height: 150, width: double.infinity, fit: BoxFit.cover)),
                ],
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: medio,
                  dropdownColor: ContaColors.navyDeep,
                  decoration: InputDecoration(labelText: 'Medio de Pago', filled: true, fillColor: ContaColors.navyDeep, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
                  items: ['Yape', 'Plin', 'Transferencia BCP', 'Transferencia BBVA', 'Interbank / CCI']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(color: Colors.white)))).toList(),
                  onChanged: (v) { if (v != null) setModalState(() => medio = v); },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: perCtrl, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Mes / Periodo', filled: true, fillColor: ContaColors.navyDeep, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)))),
                    const SizedBox(width: 10),
                    Expanded(child: TextField(controller: monCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: const TextStyle(color: ContaColors.tealGlow, fontWeight: FontWeight.bold), decoration: InputDecoration(labelText: 'Monto S/', filled: true, fillColor: ContaColors.navyDeep, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)))),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: enviando ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check_circle_rounded),
                  label: Text(enviando ? 'Enviando voucher...' : 'Enviar Voucher al Estudio', style: const TextStyle(fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(backgroundColor: ContaColors.tealMain, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  onPressed: enviando ? null : () async {
                    final m = double.tryParse(monCtrl.text) ?? 0;
                    if (m <= 0) return;
                    setModalState(() => enviando = true);
                    final msg = await ApiService.enviarVoucherEstudio(
                      empresaId: widget.empresaId,
                      periodo: perCtrl.text.trim(),
                      monto: m,
                      medio: medio,
                      foto: fotoVoucher,
                    );
                    if (!mounted) return;
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ $msg'), backgroundColor: ContaColors.tealMain));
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
    final est     = widget.estudio;
    final nombre  = (est['nombre'] ?? 'Tu Estudio Contable').toString();
    final wsp     = (est['whatsapp'] ?? '').toString();
    final yapeNum = (est['yape_numero'] ?? '').toString();
    final yapeTit = (est['yape_titular'] ?? '').toString();
    final plinNum = (est['plin_numero'] ?? '').toString();
    final plinTit = (est['plin_titular'] ?? '').toString();
    final cuentas = (est['cuentas'] as List<dynamic>?) ?? [];
    final cuotas  = (est['mensualidades'] as List<dynamic>?) ?? [];
    final vouchers = (est['vouchers'] as List<dynamic>?) ?? [];

    final deudaTotal = cuotas
        .where((c) => (c['estado'] ?? '').toString().toUpperCase() != 'PAGADO')
        .fold<double>(0, (s, c) => s + ((c['monto'] ?? 0) as num).toDouble());

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // 1. RESUMEN REAL DE HONORARIOS PENDIENTES
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: deudaTotal > 0 ? [const Color(0xFF9A3412), ContaColors.orangeAcc] : [ContaColors.navyBrand, ContaColors.tealMain],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nombre.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white70)),
              const SizedBox(height: 8),
              Text(deudaTotal > 0 ? 'S/ ${deudaTotal.toStringAsFixed(2)}' : '¡Estás al día!', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white)),
              Text(deudaTotal > 0 ? 'Honorarios contables pendientes de pago' : 'Sin mensualidades pendientes registradas', style: const TextStyle(fontSize: 12, color: Colors.white)),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _abrirModalSubirVoucher(deudaTotal),
                  icon: const Icon(Icons.upload_rounded, size: 18),
                  label: const Text('Subir Foto de Pago (Yape / Banco)', style: TextStyle(fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: ContaColors.navyBrand, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. BILLETERAS YAPE / PLIN REALES DEL ESTUDIO
        if (yapeNum.isNotEmpty || plinNum.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📱 Billeteras Digitales del Estudio', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 8),
                  if (yapeNum.isNotEmpty)
                    ListTile(
                      dense: true, contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(backgroundColor: Color(0xFF742284), child: Text('Y', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
                      title: Text('Yape: $yapeNum', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(yapeTit.isNotEmpty ? yapeTit : nombre, style: const TextStyle(fontSize: 11)),
                      trailing: IconButton(icon: const Icon(Icons.copy_rounded, color: ContaColors.tealGlow), onPressed: () => _copiar('Yape', yapeNum)),
                    ),
                  if (plinNum.isNotEmpty)
                    ListTile(
                      dense: true, contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(backgroundColor: Color(0xFF00BFA5), child: Text('P', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
                      title: Text('Plin: $plinNum', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(plinTit.isNotEmpty ? plinTit : nombre, style: const TextStyle(fontSize: 11)),
                      trailing: IconButton(icon: const Icon(Icons.copy_rounded, color: ContaColors.tealGlow), onPressed: () => _copiar('Plin', plinNum)),
                    ),
                ],
              ),
            ),
          ),

        // 3. CUENTAS BANCARIAS REALES DEL ESTUDIO
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🏦 Cuentas Bancarias Oficiales', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 8),
                if (cuentas.isEmpty && yapeNum.isEmpty && plinNum.isEmpty)
                  const Text('Tu estudio contable aún no ha configurado sus cuentas de pago desde su panel web.', style: TextStyle(fontSize: 12, color: Colors.grey))
                else
                  ...cuentas.map((c) => ListTile(
                        dense: true, contentPadding: EdgeInsets.zero,
                        title: Text('${c['banco']} (${c['moneda']})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text('Cta: ${c['numero']}\n${(c['cci'] ?? '').toString().isNotEmpty ? 'CCI: ${c['cci']}' : ''}', style: const TextStyle(fontSize: 11)),
                        trailing: IconButton(
                          icon: const Icon(Icons.copy_rounded, color: ContaColors.tealGlow),
                          onPressed: () => _copiar('${c['banco']}', '${c['numero']}${(c['cci'] ?? '').toString().isNotEmpty ? ' / CCI: ${c['cci']}' : ''}'),
                        ),
                      )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 4. HISTORIAL REAL DE MENSUALIDADES
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('📅 Honorarios Mensuales', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 8),
                if (cuotas.isEmpty)
                  const Text('Sin mensualidades pendientes registradas por tu estudio.', style: TextStyle(fontSize: 12, color: Colors.grey))
                else
                  ...cuotas.map((c) {
                    final pagado = (c['estado'] ?? '').toString().toUpperCase() == 'PAGADO';
                    return ListTile(
                      dense: true, contentPadding: EdgeInsets.zero,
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

        if (vouchers.isNotEmpty) ...[
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🧾 Constancias Enviadas', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ...vouchers.map((v) => ListTile(
                        dense: true, contentPadding: EdgeInsets.zero,
                        title: Text('${v['periodo']} • ${v['medio']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                        subtitle: Text('${v['fecha']} • ${v['estado']}', style: const TextStyle(fontSize: 11, color: ContaColors.tealGlow)),
                        trailing: Text('S/ ${((v['monto'] ?? 0) as num).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      )),
                ],
              ),
            ),
          ),
        ],

        if (wsp.isNotEmpty) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _copiar('WhatsApp del Estudio', wsp),
            icon: const Icon(Icons.phone_in_talk_rounded, color: ContaColors.tealGlow),
            label: Text('Copiar WhatsApp del Estudio ($wsp)', style: const TextStyle(fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 13), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          ),
        ],
      ],
    );
  }
}