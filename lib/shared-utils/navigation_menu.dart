import 'package:flutter/material.dart';
import 'package:toprak_3/pages/home/ana_sayfa.dart';
import 'package:toprak_3/pages/home/genel_veri_analizi.dart';
import 'package:toprak_3/pages/home/oneri_page.dart';
import 'package:toprak_3/pages/ai/yapayzeka.dart';

class NavigationMenu extends StatefulWidget {
  const NavigationMenu({super.key});

  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {
  int _selectedIndex = 0;

  // Sayfa Listesi
  final List<Widget> _pages = [
    HomePage(),        // Index 0
    AnalizSayfasi(),   // Index 1
    const SizedBox(),  // Index 2 (Boş - Ortadaki Buton İçin Yer Tutucu)
    const OneriSayfasi(), // Index 3
    const Center(child: Text("Ayarlar Sayfası")), // Index 4 (Veya profil sayfan)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // BottomBar'ın arkasının görünmesini sağlar (Şeffaflık için)
      body: _pages[_selectedIndex],

      // ORTADAKİ BÜYÜK AI BUTONU
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const GeminiChatPage())),
        backgroundColor: const Color(0xFF1B3D17),
        elevation: 8,
        shape: const CircleBorder(),
        child: const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
      ),

      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        clipBehavior: Clip.antiAlias,
        color: Colors.white,
        elevation: 20,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_rounded, "Ana Sayfa", 0),
              _buildNavItem(Icons.analytics_rounded, "Analiz", 1),
              const SizedBox(width: 40), // FloatingActionButton için boşluk
              _buildNavItem(Icons.lightbulb_rounded, "Öneriler", 3),
              _buildNavItem(Icons.person_rounded, "Profil", 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xFF1B3D17) : Colors.grey[400],
            size: 26,
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? const Color(0xFF1B3D17) : Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }
}