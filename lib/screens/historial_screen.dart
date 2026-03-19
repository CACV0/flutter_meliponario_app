import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  List<Map<String, dynamic>> especies = [];
  List<Map<String, dynamic>> producciones = [];
  int? especieSeleccionadaId;
  Map<String, dynamic>? especieSeleccionada;
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarEspecies();
  }

  Future<void> cargarEspecies() async {
    final data = await DatabaseHelper.instance.getEspecies();

    setState(() {
      especies = data;
      cargando = false;
    });
  }

  Future<void> cargarHistorial(int especieId) async {
    final especie = await DatabaseHelper.instance.getEspeciePorId(especieId);
    final data = await DatabaseHelper.instance.getProduccionPorEspecie(especieId);

    setState(() {
      especieSeleccionadaId = especieId;
      especieSeleccionada = especie;
      producciones = data;
    });
  }

  String formatearFecha(String iso) {
    try {
      final fecha = DateTime.parse(iso).toLocal();
      final dia = fecha.day.toString().padLeft(2, '0');
      final mes = fecha.month.toString().padLeft(2, '0');
      final anio = fecha.year.toString();

      int hora = fecha.hour;
      final minuto = fecha.minute.toString().padLeft(2, '0');
      final periodo = hora >= 12 ? 'p. m.' : 'a. m.';

      hora = hora % 12;
      if (hora == 0) hora = 12;

      return '$dia/$mes/$anio - $hora:$minuto $periodo';
    } catch (_) {
      return iso;
    }
  }

  Widget tarjetaDato(String titulo, String valor) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 15),
          children: [
            TextSpan(
              text: '$titulo: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: valor),
          ],
        ),
      ),
    );
  }

  Widget buildInfoEspecie() {
    if (especieSeleccionada == null) return const SizedBox();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información de la especie',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            tarjetaDato('Nombre', especieSeleccionada?['nombre'] ?? ''),
            tarjetaDato(
              'Nombre científico',
              especieSeleccionada?['nombre_cientifico'] ?? '',
            ),
            tarjetaDato('Tipo', especieSeleccionada?['tipo'] ?? ''),
            if ((especieSeleccionada?['observacion'] ?? '')
                .toString()
                .trim()
                .isNotEmpty)
              tarjetaDato(
                'Observación general',
                especieSeleccionada?['observacion'] ?? '',
              ),
          ],
        ),
      ),
    );
  }

  Widget buildHistorial() {
    if (especieSeleccionadaId == null) {
      return const Center(
        child: Text('Selecciona una especie para ver su historial'),
      );
    }

    if (producciones.isEmpty) {
      return const Center(
        child: Text('Esta especie aún no tiene registros de producción'),
      );
    }

    return ListView.builder(
      itemCount: producciones.length,
      itemBuilder: (context, index) {
        final item = producciones[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Registro ${index + 1}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text('Producción: ${item['produccion_kg']} kg'),
                Text('Colmenas: ${item['colmenas']}'),
                Text('Fecha: ${formatearFecha(item['creada_en'] ?? '')}'),
                if ((item['observacion'] ?? '').toString().trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('Observación: ${item['observacion']}'),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return Scaffold(
        appBar: AppBar(title: const Text('Historial')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (especies.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Historial')),
        body: const Center(
          child: Text('Primero debes registrar al menos una especie'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              value: especieSeleccionadaId,
              decoration: const InputDecoration(
                labelText: 'Seleccionar especie',
                border: OutlineInputBorder(),
              ),
              items: especies.map((e) {
                return DropdownMenuItem<int>(
                  value: e['id'] as int,
                  child: Text(e['nombre'] ?? ''),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  cargarHistorial(value);
                }
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: especieSeleccionadaId == null
                  ? buildHistorial()
                  : Column(
                      children: [
                        buildInfoEspecie(),
                        Expanded(child: buildHistorial()),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
