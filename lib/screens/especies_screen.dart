import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../database/database_helper.dart';

class EspeciesScreen extends StatefulWidget {
  const EspeciesScreen({super.key});

  @override
  State<EspeciesScreen> createState() => _EspeciesScreenState();
}

class _EspeciesScreenState extends State<EspeciesScreen> {
  List<Map<String, dynamic>> especies = [];
  bool cargando = true;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    cargarEspecies();
  }

  Future<void> cargarEspecies() async {
    setState(() {
      cargando = true;
    });

    final data = await DatabaseHelper.instance.getEspecies();

    setState(() {
      especies = data;
      cargando = false;
    });
  }

  String formatearFecha(String iso) {
    try {
      final fecha = DateTime.parse(iso).toLocal();
      final dia = fecha.day.toString().padLeft(2, '0');
      final mes = fecha.month.toString().padLeft(2, '0');
      final anio = fecha.year.toString();
      return '$dia/$mes/$anio';
    } catch (_) {
      return iso;
    }
  }

  Widget miniatura(String? path) {
    if (path == null || path.trim().isEmpty) {
      return Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Icon(Icons.image_not_supported_outlined),
      );
    }

    final file = File(path);
    return Container(
      width: 90,
      height: 90,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            color: Colors.grey.shade200,
            child: const Icon(Icons.broken_image_outlined),
          );
        },
      ),
    );
  }

  Future<String?> seleccionarImagen() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    return picked?.path;
  }

  Future<void> abrirDetalle(Map<String, dynamic> especie) async {
    await showDialog(
      context: context,
      builder: (context) {
        final foto1 = especie['foto1']?.toString();
        final foto2 = especie['foto2']?.toString();

        return AlertDialog(
          title: Text(especie['nombre'] ?? 'Detalle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    miniatura(foto1),
                    miniatura(foto2),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Nombre científico: ${especie['nombre_cientifico'] ?? ''}'),
                Text('Tipo: ${especie['tipo'] ?? ''}'),
                Text('Creado: ${formatearFecha(especie['creada_en'] ?? '')}'),
                if ((especie['observacion'] ?? '').toString().trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('Observación: ${especie['observacion']}'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> abrirFormulario({Map<String, dynamic>? especie}) async {
    final nombreController =
        TextEditingController(text: especie?['nombre'] ?? '');
    final cientificoController =
        TextEditingController(text: especie?['nombre_cientifico'] ?? '');
    final observacionController =
        TextEditingController(text: especie?['observacion'] ?? '');

    String? tipoSeleccionado = especie?['tipo'];
    String? foto1 = especie?['foto1'];
    String? foto2 = especie?['foto2'];

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(especie == null ? 'Nueva especie' : 'Editar especie'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Agregue hasta 2 fotografías desde la galería'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          miniatura(foto1),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                final path = await seleccionarImagen();
                                if (path != null) {
                                  setStateDialog(() {
                                    foto1 = path;
                                  });
                                }
                              },
                              child: const Text('Seleccionar foto 1'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          miniatura(foto2),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                final path = await seleccionarImagen();
                                if (path != null) {
                                  setStateDialog(() {
                                    foto2 = path;
                                  });
                                }
                              },
                              child: const Text('Seleccionar foto 2'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: nombreController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre de la especie',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Campo obligatorio';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: cientificoController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre científico',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Campo obligatorio';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: tipoSeleccionado,
                        decoration: const InputDecoration(labelText: 'Tipo'),
                        items: const [
                          DropdownMenuItem(
                            value: 'Apis melíferas',
                            child: Text('Apis melíferas'),
                          ),
                          DropdownMenuItem(
                            value: 'Apis meliponas',
                            child: Text('Apis meliponas'),
                          ),
                        ],
                        onChanged: (value) {
                          setStateDialog(() {
                            tipoSeleccionado = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Seleccione un tipo';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: observacionController,
                        decoration: const InputDecoration(
                          labelText: 'Observación general',
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    final data = {
                      'nombre': nombreController.text.trim(),
                      'nombre_cientifico': cientificoController.text.trim(),
                      'tipo': tipoSeleccionado!,
                      'observacion': observacionController.text.trim(),
                      'foto1': foto1,
                      'foto2': foto2,
                      'creada_en': especie?['creada_en'] ??
                          DateTime.now().toIso8601String(),
                    };

                    if (especie == null) {
                      await DatabaseHelper.instance.insertEspecie(data);
                    } else {
                      await DatabaseHelper.instance.updateEspecie(especie['id'], data);
                    }

                    if (!mounted) return;
                    Navigator.pop(context);
                    await cargarEspecies();
                  },
                  child: Text(especie == null ? 'Guardar' : 'Actualizar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> eliminarEspecie(Map<String, dynamic> especie) async {
    final totalProduccion =
        await DatabaseHelper.instance.countProduccionPorEspecie(especie['id']);

    if (!mounted) return;

    if (totalProduccion > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se puede eliminar esta especie porque tiene producción asociada.',
          ),
        ),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar especie'),
          content: Text(
            '¿Seguro que deseas eliminar "${especie['nombre']}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      await DatabaseHelper.instance.deleteEspecie(especie['id']);
      await cargarEspecies();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Especie eliminada correctamente')),
      );
    }
  }

  Widget tarjetaEspecie(Map<String, dynamic> especie) {
    final foto1 = especie['foto1']?.toString();
    final foto2 = especie['foto2']?.toString();
    final tieneFotos = (foto1 != null && foto1.isNotEmpty) ||
        (foto2 != null && foto2.isNotEmpty);

    return InkWell(
      onTap: () => abrirDetalle(especie),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                especie['nombre'] ?? '',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text('Nombre científico: ${especie['nombre_cientifico'] ?? ''}'),
              Text('Tipo: ${especie['tipo'] ?? ''}'),
              Text('Creado: ${formatearFecha(especie['creada_en'] ?? '')}'),
              if (tieneFotos) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (foto1 != null && foto1.isNotEmpty) miniatura(foto1),
                    if (foto1 != null && foto1.isNotEmpty && foto2 != null && foto2.isNotEmpty)
                      const SizedBox(width: 8),
                    if (foto2 != null && foto2.isNotEmpty) miniatura(foto2),
                  ],
                ),
              ],
              if ((especie['observacion'] ?? '').toString().trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('Observación: ${especie['observacion']}'),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => abrirFormulario(especie: especie),
                      child: const Text('Editar'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => eliminarEspecie(especie),
                      child: const Text('Eliminar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Especies'),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : especies.isEmpty
              ? const Center(
                  child: Text('Aún no hay especies registradas'),
                )
              : RefreshIndicator(
                  onRefresh: cargarEspecies,
                  child: ListView.builder(
                    itemCount: especies.length,
                    itemBuilder: (context, index) {
                      return tarjetaEspecie(especies[index]);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
