import 'package:flutter/material.dart';
import '../../model/veri/sensor_model.dart';
import '../../services/analiz/sensor_service.dart';
import 'ana_sayfa.dart';

class OneriSayfasi extends StatefulWidget {
  const OneriSayfasi({super.key});

  @override
  State<OneriSayfasi> createState() => _OneriSayfasiState();
}

class _OneriSayfasiState extends State<OneriSayfasi> {
  final SensorService _sensorService = SensorService(); // Servisi çağırdık

  // --- PREMIUM AGRO-TECH RENK PALETİ ---
  static const Color kPrimaryDark = Color(0xFF00241F);
  static const Color kDeepEmerald = Color(0xFF004D40);
  static const Color kElectricGreen = Color(0xFF00E676);
  static const Color kBgGrey = Color(0xFFF0F4F1);

  SensorModel data = SensorModel(temperature: 19, humidity: 50, pH: 4, npk: 12000, agirmetal: 25);
  final Map<String, bool> expanded = {};

  final Map<String, Map<String, dynamic>> crops = {
    'Fıstık': {'ranges': {'temperature': [20.0, 30.0], 'humidity': [50.0, 70.0], 'pH': [6.0, 7.0], 'npk': [10000.0, 20000.0], 'agirmetal': [30.0, 50.0]}, 'image': 'assets/fıstık.jpg'},
    'Elma': {'ranges': {'temperature': [15.0, 25.0], 'humidity': [60.0, 80.0], 'pH': [6.0, 7.5], 'npk': [5000.0, 15000.0], 'agirmetal': [40.0, 60.0]}, 'image': 'assets/elma.jpg'},
    'Ceviz': {'ranges': {'temperature': [18.0, 28.0], 'humidity': [50.0, 70.0], 'pH': [6.0, 7.5], 'npk': [8000.0, 16000.0], 'agirmetal': [30.0, 55.0]}, 'image': 'assets/ceviz.jpg'},
    'Fındık': {'ranges': {'temperature': [16.0, 24.0], 'humidity': [60.0, 85.0], 'pH': [5.5, 6.5], 'npk': [7000.0, 12000.0], 'agirmetal': [35.0, 60.0]}, 'image': 'assets/fındık.jpg'},
    'Badem': {'ranges': {'temperature': [20.0, 30.0], 'humidity': [30.0, 60.0], 'pH': [6.0, 7.5], 'npk': [10000.0, 18000.0], 'agirmetal': [25.0, 45.0]}, 'image': 'assets/badem.jpg'},
  };

  @override
  void initState() {
    super.initState();
    crops.keys.forEach((k) => expanded[k] = false);
    _initServiceListener();
  }

  void _initServiceListener() {
    // Artık sadece servisi dinliyoruz, Firebase kodu yok
    _sensorService.ortalamalarStream.listen((sensorVerisi) {
      if (mounted) {
        setState(() {
          data = sensorVerisi;
        });
      }
    });
  }

  int _calculateCompatibility(String cropName) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgGrey,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildStatusBar(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryHeader(),
                  const SizedBox(height: 32),
                  const Text(
                    "Algoritmik Analiz Sonuçları",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kPrimaryDark, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 16),
                  ...crops.keys.map((crop) => _buildModernCropCard(crop)).toList(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      color: kPrimaryDark,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text("MOTOR DURUMU: ANALİZ EDİLİYOR", style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
          Icon(Icons.query_stats_rounded, color: kElectricGreen, size: 14),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      centerTitle: true,
      title: const Text("AKILLI ÖNERİLER", style: TextStyle(color: kPrimaryDark, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 14)),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: kPrimaryDark, size: 18),
        onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePage())),
      ),
    );
  }

  Widget _buildSummaryHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kDeepEmerald, kPrimaryDark]),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: kDeepEmerald.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("TARLA PROFİLİ", style: TextStyle(color: kElectricGreen, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _headerIconItem(Icons.thermostat_rounded, "${data.temperature.toInt()}°C", "Sıcaklık"),
              _headerIconItem(Icons.water_drop_rounded, "%${data.humidity.toInt()}", "Nem"),
              _headerIconItem(Icons.science_rounded, "pH ${data.pH.toStringAsFixed(1)}", "Toprak"),
              _headerIconItem(Icons.eco_rounded, "Optimum", "NPK"),
            ],
          )
        ],
      ),
    );
  }

  Widget _headerIconItem(IconData icon, String val, String label) {
    return Column(children: [
      Icon(icon, color: Colors.white24, size: 24),
      const SizedBox(height: 8),
      Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
      Text(label, style: const TextStyle(color: Colors.white54, fontSize: 9)),
    ]);
  }

  Widget _buildModernCropCard(String name) {
    final int percent = _calculateCompatibility(name);
    Color statusColor = percent > 75 ? kElectricGreen : (percent > 50 ? Colors.orange : Colors.redAccent);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          width: 50, height: 50,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), image: DecorationImage(image: AssetImage(crops[name]!['image']), fit: BoxFit.cover)),
          child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Colors.black12)),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: kPrimaryDark)),
        subtitle: Row(
          children: [
            const Text("Uyumluluk Score:", style: TextStyle(fontSize: 11)),
            const SizedBox(width: 4),
            Text("%$percent", style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11)),
          ],
        ),
        trailing: Icon(Icons.keyboard_arrow_down_rounded, color: kPrimaryDark.withOpacity(0.5)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: _buildDetailGrid(name),
          )
        ],
      ),
    );
  }

  Widget _buildDetailGrid(String name) {
    final ranges = crops[name]!['ranges'] as Map<String, dynamic>;
    return Column(
      children: [
        const Divider(height: 30),
        _buildMetricRow("Termal Tolerans", "${data.temperature.toInt()}°C", "${ranges['temperature'][0]}-${ranges['temperature'][1]}°C", (data.temperature >= ranges['temperature'][0] && data.temperature <= ranges['temperature'][1])),
        const SizedBox(height: 12),
        _buildMetricRow("Nem İhtiyacı", "%${data.humidity.toInt()}", "%${ranges['humidity'][0]}-${ranges['humidity'][1]}", (data.humidity >= ranges['humidity'][0] && data.humidity <= ranges['humidity'][1])),
        const SizedBox(height: 12),
        _buildMetricRow("Toprak pH", data.pH.toStringAsFixed(1), "${ranges['pH'][0]}-${ranges['pH'][1]}", (data.pH >= ranges['pH'][0] && data.pH <= ranges['pH'][1])),
      ],
    );
  }

  Widget _buildMetricRow(String label, String current, String ideal, bool isOk) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 10, fontWeight: FontWeight.bold)),
            Text(current, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: kPrimaryDark)),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: isOk ? kElectricGreen.withOpacity(0.1) : Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Text("İdeal: $ideal", style: TextStyle(color: isOk ? kDeepEmerald : Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
        )
      ],
    );
  }
}