// lib/servicios/servicio_calidad.dart

import 'dart:convert';
import 'package:calculadora_calidad_aire/modelos/registro_calidad.dart';
import 'package:flutter/services.dart';

class ServicioCalidad {
  /// Carga el archivo JSON local y retorna un objeto [RegistroCalidad].
  Future<RegistroCalidad> cargarRegistroCalidad() async {
    try {
      // Cargar el contenido del archivo JSON desde assets
      final String contenidoArchivo = await rootBundle.loadString(
        'assets/datos/registro_clima.json',
      );

      // Decodificar el contenido del archivo a un mapa
      final Map<String, dynamic> datosJson = jsonDecode(contenidoArchivo);

      // Convertir el mapa a un objeto RegistroCalidad usando el modelo
      final registro = RegistroCalidad.fromJson(datosJson);

      return registro;
    } catch (e) {
      print('❌ Error al cargar el registro de calidad del aire: $e');
      throw Exception('No se pudo cargar el registro de calidad del aire');
    }
  }
}
