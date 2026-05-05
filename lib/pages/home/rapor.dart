import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../model/veri/sensor_model.dart';
import '../../services/analiz/oneri_services.dart';
import '../../services/analiz/pdf_Services.dart';
import '../../services/analiz/sensor_service.dart';

class ToprakSayfasi extends StatefulWidget {
  const ToprakSayfasi({super.key});

  @override
  State<ToprakSayfasi> createState() => _ToprakSayfasiState();
}

class _ToprakSayfasiState extends State<ToprakSayfasi> {
  final SensorService _sensorService = SensorService();
  final PdfService _pdfService = PdfService();
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  static const Color kPrimaryDark = Color(0xFF00241F);
  static const Color kDeepEmerald = Color(0xFF004D40);
  static const Color kElectricGreen = Color(0xFF00E676);
  static const Color kBgGrey = Color(0xFFF0F4F1);

  bool _isGeneratingPdf = false;

  SensorModel? _ortalamaVeri;
  List<SensorModel> _son10Veri = [];
  List<Map<String, dynamic>> _oneriler = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _verileriTopla();
  }

  Future<void> _verileriTopla() async {
    try {
      final ortalamaSnapshot = await _dbRef.child("ortalamalar").get();
      if (ortalamaSnapshot.exists) {
        final data = Map<String, dynamic>.from(ortalamaSnapshot.value as Map);
        _ortalamaVeri = SensorModel.fromMap(data, "ortalamalar");
      } else {
        _ortalamaVeri = SensorModel(temperature: 0, humidity: 0, pH: 0, npk: 0, agirmetal: 0);
      }

      _oneriler = AnalizService.tumOnerileriGetir(_ortalamaVeri!);

      final veriSnapshot = await _dbRef.child("veri").orderByKey().limitToLast(10).get();
      if (veriSnapshot.exists) {
        final mapData = Map<String, dynamic>.from(veriSnapshot.value as Map);
        final sortedKeys = mapData.keys.toList()..sort();

        List<SensorModel> geciciListe = [];
        for (var key in sortedKeys) {
          geciciListe.add(SensorModel.fromMap(mapData[key], key));
        }
        _son10Veri = geciciListe.reversed.toList();
      }
    } catch (e) {
      debugPrint("Veri çekme hatası: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgGrey,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text("DETAYLI RAPOR", style: TextStyle(color: kPrimaryDark, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 14)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: kPrimaryDark, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: kDeepEmerald))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. ORTALAMA VERİ KARTI
            const Text("Anlık & Ortalama Değerler", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kPrimaryDark)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
              child: Column(
                children: [
                  _buildInfoRow("Sıcaklık", "${_ortalamaVeri!.temperature.toStringAsFixed(1)} °C", Icons.thermostat),
                  const Divider(height: 16),
                  _buildInfoRow("Nem", "%${_ortalamaVeri!.humidity.toStringAsFixed(1)}", Icons.water_drop),
                  const Divider(height: 16),
                  _buildInfoRow("pH Seviyesi", _ortalamaVeri!.pH.toStringAsFixed(1), Icons.science),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 2. EN İYİ ÖNERİLER VE DETAYLAR (Ekran Görünümü)
            const Text("Ürün Uyumluluk & Analiz", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kPrimaryDark)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: kElectricGreen.withOpacity(0.3))),
              child: Column(
                children: _oneriler.take(3).map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item['bitki'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kPrimaryDark)),
                          Text("%${item['uyum']} Uyumlu", style: TextStyle(color: item['uyum'] > 75 ? kDeepEmerald : Colors.orange, fontWeight: FontWeight.w900, fontSize: 14)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Eksik/Fazla detayını UI'da gösteriyoruz
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(item['uyum'] == 100 ? Icons.check_circle : Icons.warning_amber_rounded, size: 14, color: item['uyum'] == 100 ? kDeepEmerald : Colors.grey[600]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(item['detay'], style: TextStyle(color: Colors.grey[600], fontSize: 12, height: 1.3)),
                          ),
                        ],
                      ),
                      if (item != _oneriler.take(3).last) const Divider(height: 16),
                    ],
                  ),
                )).toList(),
              ),
            ),
            const SizedBox(height: 30),

            // RAPOR AL BUTONU
            SizedBox(
              width: double.infinity,
              height: 65,
              child: ElevatedButton(
                onPressed: _isGeneratingPdf ? null : () async {
                  setState(() => _isGeneratingPdf = true);

                  await _pdfService.raporuOlusturVePaylas(_ortalamaVeri!, _son10Veri, _oneriler);

                  setState(() => _isGeneratingPdf = false);
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryDark,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 5,
                    shadowColor: kPrimaryDark.withOpacity(0.5)
                ),
                child: _isGeneratingPdf
                    ? const CircularProgressIndicator(color: kElectricGreen)
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
                    SizedBox(width: 12),
                    Text("Raporu Al (PDF)", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: kBgGrey, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: kDeepEmerald, size: 20),
        ),
        const SizedBox(width: 16),
        Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kPrimaryDark)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: kDeepEmerald)),
      ],
    );
  }
}