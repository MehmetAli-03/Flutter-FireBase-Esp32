import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:toprak_3/pages/home/oneri_page.dart';
import 'package:toprak_3/pages/auth/profil_sayfasi.dart';
import 'package:toprak_3/pages/home/genel_veri_analizi.dart';
import 'package:toprak_3/pages/ai/yapayzeka.dart';
import 'package:toprak_3/pages/home/rapor.dart';
import '../../services/konum/konum_service.dart';
import '../auth/giris_ekrani.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _city = "Konum alınıyor...";
  String? _kullaniciAdi;

  // Tasarım Renkleri
  final Color primaryGreen = const Color(0xFF1B3D17); // Koyu elit yeşil
  final Color accentGreen = const Color(0xFF5DB075);  // Modern fıstık yeşili
  final Color bgWhite = const Color(0xFFFBFDFA);      // Tertemiz arka plan

  @override
  void initState() {
    super.initState();
    _getLocation();
    _getUserName();
  }

  void _getLocation() async {
    try {
      String city = await Location().getLocation();
      setState(() => _city = city);
    } catch (e) {
      setState(() => _city = "Konum bulunamadı");
    }
  }

  void _getUserName() {
    final user = FirebaseAuth.instance.currentUser;
    setState(() => _kullaniciAdi = user?.displayName ?? "Değerli Çiftçimiz");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgWhite,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            _buildWelcomeHeader(),
            const SizedBox(height: 20),
            _buildWeatherActionCard(), // Modern hava durumu widget'ı
            const SizedBox(height: 30),
            _buildRainAIHero(), // Yapay zeka asistanı (Göz Alıcı)
            const SizedBox(height: 35),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: const Text(
                "Tarla Yönetim Paneli",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.5),
              ),
            ),
            const SizedBox(height: 15),
            _buildActionGrid(), // Menü kartları (Grid Yapısı)
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      centerTitle: false,
      title: Padding(
        padding: const EdgeInsets.only(left: 8.0),
        child: Text(
          "TOPRAKGÖZ",
          style: TextStyle(
              color: primaryGreen,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              fontSize: 18
          ),
        ),
      ),
      actions: [
        // PROFİL İKONU (YENİ EKLENDİ)
        IconButton(
          onPressed: () {
            Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilSayfasi())
            );
          },
          icon: Icon(Icons.account_circle_outlined, color: primaryGreen, size: 26),
        ),
        // ÇIKIŞ BUTONU (MEVCUT)
        Padding(
          padding: const EdgeInsets.only(right: 15.0),
          child: IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const GirisEkrani()),
                      (route) => false
              );
            },
            icon: Icon(Icons.logout_rounded, color: Colors.red[300], size: 22),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Merhaba,", style: TextStyle(color: Colors.grey[500], fontSize: 16, fontWeight: FontWeight.w500)),
              Text("$_kullaniciAdi", style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: primaryGreen, letterSpacing: -0.5)),
            ],
          ),
          const CircleAvatar(
            radius: 25,
            backgroundImage: NetworkImage('https://cdn-icons-png.flaticon.com/512/1996/1996055.png'),
            backgroundColor: Colors.transparent,
          )
        ],
      ),
    );
  }

  Widget _buildWeatherActionCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.wb_sunny_rounded, color: Colors.orange, size: 28),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_city, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Text("Bugün hava açık", style: TextStyle(color: Colors.grey[500], fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRainAIHero() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      width: double.infinity,
      // Sabit height: 150 yerine, minimum yükseklik veriyoruz.
      // Böylece içerik sığmazsa kart kendi kendine uzayacak.
      constraints: const BoxConstraints(minHeight: 160),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(35),
        gradient: LinearGradient(
          colors: [primaryGreen, const Color(0xFF3E6B34)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: Stack(
          children: [
            Positioned(
              right: -25,
              bottom: -25,
              child: Icon(
                Icons.auto_awesome,
                color: Colors.white.withOpacity(0.08),
                size: 140, // İkonu biraz küçülttük
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(25.0),
              // Column'un kapladığı alanı minimumda tutuyoruz
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "ASİSTAN: RAIN",
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Toprağın sesini\nduymak ister misin?",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16), // Boşluğu biraz daha kontrollü verdik
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => GeminiChatPage()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        "Sohbete Başla",
                        style: TextStyle(
                          color: primaryGreen,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildActionGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
        childAspectRatio: 0.9,
        children: [
          _buildMenuCard(
            context,
            "Veri Analizi",
            "Canlı Raporlar",
            Icons.bar_chart_rounded,
            accentGreen,
                () => Navigator.push(context, MaterialPageRoute(builder: (context) => AnalizSayfasi())),
          ),
          _buildMenuCard(
            context,
            "Öneriler",
            "Akıllı Çözümler",
            Icons.lightbulb_outline_rounded,
            Colors.amber[600]!,
                () => Navigator.push(context, MaterialPageRoute(builder: (context) => OneriSayfasi())),
          ),
          _buildMenuCard(
            context,
            "Toprak Raporu",
            "Genel Rapor",
            Icons.file_copy_sharp,
            Colors.blue[400]!,
                () => Navigator.push(context, MaterialPageRoute(builder: (context) => ToprakSayfasi())),
          ),
          _buildMenuCard(
            context,
            "Ayarlar",
            "Sistem Yönetimi",
            Icons.settings_suggest_rounded,
            Colors.blueGrey,
                () {},
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, String sub, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(15)),
              child: Icon(icon, color: color, size: 26),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: -0.5)),
                Text(sub, style: TextStyle(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w600)),
              ],
            )
          ],
        ),
      ),
    );
  }
}