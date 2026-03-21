import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'productor_screen.dart';
import 'especies_screen.dart';
import 'produccion_screen.dart';
import 'historial_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int totalEspecies = 0;
  int totalRegistros = 0;
  double produccionTotal = 0;
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarResumen();
  }

  Future<void> cargarResumen() async {
    final dbHelper = DatabaseHelper.instance;

    final especies = await dbHelper.getEspecies();
    final db = await dbHelper.database;
    final producciones = await db.query('produccion');

    double totalKg = 0;
    for (var item in producciones) {
      final valor = item['produccion_kg'];
      if (valor is num) {
        totalKg += valor.toDouble();
      }
    }

    if (!mounted) return;

    setState(() {
      totalEspecies = especies.length;
      totalRegistros = producciones.length;
      produccionTotal = totalKg;
      cargando = false;
    });
  }

  Future<void> abrirModulo(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    await cargarResumen();
  }

  Widget tarjetaResumen({
    required String titulo,
    required String valor,
    required IconData icono,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.35)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withOpacity(0.18),
              child: Icon(icono, color: color, size: 26),
            ),
            const SizedBox(height: 12),
            Text(
              valor,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget moduloCard({
    required String titulo,
    required String subtitulo,
    required IconData icono,
    required Color color,
    required Widget page,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => abrirModulo(page),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icono, color: color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitulo,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 18,
                color: Colors.grey.shade500,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget encabezado() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.shade700,
            Colors.green.shade500,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.eco,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Meliponario App',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Gestiona productores, especies, producción e historial desde un solo lugar.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget seccionTitulo(String texto) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      appBar: AppBar(
        title: const Text('Inicio'),
        centerTitle: true,
        elevation: 0,
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: cargarResumen,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  encabezado(),

                  seccionTitulo('Resumen general'),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        tarjetaResumen(
                          titulo: 'Especies',
                          valor: totalEspecies.toString(),
                          icono: Icons.pets,
                          color: Colors.green,
                        ),
                        tarjetaResumen(
                          titulo: 'Registros',
                          valor: totalRegistros.toString(),
                          icono: Icons.receipt_long,
                          color: Colors.orange,
                        ),
                        tarjetaResumen(
                          titulo: 'Producción (kg)',
                          valor: produccionTotal.toStringAsFixed(1),
                          icono: Icons.scale,
                          color: Colors.teal,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  seccionTitulo('Módulos principales'),

                  moduloCard(
                    titulo: 'Carnet Digital',
                    subtitulo: 'Consulta y edita la información del productor.',
                    icono: Icons.badge_outlined,
                    color: Colors.blue,
                    page: const ProductorScreen(),
                  ),
                  moduloCard(
                    titulo: 'Especies',
                    subtitulo: 'Registra y administra las especies del meliponario.',
                    icono: Icons.bug_report_outlined,
                    color: Colors.green,
                    page: const EspeciesScreen(),
                  ),
                  moduloCard(
                    titulo: 'Producción',
                    subtitulo: 'Agrega nuevos registros de producción por especie.',
                    icono: Icons.bar_chart_rounded,
                    color: Colors.deepOrange,
                    page: const ProduccionScreen(),
                  ),
                  moduloCard(
                    titulo: 'Historial',
                    subtitulo: 'Revisa el historial y exporta información.',
                    icono: Icons.history_rounded,
                    color: Colors.purple,
                    page: const HistorialScreen(),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
