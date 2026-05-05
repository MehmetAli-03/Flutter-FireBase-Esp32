class SensorModel {
  final double temperature;
  final double humidity;
  final double pH;
  final double npk;
  final double agirmetal;
  final String? timestamp; // Analiz sayfasındaki tarih verisi için

  SensorModel({
    required this.temperature,
    required this.humidity,
    required this.pH,
    required this.npk,
    required this.agirmetal,
    this.timestamp,
  });

  // Firebase'den gelen karmaşık Map verisini otomatik olarak Model'e çeviren fabrika
  factory SensorModel.fromMap(Map<dynamic, dynamic> map, [String? time]) {
    // Gelen verinin int, double veya String olma ihtimaline karşı güvenli dönüştürücü
    double toDouble(dynamic val) => (val is num) ? val.toDouble() : double.tryParse(val?.toString() ?? '0') ?? 0.0;

    return SensorModel(
      temperature: toDouble(map['sicaklik']),
      humidity: toDouble(map['nem']),
      pH: toDouble(map['ph']),
      npk: toDouble(map['isik'] ?? map['npk']), // Orijinal koddaki eşleşmene göre
      agirmetal: toDouble(map['topraknem'] ?? map['agirmetal']), // Orijinal koddaki eşleşmene göre
      timestamp: time,
    );
  }
}