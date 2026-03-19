import 'package:flutter/material.dart';
import 'productor_screen.dart';
import 'especies_screen.dart';
import 'produccion_screen.dart';
import 'historial_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget menuButton(BuildContext context, String title, Widget page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 60),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );
        },
        child: Text(
          title,
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meliponario App'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          menuButton(context, 'Carnet Digital', const ProductorScreen()),
          menuButton(context, 'Especies', const EspeciesScreen()),
          menuButton(context, 'Producción', const ProduccionScreen()),
          menuButton(context, 'Historial', const HistorialScreen()),
        ],
      ),
    );
  }
}
