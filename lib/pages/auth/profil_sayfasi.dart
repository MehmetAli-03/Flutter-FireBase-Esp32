import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'giris_ekrani.dart';

class ProfilSayfasi extends StatefulWidget {
  const ProfilSayfasi({super.key});

  @override
  State<ProfilSayfasi> createState() => _ProfilSayfasiState();
}

class _ProfilSayfasiState extends State<ProfilSayfasi> {
  final User? user = FirebaseAuth.instance.currentUser;

  // Tasarım Renkleri (Tanıtım sayfasıyla uyumlu)
  static const Color kPrimaryDark = Color(0xFF00241F);
  static const Color kDeepEmerald = Color(0xFF004D40);
  static const Color kElectricGreen = Color(0xFF00E676);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: const Text("PROFİL", style: TextStyle(color: kPrimaryDark, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.2)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: kPrimaryDark),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // 1. PROFİL FOTOĞRAFI VE İSİM
            _buildProfileHeader(),
            const SizedBox(height: 30),

            // 2. KULLANICI BİLGİLERİ KARTI
            _buildInfoSection(),

            const SizedBox(height: 20),

            // 3. AYARLAR VE GÜVENLİK
            _buildSettingsSection(context),

            const SizedBox(height: 40),

            // ÇIKIŞ BUTONU
            _buildLogoutButton(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: kDeepEmerald, width: 3),
              ),
              child: const CircleAvatar(
                radius: 55,
                backgroundColor: Colors.white,
                child: Icon(Icons.person_rounded, size: 60, color: kDeepEmerald),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(color: kElectricGreen, shape: BoxShape.circle),
              child: const Icon(Icons.edit_rounded, size: 18, color: kPrimaryDark),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(
          user?.displayName ?? "İsim Belirtilmemiş",
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kPrimaryDark),
        ),
        Text(
          user?.email ?? "mail@toprakgoz.com",
          style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          _buildInfoTile(Icons.alternate_email_rounded, "E-posta", user?.email ?? "-"),
          const Divider(height: 30),
          _buildInfoTile(Icons.location_city_rounded, "Şehir", "Gaziantep / Türkiye"), // Burayı dinamik yapabilirsin
          const Divider(height: 30),
          _buildInfoTile(Icons.verified_user_outlined, "Hesap Durumu", "Onaylı Kullanıcı"),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 32, bottom: 12),
          child: Text("HESAP AYARLARI", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5)),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              _buildMenuTile(Icons.lock_outline_rounded, "Şifre Değiştir", () {}),
              _buildMenuTile(Icons.privacy_tip_outlined, "Gizlilik Politikası", () {}),
              _buildMenuTile(Icons.description_outlined, "Veri Kullanımı", () {}),
              _buildMenuTile(Icons.help_outline_rounded, "Destek Al", () {}),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: kDeepEmerald, size: 22),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kPrimaryDark)),
          ],
        ),
      ],
    );
  }

  Widget _buildMenuTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: kPrimaryDark, size: 22),
      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: OutlinedButton(
        onPressed: () async {
          await FirebaseAuth.instance.signOut();
          if (!mounted) return;
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const GirisEkrani()), (route) => false);
        },
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 55),
          side: const BorderSide(color: Colors.redAccent, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: const Text("OTURUMU KAPAT", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ),
    );
  }
}