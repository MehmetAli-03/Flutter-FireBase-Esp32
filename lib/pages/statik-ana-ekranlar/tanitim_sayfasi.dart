import 'package:flutter/material.dart';
import '../auth/giris_ekrani.dart';

class TanitimEkrani extends StatefulWidget {
  const TanitimEkrani({super.key});

  @override
  State<TanitimEkrani> createState() => _TanitimEkraniState();
}

class _TanitimEkraniState extends State<TanitimEkrani> {
  // --- TASARIM RENKLERİ ---
  static const Color kPrimaryDark = Color(0xFF00241F);
  static const Color kDeepEmerald = Color(0xFF004D40);
  static const Color kElectricGreen = Color(0xFF00E676);
  static const Color kBg = Color(0xFFF4F7F5);

  final PageController _pageController = PageController();
  int _activePage = 0;

  // Fotoğraf Listesi (Kendi assetlerinle değiştir)
  final List<String> _images = [
    'assets/hero1.png',
    'assets/roobot1.jpeg',

  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDynamicHero(context),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  _buildStatusChip(),
                  const SizedBox(height: 16),
                  const Text(
                    "Otonom Tarım ve Veri\nMadenciliği Ekosistemi",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: kPrimaryDark,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 1. KAYDIRILABİLİR FOTOĞRAF ALANI (CAROUSEL)
                  _buildImageSlider(),

                  const SizedBox(height: 40),

                  // 2. TEKNOLOJİ KATMANLARI (Boşluklar Daraltıldı)
                  const Text(
                    "Teknoloji Katmanları",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimaryDark),
                  ),
                  const SizedBox(height: 6), // Mesafeyi kısalttım kanka
                  _buildTechGrid(),

                  const SizedBox(height: 40),

                  // 3. ANA BUTON
                  _buildLaunchButton(context),

                  const SizedBox(height: 30),
                  _buildFooter(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- COMPONENTLER ---

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: const Text("TOPRAK GÖZ v1.0",
          style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 2)),
      actions: [
        TextButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GirisEkrani())),
          child: const Text("SİSTEME GİRİŞ", style: TextStyle(color: kElectricGreen, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildDynamicHero(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.32,
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [kPrimaryDark, kDeepEmerald]),
        borderRadius: BorderRadius.only(bottomRight: Radius.circular(80)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10, bottom: -10,
            child: Icon(Icons.hub_outlined, size: 180, color: Colors.white.withOpacity(0.05)),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 32, bottom: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text("TEKNOFEST 2026", style: TextStyle(color: kElectricGreen, fontWeight: FontWeight.bold, letterSpacing: 2)),
                Text("GELECEĞİN\nHASADI.", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildImageSlider() {
    return Column(
      children: [
        Container(
          height: 280,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: kPrimaryDark.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (int page) => setState(() => _activePage = page),
              itemCount: _images.length,
              itemBuilder: (context, index) {
                return Image.asset(_images[index], fit: BoxFit.cover);
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Sayfa Gösterge Noktaları
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_images.length, (index) => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 8,
            width: _activePage == index ? 24 : 8,
            decoration: BoxDecoration(
              color: _activePage == index ? kDeepEmerald : Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          )),
        ),
      ],
    );
  }

  Widget _buildTechGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _buildTechCard(Icons.auto_awesome_outlined, "AI Desteği", "Yapay zeka ile anlık teşhis."),
        _buildTechCard(Icons.grass, "Verimlilik", "Mahsul potansiyeli artırımı."),
        _buildTechCard(Icons.storage_rounded, "Veri Madenciliği", "Toprak katman analizi."),
        _buildTechCard(Icons.assessment_outlined, "Raporlama", "Detaylı PDF çıktıları."),
      ],
    );
  }

  Widget _buildTechCard(IconData icon, String title, String desc) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kDeepEmerald.withOpacity(0.1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kDeepEmerald, size: 24),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: kPrimaryDark)),
          const SizedBox(height: 2),
          Text(desc, style: const TextStyle(fontSize: 10, color: Colors.grey), maxLines: 2),
        ],
      ),
    );
  }

  Widget _buildLaunchButton(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GirisEkrani())),
      child: Container(
        width: double.infinity,
        height: 65,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [kDeepEmerald, kPrimaryDark]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: kDeepEmerald.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text("SİSTEMİ BAŞLAT", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2)),
            SizedBox(width: 12),
            Icon(Icons.rocket_launch_outlined, color: kElectricGreen, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.grey.withOpacity(0.2))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.circle, color: kElectricGreen, size: 8),
          SizedBox(width: 8),
          Text("SİSTEM DURUMU: AKTİF", style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: kPrimaryDark)),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return const Center(
      child: Opacity(
        opacity: 0.4,
        child: Text("PRECISION AGRICULTURE SOLUTIONS • 2026", style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ),
    );
  }
}