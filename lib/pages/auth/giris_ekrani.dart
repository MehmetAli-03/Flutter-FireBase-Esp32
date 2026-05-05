import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:toprak_3/pages/home/ana_sayfa.dart';
import '../../shared-utils/navigation_menu.dart';
import '../../services/auth/auth_service.dart';
import 'kayit_ol_ekrani.dart';

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  final Color primaryGreen = const Color(0xFF1B3D17);
  final Color accentGreen = const Color(0xFF5DB075);
  final Color bgGrey = const Color(0xFFF8FAF8);

  String email = "";
  String sifre = "";
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _checkUserSession();
  }

  void _checkUserSession() {
    _authService.authDurumu.listen((User? user) {
      if (user != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGrey,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
                    ),
                    child: Image.asset('assets/ztoprakgöz.png', height: 100),
                  ),
                  const SizedBox(height: 30),
                  Text("Tekrar Hoş Geldin", style: TextStyle(color: primaryGreen, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
                  const SizedBox(height: 8),
                  Text("Tarlanı akıllıca yönetmeye hazır mısın?", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600], fontSize: 15, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 40),
                  _buildModernInput(
                    hint: "E-posta Adresi",
                    icon: Icons.alternate_email_rounded,
                    onChanged: (val) => email = val,
                    validator: (val) => (val == null || !val.contains('@')) ? "Geçerli bir mail giriniz" : null,
                  ),
                  const SizedBox(height: 20),
                  _buildModernInput(
                    hint: "Şifre",
                    icon: Icons.lock_outline_rounded,
                    obscure: !_isPasswordVisible,
                    suffix: IconButton(
                      icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                      onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                    ),
                    onChanged: (val) => sifre = val,
                    validator: (val) => (val == null || val.length < 6) ? "Şifre çok kısa" : null,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(onPressed: () {}, child: Text("Şifremi Unuttum?", style: TextStyle(color: accentGreen, fontWeight: FontWeight.bold, fontSize: 13))),
                  ),
                  const SizedBox(height: 20),
                  _buildLargeButton(text: "Giriş Yap", color: primaryGreen, onPressed: girisYap),
                  const SizedBox(height: 15),
                  _buildLargeButton(text: "Hesap Oluştur", color: Colors.white, textColor: primaryGreen, isOutlined: true, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const KayitOlEkrani()))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernInput({required String hint, required IconData icon, bool obscure = false, Widget? suffix, required Function(String) onChanged, required String? Function(String?) validator}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))]),
      child: TextFormField(
        obscureText: obscure, onChanged: onChanged, validator: validator, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        decoration: InputDecoration(prefixIcon: Icon(icon, color: accentGreen, size: 22), suffixIcon: suffix, hintText: hint, hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15, fontWeight: FontWeight.w500), border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20)),
      ),
    );
  }

  Widget _buildLargeButton({required String text, required Color color, Color textColor = Colors.white, bool isOutlined = false, required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity, height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: textColor, elevation: isOutlined ? 0 : 4, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: isOutlined ? BorderSide(color: primaryGreen.withOpacity(0.1)) : BorderSide.none), shadowColor: primaryGreen.withOpacity(0.3)),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
      ),
    );
  }

  void girisYap() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await _authService.girisYap(email, sifre);
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const NavigationMenu()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e"), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating));
    }
  }
}