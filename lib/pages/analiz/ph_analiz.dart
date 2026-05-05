import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:toprak_3/services/analiz/analiz_firebase_sevices.dart';
import '../home/genel_veri_analizi.dart';
import '../../model/veri/chart_data_model.dart';

class PhAyrintiSayfasi extends StatefulWidget {
  @override
  _PhAyrintiSayfasiState createState() => _PhAyrintiSayfasiState();
}

class _PhAyrintiSayfasiState extends State<PhAyrintiSayfasi> {
  final FirebaseService _firebaseService = FirebaseService();
  StreamSubscription<DatabaseEvent>? _veriAboneligi;

  List<Map<String, String>> gecmisVeriler = [];
  List<FlSpot> phVerileri = [];
  double ortalamaPh = 0.0;

  // --- PREMIUM LAB-TECH RENK PALETİ ---
  static const Color kPrimaryDark = Color(0xFF00241F);
  static const Color kLabPurple = Color(0xFF6A1B9A);
  static const Color kNeonPurple = Color(0xFFE040FB);
  static const Color kBgGrey = Color(0xFFF1F5F2);

  @override
  void initState() {
    super.initState();
    _listenDatabase();
  }

  void _listenDatabase() {
    _veriAboneligi = _firebaseService.veriRef.onValue.listen((event) {
      if (event.snapshot.exists) {
        final Map veriMap = Map<String, dynamic>.from(event.snapshot.value as Map);
        ChartDataModel islenmisVeri = _firebaseService.verileriIsle(veriMap, 'ph', '');

        if (mounted) {
          setState(() {
            gecmisVeriler = islenmisVeri.gecmisVeriler;
            phVerileri = islenmisVeri.spotVerileri;
            ortalamaPh = islenmisVeri.ortalama;
          });
        }
        _firebaseService.ortalamaKaydet('ph', islenmisVeri.ortalama);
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
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildStatusBar(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildMainMetricCard(),
                  const SizedBox(height: 32),
                  const Text("Asidite / Bazik Trend Analizi",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kPrimaryDark)),
                  const SizedBox(height: 16),
                  _buildModernChartCard(),
                  const SizedBox(height: 32),
                  const Text("Kimyasal Analiz Günlüğü",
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
          const Text("PROBE ID: PH_SENSE_09", style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
          Row(
            children: const [
              Icon(Icons.biotech, color: kNeonPurple, size: 14),
              SizedBox(width: 8),
              Text("LAB ANALİZİ AKTİF", style: TextStyle(color: kNeonPurple, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: kPrimaryDark, size: 18),
        onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => AnalizSayfasi())),
      ),
      title: const Text("pH SEVİYESİ",
          style: TextStyle(color: kPrimaryDark, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 2)),
      centerTitle: true,
    );
  }

  Widget _buildMainMetricCard() {
    String currentPh = gecmisVeriler.isNotEmpty ? gecmisVeriler.last['ph']! : '7.00';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kLabPurple, Color(0xFF4A148C)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: kLabPurple.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("TOPRAK KİMYASI", style: TextStyle(color: kNeonPurple, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 4),
              Text(currentPh, style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(8)),
                child: Text("Ortalama: ${ortalamaPh.toStringAsFixed(2)} pH",
                    style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const Icon(Icons.science_rounded, color: Colors.white10, size: 80),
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
          minY: 0, maxY: 14,
          gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 2, getDrawingHorizontalLine: (v) => FlLine(color: kBgGrey, strokeWidth: 1)),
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
              spots: phVerileri,
              isCurved: true,
              color: kLabPurple,
              barWidth: 5,
              dotData: FlDotData(show: true, getDotPainter: (spot, p, b, i) => FlDotCirclePainter(radius: 4, color: kNeonPurple, strokeWidth: 2, strokeColor: Colors.white)),
              belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [kLabPurple.withOpacity(0.2), Colors.transparent], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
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
              const Icon(Icons.analytics_outlined, color: Colors.blueGrey, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(veri['tarih']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: kPrimaryDark)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: kBgGrey, borderRadius: BorderRadius.circular(8)),
                child: Text(veri['ph']!, style: const TextStyle(color: kLabPurple, fontWeight: FontWeight.w900, fontSize: 14)),
              ),
            ],
          ),
        );
      },
    );
  }
}