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

    if (!mounted) return;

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

    await DatabaseHelper.instance.insertProduccion({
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

  Widget encabezado() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.deepOrange.shade600,
            Colors.orange.shade400,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bar_chart,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Registro de Producción',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Registra la producción de miel por especie.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget campo({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: child,
    );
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
        backgroundColor: const Color(0xFFF6F8F7),
        appBar: AppBar(title: const Text('Producción')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (especies.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF6F8F7),
        appBar: AppBar(title: const Text('Producción')),
        body: const Center(
          child: Text('Debe registrar al menos una especie primero'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      appBar: AppBar(
        title: const Text('Producción'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            encabezado(),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  campo(
                    child: DropdownButtonFormField<int>(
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
                  ),
                  campo(
                    child: TextFormField(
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
                          return 'Número inválido';
                        }
                        return null;
                      },
                    ),
                  ),
                  campo(
                    child: TextFormField(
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
                          return 'Número inválido';
                        }
                        return null;
                      },
                    ),
                  ),
                  campo(
                    child: TextFormField(
                      controller: observacionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Observación',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: guardarProduccion,
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar producción'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
