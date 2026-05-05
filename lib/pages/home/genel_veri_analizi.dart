import 'package:flutter/material.dart';
import 'package:toprak_3/pages/analiz/sicaklik_analiz.dart';
import 'package:toprak_3/pages/analiz/nem_analiz.dart';
import 'package:toprak_3/pages/analiz/ph_analiz.dart';
import 'package:toprak_3/pages/auth/profil_sayfasi.dart';

import '../../model/veri/sensor_model.dart';
import '../../services/analiz/sensor_service.dart';


class AnalizSayfasi extends StatelessWidget {
  final SensorService _sensorService = SensorService(); // Servisi çağırdık

  // --- PREMIUM RENK PALETİ ---
  static const Color kPrimaryDark = Color(0xFF00241F);
  static const Color kDeepEmerald = Color(0xFF004D40);
  static const Color kElectricGreen = Color(0xFF00E676);
  static const Color kBgGrey = Color(0xFFF0F4F1);

  String _formatDateTime(String? raw) {
    if (raw == null) return "Bilinmeyen Tarih";
    try {
      List<String> parts = raw.split('_');
      String date = parts[0].replaceAll('-', '.');
      String time = parts[1].split('-').take(2).join(':');
      return "$date • $time";
    } catch (e) { return raw; }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgGrey,
      appBar: _buildPremiumAppBar(context),
      body: StreamBuilder<SensorModel?>(
        stream: _sensorService.sonVeriStream, // Artık Firebase yerine Servisi dinliyoruz
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data != null) {
            final SensorModel data = snapshot.data!;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // 1. ÜST SİSTEM DURUM BARI
                  _buildSystemStatusBar(_formatDateTime(data.timestamp)),

                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2. ANA VERİ KARTI
                        _buildMainDataHero(data),

                        const SizedBox(height: 32),

                        const Text(
                          "Sensör Katmanları",
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kPrimaryDark, letterSpacing: -0.5),
                        ),
                        const SizedBox(height: 16),

                        // 3. MODERN SENSÖR GRID
                        _buildModernGrid(context, data),

                        const SizedBox(height: 30),

                        // 4. ALT BİLGİ PANELİ
                        _buildTechnicalInfoNote(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else {
            return const Center(child: CircularProgressIndicator(color: kDeepEmerald));
          }
        },
      ),
    );
  }

  AppBar _buildPremiumAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: const Text("SİSTEM ANALİZİ",
          style: TextStyle(color: kPrimaryDark, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2)),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: kPrimaryDark, size: 18),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilSayfasi())),
          icon: const Icon(Icons.account_circle_outlined, color: kPrimaryDark),
        ),
      ],
    );
  }

  Widget _buildSystemStatusBar(String time) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      color: kPrimaryDark,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.sensors, color: kElectricGreen, size: 16),
              const SizedBox(width: 8),
              const Text("OTONOM ÜNİTE BAĞLI", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
          Text(time, style: const TextStyle(color: Colors.white70, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildMainDataHero(SensorModel data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kDeepEmerald, kPrimaryDark]),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: kDeepEmerald.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("ORTALAMA VERİMLİLİK", style: TextStyle(color: kElectricGreen, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 8),
          const Text("%94", style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w900)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildHeroStat("Sıcaklık", "${data.temperature.toInt()}°C"),
              _buildHeroStat("Nem", "%${data.humidity.toInt()}"),
              _buildHeroStat("pH Skoru", data.pH.toStringAsFixed(1)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildHeroStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildModernGrid(BuildContext context, SensorModel data) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _buildTechCard(context, "Sıcaklık", "${data.temperature.toInt()}°", Icons.thermostat, Colors.orange, () => Navigator.push(context, MaterialPageRoute(builder: (_) => AyrintiSayfasi()))),
        _buildTechCard(context, "Nem", "%${data.humidity.toInt()}", Icons.water_drop, Colors.blue, () => Navigator.push(context, MaterialPageRoute(builder: (_) => NemAyrintiSayfasi()))),
        _buildTechCard(context, "Toprak pH", data.pH.toStringAsFixed(1), Icons.science, Colors.purple, () => Navigator.push(context, MaterialPageRoute(builder: (_) => PhAyrintiSayfasi()))),
        _buildTechCard(context, "Azot (N)", "124 mg", Icons.eco, Colors.green, () {}),
      ],
    );
  }

  Widget _buildTechCard(BuildContext context, String title, String value, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 28),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kPrimaryDark)),
                Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[500])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicalInfoNote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kDeepEmerald.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kDeepEmerald.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: kDeepEmerald, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "Veriler LoRa üzerinden otonom robot tarafından 5 dakikada bir güncellenmektedir.",
              style: TextStyle(fontSize: 11, color: Colors.grey[700], fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }
}