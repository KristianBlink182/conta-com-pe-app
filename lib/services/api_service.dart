import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://conta.com.pe/api';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token_cliente');
  }

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'email': email.trim(), 'password': password}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200 && (data['token'] != null || data['access_token'] != null)) {
      final tok = (data['token'] ?? data['access_token']).toString();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token_cliente', tok);
      try {
        final rMe = await http.get(
          Uri.parse('$baseUrl/mi-perfil-auth'),
          headers: {'Authorization': 'Bearer $tok', 'Accept': 'application/json'},
        );
        if (rMe.statusCode == 200) {
          final me = jsonDecode(rMe.body);
          await prefs.setString('user_name', (me['name'] ?? 'Gerente').toString());
          await prefs.setString('user_email', (me['email'] ?? email).toString());
        }
      } catch (_) {}
      return {'ok': true, 'data': data};
    }
    return {'ok': false, 'mensaje': data['message'] ?? data['mensaje'] ?? 'Credenciales incorrectas'};
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token_cliente');
  }

  static Future<List<dynamic>> getEmpresas() async {
    final res = await http.get(Uri.parse('$baseUrl/empresas'), headers: await _headers());
    if (res.statusCode == 200) return jsonDecode(res.body) as List<dynamic>;
    return [];
  }

  static Future<Map<String, dynamic>> getLiquidacion(int empresaId, String periodo) async {
    final res = await http.get(Uri.parse('$baseUrl/dashboard/liquidacion?empresa_id=$empresaId&periodo=$periodo'), headers: await _headers());
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    return {};
  }

  static Future<Map<String, dynamic>> getResumenApp(int empresaId, String periodo) async {
    final res = await http.get(Uri.parse('$baseUrl/app-cliente/resumen?empresa_id=$empresaId&periodo=$periodo'), headers: await _headers());
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    return {};
  }

  static Future<List<dynamic>> getVentas(int empresaId, String periodo) async {
    final res = await http.get(Uri.parse('$baseUrl/ventas?empresa_id=$empresaId&periodo=$periodo'), headers: await _headers());
    if (res.statusCode == 200) return jsonDecode(res.body) as List<dynamic>;
    return [];
  }

  static Future<List<dynamic>> getCompras(int empresaId, String periodo) async {
    final res = await http.get(Uri.parse('$baseUrl/compras?empresa_id=$empresaId&periodo=$periodo'), headers: await _headers());
    if (res.statusCode == 200) return jsonDecode(res.body) as List<dynamic>;
    return [];
  }

  static Future<Map<String, dynamic>> getEstadoResultados(int empresaId, String periodo) async {
    final res = await http.get(Uri.parse('$baseUrl/reportes/estado-resultados?empresa_id=$empresaId&periodo=$periodo'), headers: await _headers());
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    return {};
  }

  static Future<String> aprobarDeclaracion(int empresaId, String periodo, String decision, String comentario) async {
    final res = await http.post(
      Uri.parse('$baseUrl/app-cliente/aprobar-declaracion'),
      headers: await _headers(),
      body: jsonEncode({'empresa_id': empresaId, 'periodo': periodo, 'decision': decision, 'comentario': comentario}),
    );
    final data = jsonDecode(res.body);
    return (data['mensaje'] ?? 'Respuesta registrada').toString();
  }

  // SUBIDA REAL DE COMPROBANTE + FOTO DESDE CÁMARA / GALERÍA
  static Future<String> enviarGastoRemoto({
    required int empresaId,
    required String comprobante,
    required String proveedor,
    required double monto,
    String qrRaw = '',
    String nota = '',
    File? foto,
  }) async {
    final token = await getToken();
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/app-cliente/enviar-gasto'));
    req.headers['Accept'] = 'application/json';
    if (token != null) req.headers['Authorization'] = 'Bearer $token';

    req.fields['empresa_id'] = empresaId.toString();
    req.fields['comprobante'] = comprobante;
    req.fields['proveedor'] = proveedor;
    req.fields['monto'] = monto.toStringAsFixed(2);
    req.fields['qr_raw'] = qrRaw;
    req.fields['nota'] = nota;

    if (foto != null) {
      req.files.add(await http.MultipartFile.fromPath('foto', foto.path));
    }

    final streamed = await req.send();
    final body = await streamed.stream.bytesToString();
    try {
      final data = jsonDecode(body);
      return (data['mensaje'] ?? data['message'] ?? 'Comprobante enviado').toString();
    } catch (_) {
      return streamed.statusCode < 300 ? 'Comprobante enviado al contador' : 'Error al enviar comprobante';
  }
}
  // LECTURA AUTOMÁTICA DE FOTO CON GEMINI VISION (EN BACKEND LARAVEL)
  static Future<Map<String, dynamic>> leerComprobanteIa(File foto) async {
    try {
      final token = await getToken();
      final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/app-cliente/leer-comprobante-ia'));
      req.headers['Accept'] = 'application/json';
      if (token != null) req.headers['Authorization'] = 'Bearer $token';
      req.files.add(await http.MultipartFile.fromPath('foto', foto.path));

      final streamed = await req.send().timeout(const Duration(seconds: 30));
      final body = await streamed.stream.bytesToString();
      final data = jsonDecode(body);
      if (streamed.statusCode == 200 && data is Map && data['ok'] == true && data['datos'] is Map) {
        return {'ok': true, 'datos': Map<String, dynamic>.from(data['datos'])};
      }
      return {'ok': false, 'mensaje': (data is Map ? (data['mensaje'] ?? 'No se pudo leer la foto') : 'Error de lectura').toString()};
    } catch (_) {
      return {'ok': false, 'mensaje': 'No se pudo leer automáticamente. Puedes llenar los datos o enviar solo la foto.'};
    }
  }

  // SUBIDA REAL DE VOUCHER DE PAGO (YAPE / PLIN / BANCO) AL ESTUDIO CONTABLE
  static Future<String> enviarVoucherEstudio({
    required int empresaId,
    required String periodo,
    required double monto,
    required String medio,
    String nota = '',
    File? foto,
  }) async {
    final token = await getToken();
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/app-cliente/enviar-voucher-estudio'));
    req.headers['Accept'] = 'application/json';
    if (token != null) req.headers['Authorization'] = 'Bearer $token';

    req.fields['empresa_id'] = empresaId.toString();
    req.fields['periodo'] = periodo;
    req.fields['monto'] = monto.toStringAsFixed(2);
    req.fields['medio'] = medio;
    req.fields['nota'] = nota;

    if (foto != null) {
      req.files.add(await http.MultipartFile.fromPath('foto', foto.path));
    }

    final streamed = await req.send();
    final body = await streamed.stream.bytesToString();
    try {
      final data = jsonDecode(body);
      return (data['mensaje'] ?? data['message'] ?? 'Constancia enviada').toString();
    } catch (_) {
      return streamed.statusCode < 300 ? 'Constancia enviada al estudio' : 'Error al enviar constancia';
    }
  }
}