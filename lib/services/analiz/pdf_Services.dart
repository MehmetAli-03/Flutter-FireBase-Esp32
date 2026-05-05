import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../model/veri/sensor_model.dart';

class PdfService {
  Future<void> raporuOlusturVePaylas(
      SensorModel ortalamaVeri,
      List<SensorModel> son10Veri,
      List<Map<String, dynamic>> oneriler) async {

    final pdf = pw.Document();

    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();
    final customTheme = pw.ThemeData.withFont(base: fontRegular, bold: fontBold);

    final String bugun = "${DateTime.now().day}.${DateTime.now().month}.${DateTime.now().year}";

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: customTheme,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // BAŞLIK
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text("TOPRAKGÖZ", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#004D40'))),
                pw.Text("GENEL TARLA RAPORU", style: pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
              ],
            ),
            pw.Divider(thickness: 2, color: PdfColor.fromHex('#00E676')),
            pw.SizedBox(height: 10),
            pw.Text("Tarih: $bugun", style: const pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 20),

            // 1. ANLIK ORTALAMA DEĞERLER
            pw.Text("1. GÜNCEL/ORTALAMA DEĞERLER", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildPdfRow("Sıcaklık", "${ortalamaVeri.temperature.toStringAsFixed(1)} °C"),
            _buildPdfRow("Nem", "%${ortalamaVeri.humidity.toStringAsFixed(1)}"),
            _buildPdfRow("Toprak pH", ortalamaVeri.pH.toStringAsFixed(1)),
            pw.SizedBox(height: 20),

            // 2. ÖNERİLER TABLOSU (Uyumluluk ve Detaylar)
            pw.Text("2. ÜRÜN UYUMLULUK VE MÜDAHALE ANALİZİ", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table.fromTextArray(
              headers: ['Bitki Adı', 'Uyum', 'Eksik / Fazla Durumu'],
              data: oneriler.map((item) => [
                item['bitki'],
                "%${item['uyum']}",
                item['detay'] // Yeni detay verisini buraya basıyoruz
              ]).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#004D40')),
              cellAlignment: pw.Alignment.centerLeft,
              cellStyle: const pw.TextStyle(fontSize: 9),
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(1.2),
                2: const pw.FlexColumnWidth(4), // Detay metnine daha çok yer veriyoruz
              },
            ),
            pw.SizedBox(height: 20),

            // 3. SON 10 VERİ (Geçmiş)
            pw.Text("3. SON 10 ÖLÇÜM GEÇMİŞİ", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table.fromTextArray(
              headers: ['Sıcaklık (°C)', 'Nem (%)', 'pH', 'NPK'],
              data: son10Veri.map((v) => [
                v.temperature.toStringAsFixed(1),
                v.humidity.toStringAsFixed(1),
                v.pH.toStringAsFixed(1),
                v.npk.toStringAsFixed(0)
              ]).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#00241F')),
              cellAlignment: pw.Alignment.center,
              cellStyle: const pw.TextStyle(fontSize: 10),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'ToprakGoz_Rapor_$bugun.pdf',
    );
  }

  pw.Widget _buildPdfRow(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 6),
      decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5))),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 12)),
          pw.Text(value, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }
}