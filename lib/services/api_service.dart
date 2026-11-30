import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // URL de Producción conta.com.pe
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
      if (data['user'] != null) {
        await prefs.setString('user_name', (data['user']['name'] ?? 'Gerente').toString());
        await prefs.setString('user_email', (data['user']['email'] ?? email).toString());
      }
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
    final res = await http.get(
      Uri.parse('$baseUrl/dashboard/liquidacion?empresa_id=$empresaId&periodo=$periodo'),
      headers: await _headers(),
    );
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    return {};
  }

  static Future<Map<String, dynamic>> getResumenApp(int empresaId, String periodo) async {
    final res = await http.get(
      Uri.parse('$baseUrl/app-cliente/resumen?empresa_id=$empresaId&periodo=$periodo'),
      headers: await _headers(),
    );
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    return {};
  }

  static Future<List<dynamic>> getVentas(int empresaId, String periodo) async {
    final res = await http.get(
      Uri.parse('$baseUrl/ventas?empresa_id=$empresaId&periodo=$periodo'),
      headers: await _headers(),
    );
    if (res.statusCode == 200) return jsonDecode(res.body) as List<dynamic>;
    return [];
  }

  static Future<List<dynamic>> getCompras(int empresaId, String periodo) async {
    final res = await http.get(
      Uri.parse('$baseUrl/compras?empresa_id=$empresaId&periodo=$periodo'),
      headers: await _headers(),
    );
    if (res.statusCode == 200) return jsonDecode(res.body) as List<dynamic>;
    return [];
  }

  static Future<Map<String, dynamic>> getEstadoResultados(int empresaId, String periodo) async {
    final res = await http.get(
      Uri.parse('$baseUrl/reportes/estado-resultados?empresa_id=$empresaId&periodo=$periodo'),
      headers: await _headers(),
    );
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    return {};
  }

  static Future<String> aprobarDeclaracion(int empresaId, String periodo, String decision, String comentario) async {
    final res = await http.post(
      Uri.parse('$baseUrl/app-cliente/aprobar-declaracion'),
      headers: await _headers(),
      body: jsonEncode({
        'empresa_id': empresaId,
        'periodo': periodo,
        'decision': decision,
        'comentario': comentario,
      }),
    );
    final data = jsonDecode(res.body);
    return (data['mensaje'] ?? 'Respuesta registrada').toString();
  }

  static Future<String> enviarGastoRemoto({
    required int empresaId,
    required String comprobante,
    required String proveedor,
    required double monto,
    String qrRaw = '',
    String nota = '',
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/app-cliente/enviar-gasto'),
      headers: await _headers(),
      body: jsonEncode({
        'empresa_id': empresaId,
        'comprobante': comprobante,
        'proveedor': proveedor,
        'monto': monto,
        'qr_raw': qrRaw,
        'nota': nota,
      }),
    );
    final data = jsonDecode(res.body);
    return (data['mensaje'] ?? 'Comprobante enviado').toString();
  }

  static Future<String> consultarCfoIa(int empresaId, String periodo, String pregunta) async {
    final res = await http.post(
      Uri.parse('$baseUrl/ia/consultar'),
      headers: await _headers(),
      body: jsonEncode({
        'empresa_id': empresaId,
        'periodo': periodo,
        'pregunta': pregunta,
      }),
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return (data['respuesta'] ?? data['mensaje'] ?? 'Consulta procesada').toString();
    }
    return 'No pude conectar con el asistente IA en este momento.';
  }
}