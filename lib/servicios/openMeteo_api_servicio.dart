// lib/servicios/openMeteo_api_servicio.dart

import 'dart:convert';
import 'package:calculadora_calidad_aire/modelos/registro_calidad.dart';
import 'package:http/http.dart' as http;

class OpenMeteoApiServicio {
  static const String _urlBase =
      "https://air-quality-api.open-meteo.com/v1/air-quality";

  /// Consulta la API de Open-Meteo y devuelve un objeto [RegistroCalidad].
  Future<RegistroCalidad> obtenerCalidadAire(
    double latitud,
    double longitud,
    DateTime fecha,
  ) async {
    // Convertimos la fecha al formato YYYY-MM-DD
    final String fechaTexto =
        "${fecha.year.toString().padLeft(4, '0')}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}";

    // Construimos la URL con los parámetros solicitados
    final Uri url = Uri.parse(
      "$_urlBase?latitude=$latitud&longitude=$longitud&hourly=pm2_5&start_date=$fechaTexto&end_date=$fechaTexto",
    );

    try {
      // Hacemos la solicitud HTTP GET
      final respuesta = await http.get(url);

      if (respuesta.statusCode == 200) {
        // Decodificamos el JSON y lo convertimos a nuestro modelo
        final Map<String, dynamic> datos = jsonDecode(respuesta.body);
        final registro = RegistroCalidad.fromJson(datos);
        return registro;
      } else {
        print(
          "⚠️ Error HTTP ${respuesta.statusCode}: ${respuesta.reasonPhrase}",
        );
        throw Exception(
          "Error al obtener los datos de calidad del aire (Código: ${respuesta.statusCode})",
        );
      }
    } catch (e) {
      print("❌ Error al conectar con Open-Meteo: $e");
      throw Exception("No se pudo obtener la calidad del aire.");
    }
  }

  /// Calcula el promedio diario de PM2.5 usando los datos de la API.
  Future<double> calcularPromedioDiario(
    double latitud,
    double longitud,
    DateTime fecha,
  ) async {
    final registro = await obtenerCalidadAire(latitud, longitud, fecha);
    return registro.promedioPm25();
  }

  /// Calcula el índice de exposición total (PM2.5 × horas exposición)
  /// y devuelve también el nivel de riesgo.
  Future<Map<String, dynamic>> calcularIndiceExposicion(
    double latitud,
    double longitud,
    DateTime fecha,
    double horasExposicion,
  ) async {
    final registro = await obtenerCalidadAire(latitud, longitud, fecha);
    final promedio = registro.promedioPm25();
    final indice = registro.indiceExposicion(horasExposicion);
    final riesgo = registro.nivelRiesgo(indice);

    return {
      "promedio_pm25": promedio,
      "indice_exposicion": indice,
      "nivel_riesgo": riesgo,
    };
  }
}
