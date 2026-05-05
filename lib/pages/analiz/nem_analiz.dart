import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:toprak_3/services/analiz/analiz_firebase_sevices.dart';
import '../home/genel_veri_analizi.dart';
import '../../model/veri/chart_data_model.dart';

class NemAyrintiSayfasi extends StatefulWidget {
  @override
  _NemAyrintiSayfasiState createState() => _NemAyrintiSayfasiState();
}

class _NemAyrintiSayfasiState extends State<NemAyrintiSayfasi> {
  final FirebaseService _firebaseService = FirebaseService();
  StreamSubscription<DatabaseEvent>? _veriAboneligi;

  List<Map<String, String>> gecmisVeriler = [];
  List<FlSpot> nemVerileri = [];
  double ortalamaNem = 0.0;

  // --- PREMIUM TECH MAVİ PALETİ ---
  static const Color kPrimaryDark = Color(0xFF00241F);
  static const Color kDeepBlue = Color(0xFF0D47A1);
  static const Color kElectricBlue = Color(0xFF00B0FF);
  static const Color kBgGrey = Color(0xFFF1F5F2);

  @override
  void initState() {
    super.initState();
    _listenData();
  }

  void _listenData() {
    _veriAboneligi = _firebaseService.veriRef.onValue.listen((event) {
      if (event.snapshot.exists) {
        final Map veriMap = Map<String, dynamic>.from(event.snapshot.value as Map);
        ChartDataModel islenmisVeri = _firebaseService.verileriIsle(veriMap, 'nem', '%');

        if (mounted) {
          setState(() {
            gecmisVeriler = islenmisVeri.gecmisVeriler;
            nemVerileri = islenmisVeri.spotVerileri;
            ortalamaNem = islenmisVeri.ortalama;
          });
        }
        _firebaseService.ortalamaKaydet('nem', islenmisVeri.ortalama);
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
                  const Text("Hidrometrik Trend Analizi",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kPrimaryDark)),
                  const SizedBox(height: 16),
                  _buildModernChartCard(),
                  const SizedBox(height: 32),
                  const Text("Sıvı Doygunluk Kayıtları",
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
          const Text("SENSÖR ID: HUM_01", style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
          Row(
            children: const [
              Icon(Icons.circle, color: kElectricBlue, size: 8),
              SizedBox(width: 8),
              Text("HİDROMETRE AKTİF", style: TextStyle(color: kElectricBlue, fontSize: 10, fontWeight: FontWeight.bold)),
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
      title: const Text("NEM ANALİZİ",
          style: TextStyle(color: kPrimaryDark, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 2)),
      centerTitle: true,
    );
  }

  Widget _buildMainMetricCard() {
    String currentNem = gecmisVeriler.isNotEmpty ? gecmisVeriler.last['nem']! : '--%';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kDeepBlue, Color(0xFF01579B)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: kDeepBlue.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("HİDROMETRİK VERİ", style: TextStyle(color: kElectricBlue, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 4),
              Text(currentNem, style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(8)),
                child: Text("Ortalama: %${ortalamaNem.toStringAsFixed(1)}",
                    style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const Icon(Icons.water_drop_rounded, color: Colors.white10, size: 80),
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
          gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (v) => FlLine(color: kBgGrey, strokeWidth: 1)),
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
              spots: nemVerileri,
              isCurved: true,
              color: kDeepBlue,
              barWidth: 5,
              dotData: FlDotData(show: true, getDotPainter: (spot, p, b, i) => FlDotCirclePainter(radius: 4, color: kElectricBlue, strokeWidth: 2, strokeColor: Colors.white)),
              belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [kDeepBlue.withOpacity(0.2), Colors.transparent], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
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
              const Icon(Icons.opacity_rounded, color: Colors.blueGrey, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(veri['tarih']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: kPrimaryDark)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: kBgGrey, borderRadius: BorderRadius.circular(8)),
                child: Text(veri['nem']!, style: const TextStyle(color: kDeepBlue, fontWeight: FontWeight.w900, fontSize: 14)),
              ),
            ],
          ),
        );
      },
    );
  }
}