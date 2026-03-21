import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/database_helper.dart';

class ProductorScreen extends StatefulWidget {
  const ProductorScreen({super.key});

  @override
  State<ProductorScreen> createState() => _ProductorScreenState();
}

class _ProductorScreenState extends State<ProductorScreen> {
  final _formKey = GlobalKey<FormState>();

  final nombreController = TextEditingController();
  final fincaController = TextEditingController();
  final veredaController = TextEditingController();
  final contactoController = TextEditingController();

  Map<String, dynamic>? productor;
  bool cargando = true;
  bool modoEdicion = false;

  @override
  void initState() {
    super.initState();
    cargarProductor();
  }

  Future<void> cargarProductor() async {
    setState(() {
      cargando = true;
    });

    final data = await DatabaseHelper.instance.getProductorUnico();

    if (data != null) {
      productor = data;
      nombreController.text = data['nombre'] ?? '';
      fincaController.text = data['finca'] ?? '';
      veredaController.text = data['vereda'] ?? '';

      final contactoGuardado = (data['contacto'] ?? '').toString().trim();
      contactoController.text = contactoGuardado.length > 10
          ? contactoGuardado.substring(0, 10)
          : contactoGuardado;

      modoEdicion = false;
    } else {
      productor = null;
      modoEdicion = true;
    }

    setState(() {
      cargando = false;
    });
  }

  Future<void> guardarOActualizar() async {
    if (!_formKey.currentState!.validate()) return;

    final contacto = contactoController.text.trim();
    final contactoFinal =
        contacto.length > 10 ? contacto.substring(0, 10) : contacto;

    final data = {
      'nombre': nombreController.text.trim(),
      'finca': fincaController.text.trim(),
      'vereda': veredaController.text.trim(),
      'contacto': contactoFinal,
    };

    if (productor == null) {
      await DatabaseHelper.instance.insertProductor(data);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Carnet registrado correctamente')),
      );
    } else {
      await DatabaseHelper.instance.updateProductor(productor!['id'], data);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Carnet actualizado correctamente')),
      );
    }

    await cargarProductor();
  }

  Widget buildCampo({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget vistaFormulario() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Carnet Digital',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          buildCampo(
            controller: nombreController,
            label: 'Nombre',
            inputFormatters: [
              LengthLimitingTextInputFormatter(60),
            ],
            validator: (value) {
              final texto = value?.trim() ?? '';
              if (texto.isEmpty) return 'Este campo es obligatorio';
              if (texto.length > 60) return 'Máximo 60 caracteres';
              return null;
            },
          ),

          buildCampo(
            controller: fincaController,
            label: 'Nombre de la finca',
            inputFormatters: [
              LengthLimitingTextInputFormatter(80),
            ],
            validator: (value) {
              final texto = value?.trim() ?? '';
              if (texto.isEmpty) return 'Este campo es obligatorio';
              if (texto.length > 80) return 'Máximo 80 caracteres';
              return null;
            },
          ),

          buildCampo(
            controller: veredaController,
            label: 'Vereda',
            inputFormatters: [
              LengthLimitingTextInputFormatter(60),
            ],
            validator: (value) {
              final texto = value?.trim() ?? '';
              if (texto.isEmpty) return 'Este campo es obligatorio';
              if (texto.length > 60) return 'Máximo 60 caracteres';
              return null;
            },
          ),

          buildCampo(
            controller: contactoController,
            label: 'Contacto',
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (value) {
              final texto = value?.trim() ?? '';
              if (texto.isEmpty) return 'Este campo es obligatorio';
              if (texto.length < 7) return 'Mínimo 7 dígitos';
              if (texto.length > 10) return 'Máximo 10 dígitos';
              return null;
            },
          ),

          const SizedBox(height: 10),

          ElevatedButton(
            onPressed: guardarOActualizar,
            child: Text(productor == null ? 'Guardar' : 'Actualizar'),
          ),

          if (productor != null) ...[
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  modoEdicion = false;
                });
              },
              child: const Text('Cancelar'),
            ),
          ],
        ],
      ),
    );
  }

  Widget itemDato(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.black87, fontSize: 16),
            children: [
              TextSpan(
                text: '$titulo: ',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(text: valor),
            ],
          ),
        ),
      ),
    );
  }

  Widget vistaCarnet() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Mi Carnet Digital',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        itemDato('Nombre', productor?['nombre'] ?? ''),
        itemDato('Finca', productor?['finca'] ?? ''),
        itemDato('Vereda', productor?['vereda'] ?? ''),
        itemDato('Contacto', productor?['contacto'] ?? ''),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () {
            setState(() {
              modoEdicion = true;
            });
          },
          child: const Text('Editar'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    nombreController.dispose();
    fincaController.dispose();
    veredaController.dispose();
    contactoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carnet Digital'),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : (modoEdicion ? vistaFormulario() : vistaCarnet()),
    );
  }
}
