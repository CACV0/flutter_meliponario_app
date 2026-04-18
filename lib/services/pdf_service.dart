import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../database/database_helper.dart';

class PdfService {
  static Future<pw.Document> generarReporteGeneral() async {
    final pdf = pw.Document();
    final db = DatabaseHelper.instance;

    final productor = await db.getProductorUnico();
    final especies = await db.getEspecies();

    int totalRegistros = 0;
    double produccionTotal = 0;

    final List<Map<String, dynamic>> resumenEspecies = [];
    final List<Map<String, dynamic>> detalleProduccion = [];

    for (final especie in especies) {
      final especieId = especie['id'] as int;
      final registros = await db.getProduccionPorEspecie(especieId);

      totalRegistros += registros.length;

      double totalKgEspecie = 0;
      int totalColmenas = 0;
      String ultimaFecha = 'Sin registros';

      if (registros.isNotEmpty) {
        for (final r in registros) {
          final kg = (r['produccion_kg'] as num?)?.toDouble() ?? 0;
          final colmenas = (r['colmenas'] as num?)?.toInt() ?? 0;

          totalKgEspecie += kg;
          totalColmenas += colmenas;
          produccionTotal += kg;

          detalleProduccion.add({
            'especie': especie['nombre']?.toString() ?? '',
            'fecha': formatearFecha(r['creada_en']?.toString() ?? ''),
            'kg': kg.toStringAsFixed(2),
            'colmenas': colmenas.toString(),
            'observacion': (r['observacion'] ?? '').toString().trim(),
          });
        }

        DateTime? fechaMasReciente;
        for (final r in registros) {
          try {
            final fecha = DateTime.parse(r['creada_en'].toString());
            if (fechaMasReciente == null || fecha.isAfter(fechaMasReciente)) {
              fechaMasReciente = fecha;
            }
          } catch (_) {}
        }

        if (fechaMasReciente != null) {
          ultimaFecha = formatearFecha(fechaMasReciente.toIso8601String());
        }
      }

      resumenEspecies.add({
        'nombre': especie['nombre']?.toString() ?? '',
        'cientifico': especie['nombre_cientifico']?.toString() ?? '',
        'tipo': especie['tipo']?.toString() ?? '',
        'registros': registros.length,
        'kg': totalKgEspecie,
        'colmenas': totalColmenas,
        'ultimaFecha': ultimaFecha,
      });
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        header: (context) => _buildHeader(),
        footer: (context) => _buildFooter(context),
        build: (context) => [
          _tituloSeccion('1. Información del productor'),
          _buildProductor(productor),
          pw.SizedBox(height: 16),

          _tituloSeccion('2. Resumen general'),
          _buildResumenGeneral(
            totalEspecies: especies.length,
            totalRegistros: totalRegistros,
            produccionTotal: produccionTotal,
          ),
          pw.SizedBox(height: 16),

          _tituloSeccion('3. Especies registradas'),
          _buildTablaEspecies(especies),
          pw.SizedBox(height: 16),

          _tituloSeccion('4. Resumen por especie'),
          _buildResumenPorEspecie(resumenEspecies),
          pw.SizedBox(height: 16),

          _tituloSeccion('5. Detalle de producción'),
          _buildDetalleProduccion(detalleProduccion),
        ],
      ),
    );

    return pdf;
  }

  static pw.Widget _buildHeader() {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.green700,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Meliponario App',
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                'Reporte general del sistema',
                style: const pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          pw.Text(
            formatearFecha(DateTime.now().toIso8601String()),
            style: const pw.TextStyle(
              color: PdfColors.white,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Generado por Meliponario App',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.Text(
            'Página ${context.pageNumber} de ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ],
      ),
    );
  }

  static pw.Widget _tituloSeccion(String texto) {
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: pw.BoxDecoration(
        color: PdfColors.green100,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Text(
        texto,
        style: pw.TextStyle(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.green900,
        ),
      ),
    );
  }

  static pw.Widget _buildProductor(Map<String, dynamic>? productor) {
    if (productor == null) {
      return _cajaTexto('No hay productor registrado.');
    }

    return pw.Column(
      children: [
        _filaDato('Nombre', productor['nombre']?.toString() ?? ''),
        _filaDato('Finca', productor['finca']?.toString() ?? ''),
        _filaDato('Vereda', productor['vereda']?.toString() ?? ''),
        _filaDato('Contacto', productor['contacto']?.toString() ?? ''),
      ],
    );
  }

  static pw.Widget _buildResumenGeneral({
    required int totalEspecies,
    required int totalRegistros,
    required double produccionTotal,
  }) {
    return pw.Row(
      children: [
        pw.Expanded(
          child: _tarjetaResumen('Especies', totalEspecies.toString()),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(
          child: _tarjetaResumen('Registros', totalRegistros.toString()),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(
          child: _tarjetaResumen(
            'Producción total',
            '${produccionTotal.toStringAsFixed(2)} kg',
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTablaEspecies(List<Map<String, dynamic>> especies) {
    if (especies.isEmpty) {
      return _cajaTexto('No hay especies registradas.');
    }

    final headers = ['Nombre', 'Nombre científico', 'Tipo', 'Creado'];
    final data = especies.map((e) {
      return [
        e['nombre']?.toString() ?? '',
        e['nombre_cientifico']?.toString() ?? '',
        e['tipo']?.toString() ?? '',
        formatearFecha(e['creada_en']?.toString() ?? ''),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.green700),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.all(6),
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
    );
  }

  static pw.Widget _buildResumenPorEspecie(
    List<Map<String, dynamic>> resumenEspecies,
  ) {
    if (resumenEspecies.isEmpty) {
      return _cajaTexto('No hay información por especie.');
    }

    final headers = [
      'Especie',
      'Tipo',
      'Registros',
      'Kg totales',
      'Colmenas',
      'Última fecha',
    ];

    final data = resumenEspecies.map((e) {
      return [
        e['nombre']?.toString() ?? '',
        e['tipo']?.toString() ?? '',
        e['registros'].toString(),
        (e['kg'] as num).toStringAsFixed(2),
        e['colmenas'].toString(),
        e['ultimaFecha']?.toString() ?? '',
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.all(6),
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
    );
  }

  static pw.Widget _buildDetalleProduccion(
    List<Map<String, dynamic>> detalleProduccion,
  ) {
    if (detalleProduccion.isEmpty) {
      return _cajaTexto('No hay registros de producción.');
    }

    final headers = [
      'Especie',
      'Fecha',
      'Kg',
      'Colmenas',
      'Observación',
    ];

    final data = detalleProduccion.map((d) {
      return [
        d['especie']?.toString() ?? '',
        d['fecha']?.toString() ?? '',
        d['kg']?.toString() ?? '0.00',
        d['colmenas']?.toString() ?? '0',
        d['observacion']?.toString() ?? '',
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.orange700),
      cellStyle: const pw.TextStyle(fontSize: 8.5),
      cellAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.all(5),
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(1.5),
        2: const pw.FlexColumnWidth(1),
        3: const pw.FlexColumnWidth(1),
        4: const pw.FlexColumnWidth(2.5),
      },
    );
  }

  static pw.Widget _filaDato(String titulo, String valor) {
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 6),
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.RichText(
        text: pw.TextSpan(
          style: const pw.TextStyle(
            fontSize: 10,
            color: PdfColors.black,
          ),
          children: [
            pw.TextSpan(
              text: '$titulo: ',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.TextSpan(text: valor),
          ],
        ),
      ),
    );
  }

  static pw.Widget _tarjetaResumen(String titulo, String valor) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            valor,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.green900,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            titulo,
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );
  }

  static pw.Widget _cajaTexto(String texto) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Text(
        texto,
        style: const pw.TextStyle(fontSize: 10),
      ),
    );
  }

  static String formatearFecha(String iso) {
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
}