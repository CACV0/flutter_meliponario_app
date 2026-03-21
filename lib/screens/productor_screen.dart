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

  Widget encabezado() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.shade700,
            Colors.blue.shade500,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.25),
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
              Icons.badge,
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
                  'Carnet Digital',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Información del productor del meliponario.',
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

  Widget campo({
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
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget tarjetaDato(String titulo, String valor) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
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
    );
  }

  Widget vistaFormulario() {
    return ListView(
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
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                campo(
                  controller: nombreController,
                  label: 'Nombre',
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(60),
                  ],
                  validator: (value) {
                    final texto = value?.trim() ?? '';
                    if (texto.isEmpty) return 'Campo obligatorio';
                    return null;
                  },
                ),
                campo(
                  controller: fincaController,
                  label: 'Nombre de la finca',
                ),
                campo(
                  controller: veredaController,
                  label: 'Vereda',
                ),
                campo(
                  controller: contactoController,
                  label: 'Contacto',
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: guardarOActualizar,
                    icon: const Icon(Icons.save),
                    label: Text(productor == null ? 'Guardar' : 'Actualizar'),
                  ),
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
          ),
        ),
      ],
    );
  }

  Widget vistaCarnet() {
    return ListView(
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
              tarjetaDato('Nombre', productor?['nombre'] ?? ''),
              tarjetaDato('Finca', productor?['finca'] ?? ''),
              tarjetaDato('Vereda', productor?['vereda'] ?? ''),
              tarjetaDato('Contacto', productor?['contacto'] ?? ''),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      modoEdicion = true;
                    });
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar'),
                ),
              ),
            ],
          ),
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
      backgroundColor: const Color(0xFFF6F8F7),
      appBar: AppBar(
        title: const Text('Carnet Digital'),
        centerTitle: true,
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : (modoEdicion ? vistaFormulario() : vistaCarnet()),
    );
  }
}
