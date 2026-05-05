import '../../model/veri/sensor_model.dart';

class AnalizService {
  static final Map<String, Map<String, dynamic>> crops = {
    'Fıstık': {'ranges': {'temperature': [20.0, 30.0], 'humidity': [50.0, 70.0], 'pH': [6.0, 7.0], 'npk': [10000.0, 20000.0], 'agirmetal': [30.0, 50.0]}, 'image': 'assets/fıstık.jpg'},
    'Elma': {'ranges': {'temperature': [15.0, 25.0], 'humidity': [60.0, 80.0], 'pH': [6.0, 7.5], 'npk': [5000.0, 15000.0], 'agirmetal': [40.0, 60.0]}, 'image': 'assets/elma.jpg'},
    'Ceviz': {'ranges': {'temperature': [18.0, 28.0], 'humidity': [50.0, 70.0], 'pH': [6.0, 7.5], 'npk': [8000.0, 16000.0], 'agirmetal': [30.0, 55.0]}, 'image': 'assets/ceviz.jpg'},
    'Fındık': {'ranges': {'temperature': [16.0, 24.0], 'humidity': [60.0, 85.0], 'pH': [5.5, 6.5], 'npk': [7000.0, 12000.0], 'agirmetal': [35.0, 60.0]}, 'image': 'assets/fındık.jpg'},
    'Badem': {'ranges': {'temperature': [20.0, 30.0], 'humidity': [30.0, 60.0], 'pH': [6.0, 7.5], 'npk': [10000.0, 18000.0], 'agirmetal': [25.0, 45.0]}, 'image': 'assets/badem.jpg'},
  };

  static int uyumlulukHesapla(SensorModel data, String cropName) {
    final ranges = crops[cropName]!['ranges'] as Map<String, dynamic>;
    double scoreInRange(double val, List<dynamic> range) {
      double min = range[0], max = range[1];
      if (val >= min && val <= max) return 1.0;
      if (val < min) return (val / min).clamp(0.1, 0.9);
      return (max / val).clamp(0.1, 0.9);
    }

    final scores = [
      scoreInRange(data.temperature, ranges['temperature']),
      scoreInRange(data.humidity, ranges['humidity']),
      scoreInRange(data.pH, ranges['pH']),
      scoreInRange(data.npk, ranges['npk']),
      scoreInRange(data.agirmetal, ranges['agirmetal']),
    ];
    return ((scores.reduce((a, b) => a + b) / scores.length) * 100).round();
  }

  // Değerleri kontrol edip eksik/fazla miktarını metin olarak veren yardımcı fonksiyon
  static String _durumAnalizi(String etiket, double deger, double min, double max) {
    if (deger < min) return "$etiket ${(min - deger).toStringAsFixed(1)} düşük";
    if (deger > max) return "$etiket ${(deger - max).toStringAsFixed(1)} yüksek";
    return ""; // Eğer ideal aralıktaysa boş döner
  }

  // PDF ve Ekranda göstermek için detaylı rapor listesi oluşturur
  static List<Map<String, dynamic>> tumOnerileriGetir(SensorModel data) {
    List<Map<String, dynamic>> liste = [];

    for (String crop in crops.keys) {
      final ranges = crops[crop]!['ranges'] as Map<String, dynamic>;
      List<String> eksikler = [];

      // Tek tek parametreleri kontrol ediyoruz
      String tDurum = _durumAnalizi("Sıc.", data.temperature, ranges['temperature'][0], ranges['temperature'][1]);
      if (tDurum.isNotEmpty) eksikler.add(tDurum);

      String hDurum = _durumAnalizi("Nem %", data.humidity, ranges['humidity'][0], ranges['humidity'][1]);
      if (hDurum.isNotEmpty) eksikler.add(hDurum);

      String pDurum = _durumAnalizi("pH", data.pH, ranges['pH'][0], ranges['pH'][1]);
      if (pDurum.isNotEmpty) eksikler.add(pDurum);

      // Metni toparlıyoruz
      String detayMetni = eksikler.isEmpty ? "Tüm değerler ideal seviyede." : eksikler.join(", ");

      liste.add({
        'bitki': crop,
        'uyum': uyumlulukHesapla(data, crop),
        'detay': detayMetni // Eksik/Fazla detayını buraya ekledik!
      });
    }

    liste.sort((a, b) => b['uyum'].compareTo(a['uyum']));
    return liste;
  }
}