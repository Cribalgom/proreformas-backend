import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Ajusta esta URL según tu entorno (10.0.2.2 para emulador Android, localhost para Windows/iOS/Web)
  static const String baseUrl = 'http://localhost:8000';

  static Future<bool> enviarContacto(Map<String, dynamic> datos) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/contacto'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(datos),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error en enviarContacto: $e');
      return false;
    }
  }

  static Future<bool> crearPresupuesto(Map<String, dynamic> datos) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/presupuestos'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(datos),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error en crearPresupuesto: $e');
      return false;
    }
  }

  static Future<List<dynamic>> obtenerServicios() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/servicios'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Error en obtenerServicios: $e');
    }
    return [];
  }

  static Future<List<dynamic>> obtenerProyectos() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/proyectos'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Error en obtenerProyectos: $e');
    }
    return [];
  }

  static Future<List<dynamic>> obtenerFotos(int idAlbum) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/proyectos/$idAlbum/fotos'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Error en obtenerFotos: $e');
    }
    return [];
  }
  static Future<List<dynamic>> obtenerConceptos() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/conceptos'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Error en obtenerConceptos: $e');
    }
    return [];
  }
}
