import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../home/genel_veri_analizi.dart';

class AyrintiSayfasi extends StatefulWidget {
  @override
  _AyrintiSayfasiState createState() => _AyrintiSayfasiState();
}

class _AyrintiSayfasiState extends State<AyrintiSayfasi> {
  late DatabaseReference ref;
  StreamSubscription<DatabaseEvent>? _veriAboneligi;

  List<Map<String, String>> gecmisVeriler = [];
  List<FlSpot> sicaklikVerileri = [];
  double ortalamaSicaklik = 0.0;

  // --- PREMİUM TECH RENK PALETİ ---
  static const Color kPrimaryDark = Color(0xFF00241F);
  static const Color kDeepEmerald = Color(0xFF004D40);
  static const Color kElectricGreen = Color(0xFF00E676);
  static const Color kBgGrey = Color(0xFFF1F5F2);

  @override
  void initState() {
    super.initState();
    ref = FirebaseDatabase.instance.ref().child("veri");
    _setupDataSubscription();
  }

  void _setupDataSubscription() {
    _veriAboneligi = ref.onValue.listen((event) {
      final snapshot = event.snapshot;
      if (snapshot.exists) {
        final Map veriMap = Map<String, dynamic>.from(snapshot.value as Map);
        final sortedKeys = veriMap.keys.toList()..sort();

        List<Map<String, String>> yeniGecmisVeriler = [];
        List<FlSpot> yeniSicaklikVerileri = [];

        int index = 0;
        // Son 10 veriyi alalım ki grafik daha akıcı olsun
        for (var key in sortedKeys.reversed.take(10).toList().reversed) {
          final item = Map<String, dynamic>.from(veriMap[key]);
          double sicaklikDegeri = (item['sicaklik'] is int)
              ? (item['sicaklik'] as int).toDouble()
              : (item['sicaklik'] as double?) ?? 0.0;

          yeniGecmisVeriler.add({
            'tarih': key.replaceAll('_', ' ').replaceAll('-', ':'),
            'sicaklik': '${sicaklikDegeri.toStringAsFixed(1)}°C',
          });

          yeniSicaklikVerileri.add(FlSpot(index.toDouble(), sicaklikDegeri));
          index++;
        }

        double ortalama = yeniSicaklikVerileri.isNotEmpty
            ? yeniSicaklikVerileri.map((e) => e.y).reduce((a, b) => a + b) / yeniSicaklikVerileri.length
            : 0.0;

        setState(() {
          gecmisVeriler = yeniGecmisVeriler;
          sicaklikVerileri = yeniSicaklikVerileri;
          ortalamaSicaklik = ortalama;
        });

        FirebaseDatabase.instance.ref("ortalamalar/sicaklik").set(
            double.parse(ortalama.toStringAsFixed(1))
        );
      }
    });
  }

  @override
  void dispose() {
    _veriAboneligi?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgGrey,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Üst Durum Barı (Analiz sayfasıyla uyumlu)
            _buildStatusBar(),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildMainMetricCard(),
                  const SizedBox(height: 32),

                  const Text("Sıcaklık Trend Analizi",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kPrimaryDark)),
                  const SizedBox(height: 16),
                  _buildModernChartCard(),

                  const SizedBox(height: 32),
                  const Text("Veri Günlüğü",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kPrimaryDark)),
                  const SizedBox(height: 16),
                  _buildHistoryLogs(),
                  const SizedBox(height: 40),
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
        children: [
          const Text("SENSÖR ID: TEMP_01", style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
          Row(
            children: const [
              Icon(Icons.circle, color: kElectricGreen, size: 8),
              SizedBox(width: 8),
              Text("CANLI VERİ AKIŞI", style: TextStyle(color: kElectricGreen, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: kPrimaryDark, size: 18),
        onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => AnalizSayfasi())),
      ),
      title: const Text("TERMOMETRİK ANALİZ",
          style: TextStyle(color: kPrimaryDark, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 2)),
      centerTitle: true,
    );
  }

  Widget _buildMainMetricCard() {
    String currentTemp = gecmisVeriler.isNotEmpty ? gecmisVeriler.last['sicaklik']! : '--°C';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kDeepEmerald, kPrimaryDark]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: kDeepEmerald.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("ANLIK ÖLÇÜM", style: TextStyle(color: kElectricGreen, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 4),
              Text(currentTemp, style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(8)),
                child: Text("Ortalama: ${ortalamaSicaklik.toStringAsFixed(1)}°C",
                    style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const Icon(Icons.thermostat_auto_rounded, color: Colors.white10, size: 80),
        ],
      ),
    );
  }

  Widget _buildModernChartCard() {
    return Container(
      height: 280,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 24, 24, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 5, getDrawingHorizontalLine: (value) => FlLine(color: kBgGrey, strokeWidth: 1)),
          titlesData: FlTitlesData(
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() < gecmisVeriler.length && value.toInt() % 2 == 0) {
                    String time = gecmisVeriler[value.toInt()]['tarih']!.split(' ').last;
                    return Text(time.substring(0, 5), style: TextStyle(color: Colors.grey[400], fontSize: 10, fontWeight: FontWeight.bold));
                  }
                  return const Text("");
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: sicaklikVerileri,
              isCurved: true,
              color: kDeepEmerald,
              barWidth: 5,
              dotData: FlDotData(show: true, getDotPainter: (spot, p, b, i) => FlDotCirclePainter(radius: 4, color: kElectricGreen, strokeWidth: 2, strokeColor: Colors.white)),
              belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [kDeepEmerald.withOpacity(0.2), Colors.transparent], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryLogs() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: gecmisVeriler.length,
      itemBuilder: (context, index) {
        final reversedIndex = gecmisVeriler.length - 1 - index;
        final veri = gecmisVeriler[reversedIndex];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              const Icon(Icons.access_time_rounded, color: Colors.grey, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(veri['tarih']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: kPrimaryDark)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: kBgGrey, borderRadius: BorderRadius.circular(8)),
                child: Text(veri['sicaklik']!, style: const TextStyle(color: kDeepEmerald, fontWeight: FontWeight.w900, fontSize: 14)),
              ),
            ],
          ),
        );
      },
    );
  }
}