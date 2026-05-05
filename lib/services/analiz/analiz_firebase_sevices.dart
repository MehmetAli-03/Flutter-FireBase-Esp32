import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../model/veri/chart_data_model.dart';

class FirebaseService {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  // Veri okuma referansı
  DatabaseReference get veriRef => _dbRef.child("veri");

  // Ortalama kaydetme fonksiyonu
  Future<void> ortalamaKaydet(String tip, double ortalama) async {
    await _dbRef.child("ortalamalar/$tip").set(double.parse(ortalama.toStringAsFixed(1)));
  }

  // Tüm sayfaların veri ayrıştırma (parse) mantığı
  ChartDataModel verileriIsle(Map veriMap, String veriTipi, String birim) {
    final sortedKeys = veriMap.keys.toList()..sort();
    List<Map<String, String>> gecmis = [];
    List<FlSpot> spotlar = [];
    int index = 0;

    for (var key in sortedKeys.reversed.take(10).toList().reversed) {
      final item = Map<String, dynamic>.from(veriMap[key]);
      double deger = (item[veriTipi] is int)
          ? (item[veriTipi] as int).toDouble()
          : (item[veriTipi] as double?) ?? 0.0;

      String formatliTarih = key.replaceAll('_', ' ').replaceAll('-', ':');
      String formatliDeger = veriTipi == 'ph' ? deger.toStringAsFixed(2) : '${deger.toStringAsFixed(1)}$birim';

      gecmis.add({
        'tarih': formatliTarih,
        veriTipi: formatliDeger, // 'nem', 'ph' veya 'sicaklik' key'i ile ekler
      });

      spotlar.add(FlSpot(index.toDouble(), deger));
      index++;
    }

    double ort = spotlar.isNotEmpty
        ? spotlar.map((e) => e.y).reduce((a, b) => a + b) / spotlar.length
        : 0.0;

    return ChartDataModel(gecmisVeriler: gecmis, spotVerileri: spotlar, ortalama: ort);
  }
}