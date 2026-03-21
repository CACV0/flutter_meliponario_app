import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../database/database_helper.dart';

class PdfService {
  static String formatearFecha(String iso) {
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

  static Future<pw.Document> generarReporteGeneral() async {
    final pdf = pw.Document();
    final db = DatabaseHelper.instance;

    final productor = await db.getProductorUnico();
    final especies = await db.getEspecies();
    final database = await db.database;
    final producciones = await database.query(
      'produccion',
      orderBy: 'creada_en DESC',
    );

    double produccionTotalGeneral = 0;
    for (final item in producciones) {
      final valor = item['produccion_kg'];
      if (valor is num) {
        produccionTotalGeneral += valor.toDouble();
      }
    }

    final fechaGeneracion = formatearFecha(DateTime.now().toIso8601String());

    final List<Map<String, dynamic>> resumenPorEspecie = [];

    for (final especie in especies) {
      final especieId = especie['id'] as int;
      final registros = await db.getProduccionPorEspecie(especieId);

      double totalKg = 0;
      String ultimaFecha = 'Sin registros';

      if (registros.isNotEmpty) {
        for (final r in registros) {
          final valor = r['produccion_kg'];
          if (valor is num) {
            totalKg += valor.toDouble();
          }
        }
        ultimaFecha = formatearFecha(registros.first['creada_en'].toString());
      }

      resumenPorEspecie.add({
        'nombre': especie['nombre'] ?? '',
        'registros': registros.length,
        'totalKg': totalKg,
        'ultimaFecha': ultimaFecha,
      });
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 10),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Meliponario App - Reporte General',
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Fecha de generación: $fechaGeneracion',
                  style: const pw.TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),

          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Información del productor',
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text('Nombre: ${productor?['nombre'] ?? 'No registrado'}'),
                pw.Text('Finca: ${productor?['finca'] ?? 'No registrada'}'),
                pw.Text('Vereda: ${productor?['vereda'] ?? 'No registrada'}'),
                pw.Text('Contacto: ${productor?['contacto'] ?? 'No registrado'}'),
              ],
            ),
          ),

          pw.SizedBox(height: 16),

          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: PdfColors.grey400),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Resumen general',
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text('Especies registradas: ${especies.length}'),
                pw.Text('Registros de producción: ${producciones.length}'),
                pw.Text(
                  'Producción total acumulada: ${produccionTotalGeneral.toStringAsFixed(2)} kg',
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 18),

          pw.Text(
            'Listado de especies',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),

          especies.isEmpty
              ? pw.Text('No hay especies registradas.')
              : pw.Column(
                  children: especies.map((e) {
                    return pw.Container(
                      margin: const pw.EdgeInsets.only(bottom: 8),
                      padding: const pw.EdgeInsets.all(10),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey300),
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            e['nombre'] ?? '',
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            'Nombre científico: ${e['nombre_cientifico'] ?? ''}',
                          ),
                          pw.Text('Tipo: ${e['tipo'] ?? ''}'),
                          if ((e['observacion'] ?? '').toString().trim().isNotEmpty)
                            pw.Text('Observación: ${e['observacion']}'),
                        ],
                      ),
                    );
                  }).toList(),
                ),

          pw.SizedBox(height: 18),

          pw.Text(
            'Resumen por especie',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),

          resumenPorEspecie.isEmpty
              ? pw.Text('No hay información de producción por especie.')
              : pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey400),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(2.2),
                    1: const pw.FlexColumnWidth(1),
                    2: const pw.FlexColumnWidth(1.3),
                    3: const pw.FlexColumnWidth(1.6),
                  },
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.grey200,
                      ),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Especie',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Registros',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Total kg',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Última fecha',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    ...resumenPorEspecie.map(
                      (item) => pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(item['nombre'].toString()),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(item['registros'].toString()),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              (item['totalKg'] as double).toStringAsFixed(2),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(item['ultimaFecha'].toString()),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ],
        footer: (context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 10),
            child: pw.Text(
              'Generado por Meliponario App',
              style: const pw.TextStyle(fontSize: 10),
            ),
          );
        },
      ),
    );

    return pdf;
  }
}
