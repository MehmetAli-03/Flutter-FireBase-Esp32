import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:toprak_3/pages/analiz/sicaklik_analiz.dart';
import 'package:toprak_3/pages/analiz/nem_analiz.dart';
import 'package:toprak_3/pages/statik-ana-ekranlar/tanitim_sayfasi.dart';
import 'package:toprak_3/pages/home/genel_veri_analizi.dart';
import 'pages/home/ana_sayfa.dart';
import 'shared-utils/firebase_options.dart';
import 'pages/auth/giris_ekrani.dart';
import 'pages/home/oneri_page.dart';

void main() async {
      WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes: {
        '/home': (context) => HomePage(),
        '/oneri': (context) => OneriSayfasi(),
        '/analiz': (context) => AnalizSayfasi(),
        '/sıcaklık': (context) => AyrintiSayfasi(),
        '/nem': (context) => NemAyrintiSayfasi(),
      },
      debugShowCheckedModeBanner: false,
      home: TanitimEkrani(),
    );
  }
}