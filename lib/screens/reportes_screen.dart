import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {

  List productores = [];

  Future cargar() async {

    final db = await DatabaseHelper.instance.database;

    final data = await db.query("productores");

    setState(() {
      productores = data;
    });
  }

  @override
  void initState() {
    super.initState();
    cargar();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Reportes")),
      body: ListView.builder(
        itemCount: productores.length,
        itemBuilder: (context, index) {

          final p = productores[index];

          return ListTile(
            title: Text(p["nombre"]),
            subtitle: Text(p["finca"]),
          );
        },
      ),
    );
  }
}
