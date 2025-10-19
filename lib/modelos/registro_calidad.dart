class RegistroCalidad {
  final double latitude;
  final double longitude;
  final double? elevation;
  final String timezone;
  final List<String> time; // Lista de horas (strings ISO8601)
  final List<double> pm25; // Valores de concentración PM2.5

  RegistroCalidad({
    required this.latitude,
    required this.longitude,
    this.elevation,
    required this.timezone,
    required this.time,
    required this.pm25,
  });

  // Constructor desde JSON
  factory RegistroCalidad.fromJson(Map<String, dynamic> json) {
    final hourly = json['hourly'] as Map<String, dynamic>;
    return RegistroCalidad(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      elevation: json['elevation'] != null
          ? (json['elevation'] as num).toDouble()
          : null,
      timezone: json['timezone'] ?? '',
      time: List<String>.from(hourly['time']),
      pm25: List<dynamic>.from(
        hourly['pm2_5'],
      ).map((e) => e == null ? 0.0 : (e as num).toDouble()).toList(),
    );
  }

  // Método auxiliar: obtener el promedio diario de PM2.5
  double promedioPm25() {
    if (pm25.isEmpty) return 0.0;
    double suma = 0;
    int count = 0;
    for (var valor in pm25) {
      if (valor.isFinite) {
        suma += valor;
        count++;
      }
    }
    return count == 0 ? 0.0 : suma / count;
  }

  // Método auxiliar: calcular índice de exposición (PM2.5 × horas exposición)
  double indiceExposicion(double horasExposicion) {
    return promedioPm25() * horasExposicion;
  }

  // Método auxiliar: clasificar nivel de riesgo
  String nivelRiesgo(double indice) {
    if (indice < 100) return "Bajo";
    if (indice <= 200) return "Moderado";
    return "Alto";
  }
}
