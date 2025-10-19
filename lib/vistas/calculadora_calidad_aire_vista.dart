// lib/vistas/calculadora_calidad_aire_vista.dart

import 'package:calculadora_calidad_aire/servicios/openMeteo_api_servicio.dart';
import 'package:calculadora_calidad_aire/servicios/servicio_calidad.dart';
import 'package:flutter/material.dart';

class CalculadoraCalidadAireVista extends StatefulWidget {
  const CalculadoraCalidadAireVista({super.key});

  @override
  State<CalculadoraCalidadAireVista> createState() =>
      _CalculadoraCalidadAireVistaState();
}

class _CalculadoraCalidadAireVistaState
    extends State<CalculadoraCalidadAireVista> {
  final _formKey = GlobalKey<FormState>();

  // Instancias de servicios
  final OpenMeteoApiServicio _apiServicio = OpenMeteoApiServicio();
  final ServicioCalidad _servicioLocal = ServicioCalidad();

  // Variables de estado
  DateTime _fechaSeleccionada = DateTime.now();
  double _horasExposicion = 0.0;
  String _resultado = "";
  bool _usandoApi = true;
  bool _cargando = false;

  // Lista de ciudades (simples)
  final List<Map<String, dynamic>> _ciudades = [
    {"nombre": "Bogotá", "lat": 4.7110, "lon": -74.0721},
    {"nombre": "Medellín", "lat": 6.2442, "lon": -75.5812},
    {"nombre": "Cali", "lat": 3.4516, "lon": -76.5320},
    {"nombre": "Barranquilla", "lat": 10.9639, "lon": -74.7964},
    {"nombre": "Cartagena", "lat": 10.3910, "lon": -75.4794},
  ];

  Map<String, dynamic>? _ciudadSeleccionada;

  /// Método para ejecutar el cálculo de la calidad del aire
  Future<void> _calcularCalidadAire() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _cargando = true;
      _resultado = "Calculando...";
    });

    try {
      double lat = _ciudadSeleccionada!["lat"];
      double lon = _ciudadSeleccionada!["lon"];

      double promedioPm25 = 0.0;
      double indiceExposicion = 0.0;
      String nivelRiesgo = "";

      if (_usandoApi) {
        // Consultar la API Open-Meteo
        final datos = await _apiServicio.calcularIndiceExposicion(
          lat,
          lon,
          _fechaSeleccionada,
          _horasExposicion,
        );
        promedioPm25 = datos["promedio_pm25"];
        indiceExposicion = datos["indice_exposicion"];
        nivelRiesgo = datos["nivel_riesgo"];
      } else {
        // Leer desde el archivo local
        final registro = await _servicioLocal.cargarRegistroCalidad();
        promedioPm25 = registro.promedioPm25();
        indiceExposicion = registro.indiceExposicion(_horasExposicion);
        nivelRiesgo = registro.nivelRiesgo(indiceExposicion);
      }

      setState(() {
        _resultado =
            '''
🌍 Ciudad: ${_ciudadSeleccionada!["nombre"]}
📅 Fecha: ${_fechaSeleccionada.toString().substring(0, 10)}
🕒 Horas exposición: $_horasExposicion
🌫️ Promedio PM2.5: ${promedioPm25.toStringAsFixed(2)} µg/m³
📈 Índice exposición: ${indiceExposicion.toStringAsFixed(2)}
⚠️ Nivel de riesgo: $nivelRiesgo
        ''';
      });
    } catch (e) {
      setState(() {
        _resultado = "❌ Error: $e";
      });
    } finally {
      setState(() {
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora de Calidad del Aire'),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<Map<String, dynamic>>(
                decoration: const InputDecoration(
                  labelText: "Selecciona una ciudad",
                  border: OutlineInputBorder(),
                ),
                initialValue: _ciudadSeleccionada,
                items: _ciudades.map((ciudad) {
                  return DropdownMenuItem<Map<String, dynamic>>(
                    value: ciudad,
                    child: Text(ciudad["nombre"]),
                  );
                }).toList(),
                onChanged: (ciudad) {
                  setState(() {
                    _ciudadSeleccionada = ciudad;
                  });
                },
                validator: (ciudad) =>
                    ciudad == null ? "Debe seleccionar una ciudad" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Fecha de consulta",
                  border: OutlineInputBorder(),
                ),
                controller: TextEditingController(
                  text: _fechaSeleccionada.toString().substring(0, 10),
                ),
                onTap: () async {
                  final seleccion = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    initialDate: _fechaSeleccionada,
                  );
                  if (seleccion != null) {
                    setState(() {
                      _fechaSeleccionada = seleccion;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Horas de exposición (0–24)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (valor) {
                  _horasExposicion = double.tryParse(valor) ?? 0.0;
                },
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return "Ingrese las horas de exposición";
                  }
                  final horas = double.tryParse(valor);
                  if (horas == null || horas <= 0 || horas > 24) {
                    return "Ingrese un valor entre 1 y 24";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text("Usar API Open-Meteo"),
                subtitle: const Text(
                  "Si está desactivado, se usa el archivo local JSON",
                ),
                value: _usandoApi,
                onChanged: (valor) {
                  setState(() {
                    _usandoApi = valor;
                  });
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _cargando ? null : _calcularCalidadAire,
                icon: const Icon(Icons.air),
                label: const Text("Calcular Calidad del Aire"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 24),
              if (_cargando)
                const Center(child: CircularProgressIndicator())
              else
                Card(
                  color: Colors.grey[100],
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      _resultado,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
