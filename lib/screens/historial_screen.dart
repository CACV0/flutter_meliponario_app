import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'package:printing/printing.dart';
import '../services/pdf_service.dart';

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

    if (!mounted) return;
    setState(() {
      especies = data;
      cargando = false;
    });
  }

  Future<void> cargarHistorial(int especieId) async {
    final especie = await DatabaseHelper.instance.getEspeciePorId(especieId);
    final data = await DatabaseHelper.instance.getProduccionPorEspecie(especieId);

    if (!mounted) return;
    setState(() {
      especieSeleccionadaId = especieId;
      especieSeleccionada = especie;
      producciones = data;
    });
  }

  Future<void> generarPdf() async {
    final pdf = await PdfService.generarReporteGeneral();
    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  Future<void> editarRegistro(Map<String, dynamic> item) async {
    final produccionController =
        TextEditingController(text: item['produccion_kg'].toString());
    final colmenasController =
        TextEditingController(text: item['colmenas'].toString());
    final observacionController =
        TextEditingController(text: (item['observacion'] ?? '').toString());

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Editar registro'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: produccionController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Producción (kg)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Campo obligatorio';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Número inválido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: colmenasController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Número de colmenas',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Campo obligatorio';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Número inválido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: observacionController,
                    decoration: const InputDecoration(
                      labelText: 'Observación',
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

                await DatabaseHelper.instance.updateProduccion(
                  item['id'],
                  {
                    'produccion_kg':
                        double.parse(produccionController.text.trim()),
                    'colmenas': int.parse(colmenasController.text.trim()),
                    'observacion': observacionController.text.trim(),
                  },
                );

                if (!mounted) return;
                Navigator.pop(context);
                await cargarHistorial(especieSeleccionadaId!);

                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Registro actualizado correctamente'),
                  ),
                );
              },
              child: const Text('Actualizar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> eliminarRegistro(Map<String, dynamic> item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Eliminar registro'),
          content: const Text('¿Seguro que deseas eliminar este registro?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      await DatabaseHelper.instance.deleteProduccion(item['id']);

      if (!mounted) return;
      await cargarHistorial(especieSeleccionadaId!);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registro eliminado correctamente'),
        ),
      );
    }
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
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 15,
          ),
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

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.green.withOpacity(0.15),
                child: const Icon(Icons.pets, color: Colors.green),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Información de la especie',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
    );
  }

  Widget buildTarjetaRegistro(Map<String, dynamic> item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
                backgroundColor: Colors.orange.withOpacity(0.15),
                child: const Icon(Icons.receipt_long, color: Colors.orange),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Registro ${index + 1}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Producción: ${item['produccion_kg']} kg',
            style: TextStyle(color: Colors.grey.shade800),
          ),
          const SizedBox(height: 4),
          Text(
            'Colmenas: ${item['colmenas']}',
            style: TextStyle(color: Colors.grey.shade800),
          ),
          const SizedBox(height: 4),
          Text(
            'Fecha: ${formatearFecha(item['creada_en'] ?? '')}',
            style: TextStyle(color: Colors.grey.shade800),
          ),
          if ((item['observacion'] ?? '').toString().trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Observación: ${item['observacion']}',
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => editarRegistro(item),
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  onPressed: () => eliminarRegistro(item),
                  icon: const Icon(Icons.delete),
                  label: const Text('Eliminar'),
                ),
              ),
            ],
          ),
        ],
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
        return buildTarjetaRegistro(item, index);
      },
    );
  }

  Widget encabezado() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.history_rounded,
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
                  'Historial de Producción',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Consulta, edita y administra los registros históricos por especie.',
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

  AppBar buildAppBar() {
    return AppBar(
      title: const Text('Historial'),
      centerTitle: true,
      actions: [
        IconButton(
          tooltip: 'Exportar PDF',
          icon: const Icon(Icons.picture_as_pdf),
          onPressed: () async {
            await generarPdf();
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return Scaffold(
        backgroundColor: const Color(0xFFF6F8F7),
        appBar: buildAppBar(),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (especies.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF6F8F7),
        appBar: buildAppBar(),
        body: const Center(
          child: Text('Primero debes registrar al menos una especie'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      appBar: buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            encabezado(),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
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
                  if (value != null) {
                    cargarHistorial(value);
                  }
                },
              ),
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
