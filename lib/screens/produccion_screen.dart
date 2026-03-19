import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class ProduccionScreen extends StatefulWidget {
  const ProduccionScreen({super.key});

  @override
  State<ProduccionScreen> createState() => _ProduccionScreenState();
}

class _ProduccionScreenState extends State<ProduccionScreen> {
  List<Map<String, dynamic>> especies = [];
  int? especieSeleccionadaId;

  final produccionController = TextEditingController();
  final colmenasController = TextEditingController();
  final observacionController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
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

  Future<void> guardarProduccion() async {
    if (!_formKey.currentState!.validate()) return;

    if (especieSeleccionadaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe seleccionar una especie')),
      );
      return;
    }

    final db = await DatabaseHelper.instance.database;

    await db.insert('produccion', {
      'especie_id': especieSeleccionadaId,
      'produccion_kg': double.parse(produccionController.text.trim()),
      'colmenas': int.parse(colmenasController.text.trim()),
      'observacion': observacionController.text.trim(),
      'creada_en': DateTime.now().toIso8601String(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producción registrada correctamente')),
    );

    produccionController.clear();
    colmenasController.clear();
    observacionController.clear();

    setState(() {
      especieSeleccionadaId = null;
    });
  }

  @override
  void dispose() {
    produccionController.dispose();
    colmenasController.dispose();
    observacionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return Scaffold(
        appBar: AppBar(title: const Text('Producción')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (especies.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Producción')),
        body: const Center(
          child: Text('Debe registrar al menos una especie primero'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Producción'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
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
                  setState(() {
                    especieSeleccionadaId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Seleccione una especie';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: produccionController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Producción (kg)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Campo obligatorio';
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return 'Ingrese un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: colmenasController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Número de colmenas',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Campo obligatorio';
                  }
                  if (int.tryParse(value.trim()) == null) {
                    return 'Ingrese un número entero válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: observacionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Observación',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: guardarProduccion,
                child: const Text('Guardar producción'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
