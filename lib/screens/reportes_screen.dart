import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  List<Map<String, dynamic>> productores = [];
  bool cargando = true;

  Future<void> cargar() async {
    final db = await DatabaseHelper.instance.database;
    final data = await db.query("productores");

    if (!mounted) return;

    setState(() {
      productores = data;
      cargando = false;
    });
  }

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Widget encabezado() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.shade700,
            Colors.purple.shade400,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.25),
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
              Icons.analytics,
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
                  'Reportes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Consulta información de productores registrados.',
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

  Widget tarjetaProductor(Map<String, dynamic> p) {
    return Container(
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
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.purple.withOpacity(0.15),
            child: const Icon(Icons.person, color: Colors.purple),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p["nombre"] ?? '',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Finca: ${p["finca"] ?? ''}",
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                Text(
                  "Vereda: ${p["vereda"] ?? ''}",
                  style: TextStyle(color: Colors.grey.shade700),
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
        title: const Text("Reportes"),
        centerTitle: true,
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : productores.isEmpty
              ? ListView(
                  children: [
                    encabezado(),
                    const SizedBox(height: 60),
                    const Center(
                      child: Text(
                        "No hay productores registrados",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                )
              : RefreshIndicator(
                  onRefresh: cargar,
                  child: ListView.builder(
                    itemCount: productores.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) return encabezado();
                      return tarjetaProductor(productores[index - 1]);
                    },
                  ),
                ),
    );
  }
}
