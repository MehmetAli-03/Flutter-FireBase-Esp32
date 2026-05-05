import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../model/auth/auth_model.dart';
import '../../services/auth/auth_service.dart';
import 'giris_ekrani.dart';

class KayitOlEkrani extends StatefulWidget {
  const KayitOlEkrani({super.key});

  @override
  State<KayitOlEkrani> createState() => _KayitOlEkraniState();
}

class _KayitOlEkraniState extends State<KayitOlEkrani> {
  final AuthService _authService = AuthService();

  final Color primaryGreen = const Color(0xFF1B3D17);
  final Color accentGreen = const Color(0xFF5DB075);
  final Color bgGrey = const Color(0xFFF8FAF8);

  final _formAnahtari = GlobalKey<FormState>();
  late String kullaniciAdi, telefon, email, sifre;
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGrey,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: primaryGreen, size: 20), onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Form(
              key: _formAnahtari,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: accentGreen.withOpacity(0.1), shape: BoxShape.circle),
                    child: Icon(Icons.person_add_rounded, size: 50, color: accentGreen),
                  ),
                  const SizedBox(height: 25),
                  Text("Yeni Hesap Oluştur", style: TextStyle(color: primaryGreen, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
                  const SizedBox(height: 8),
                  Text("ToprakGöz ailesine katıl ve verimini artır.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 35),

                  _buildModernInput(hint: "Kullanıcı Adı", icon: Icons.person_outline_rounded, onChanged: (val) => kullaniciAdi = val, validator: (val) => val == null || val.isEmpty ? 'İsim boş olamaz' : null),
                  const SizedBox(height: 15),
                  _buildModernInput(hint: "Telefon Numarası", icon: Icons.phone_android_rounded, keyboardType: TextInputType.phone, onChanged: (val) => telefon = val, validator: (val) => val == null || val.isEmpty ? 'Telefon boş olamaz' : null),
                  const SizedBox(height: 15),
                  _buildModernInput(hint: "E-posta Adresi", icon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress, onChanged: (val) => email = val, validator: (val) => (val != null && val.contains('@')) ? null : 'Geçerli bir mail girin'),
                  const SizedBox(height: 15),
                  _buildModernInput(
                      hint: "Şifre", icon: Icons.lock_open_rounded, obscure: !_isPasswordVisible,
                      suffix: IconButton(icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility, color: Colors.grey, size: 20), onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible)),
                      onChanged: (val) => sifre = val, validator: (val) => (val != null && val.length >= 6) ? null : 'Şifre en az 6 karakter olmalı'
                  ),
                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity, height: 60,
                    child: ElevatedButton(
                      onPressed: () { if (_formAnahtari.currentState!.validate()) kayitEkle(); },
                      style: ElevatedButton.styleFrom(backgroundColor: primaryGreen, foregroundColor: Colors.white, elevation: 4, shadowColor: primaryGreen.withOpacity(0.4), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                      child: const Text('Hesabı Oluştur', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Zaten bir hesabın var mı?", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500)),
                      TextButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const GirisEkrani())), child: Text("Giriş Yap", style: TextStyle(color: accentGreen, fontWeight: FontWeight.bold))),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernInput({required String hint, required IconData icon, bool obscure = false, Widget? suffix, TextInputType keyboardType = TextInputType.text, required Function(String) onChanged, required String? Function(String?) validator}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]),
      child: TextFormField(
        obscureText: obscure, keyboardType: keyboardType, onChanged: onChanged, validator: validator, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        decoration: InputDecoration(prefixIcon: Icon(icon, color: accentGreen, size: 22), suffixIcon: suffix, hintText: hint, hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15, fontWeight: FontWeight.w500), border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20)),
      ),
    );
  }

  void kayitEkle() async {
    try {
      // 1. Yeni UserModel Objemizi dolduruyoruz.
      UserModel yeniKullanici = UserModel(
        kullaniciAdi: kullaniciAdi,
        email: email,
        telefon: telefon,
      );

      // 2. Modeli ve şifreyi servise yolluyoruz.
      await _authService.kayitOl(yeniKullanici, sifre);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text("Hesabınız başarıyla oluşturuldu!"), backgroundColor: accentGreen, behavior: SnackBarBehavior.floating),
        );
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const GirisEkrani()));
      }
    } catch (e) {
      String hataMesaji = "Bir hata oluştu.";
      if (e is FirebaseAuthException) {
        hataMesaji = e.message ?? hataMesaji;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(hataMesaji), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating));
    }
  }
}