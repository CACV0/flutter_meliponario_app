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
        height: 110,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined, size: 30),
        ),
      );
    }

    final file = File(path);
    return Container(
      height: 110,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            color: Colors.grey.shade200,
            child: const Center(
              child: Icon(Icons.broken_image_outlined, size: 30),
            ),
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
                    SizedBox(width: 120, child: miniatura(foto1)),
                    SizedBox(width: 120, child: miniatura(foto2)),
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
                        child: Text(
                          'Agregue hasta 2 fotografías desde la galería',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: miniatura(foto1)),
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
                              child: const Text('Foto 1'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: miniatura(foto2)),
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
                              child: const Text('Foto 2'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: nombreController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre de la especie',
                          border: OutlineInputBorder(),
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
                          border: OutlineInputBorder(),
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
                        decoration: const InputDecoration(
                          labelText: 'Tipo',
                          border: OutlineInputBorder(),
                        ),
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
                          border: OutlineInputBorder(),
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
                      await DatabaseHelper.instance
                          .updateEspecie(especie['id'], data);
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
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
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

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => abrirDetalle(especie),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.green.withOpacity(0.15),
                  child: const Icon(Icons.pets, color: Colors.green),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    especie['nombre'] ?? '',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Nombre científico: ${especie['nombre_cientifico'] ?? ''}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            Text(
              'Tipo: ${especie['tipo'] ?? ''}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            Text(
              'Creado: ${formatearFecha(especie['creada_en'] ?? '')}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            if ((foto1 != null && foto1.isNotEmpty) ||
                (foto2 != null && foto2.isNotEmpty)) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (foto1 != null && foto1.isNotEmpty)
                    Expanded(child: miniatura(foto1)),
                  if (foto1 != null &&
                      foto1.isNotEmpty &&
                      foto2 != null &&
                      foto2.isNotEmpty)
                    const SizedBox(width: 8),
                  if (foto2 != null && foto2.isNotEmpty)
                    Expanded(child: miniatura(foto2)),
                ],
              ),
            ],
            if ((especie['observacion'] ?? '').toString().trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  especie['observacion'],
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => abrirFormulario(especie: especie),
                    icon: const Icon(Icons.edit),
                    label: const Text('Editar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => eliminarEspecie(especie),
                    icon: const Icon(Icons.delete),
                    label: const Text('Eliminar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget encabezado() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.shade700,
            Colors.green.shade500,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.20),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white24,
            child: Icon(
              Icons.bug_report_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gestión de Especies',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Registra, consulta y administra las especies del meliponario.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      appBar: AppBar(
        title: const Text('Especies'),
        centerTitle: true,
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : especies.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    encabezado(),
                    const SizedBox(height: 50),
                    const Center(
                      child: Text(
                        'Aún no hay especies registradas',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                )
              : RefreshIndicator(
                  onRefresh: cargarEspecies,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: especies.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) return encabezado();
                      return tarjetaEspecie(especies[index - 1]);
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
