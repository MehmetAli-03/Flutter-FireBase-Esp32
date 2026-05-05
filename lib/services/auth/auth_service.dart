import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../model/auth/auth_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // Kullanıcının anlık oturum durumunu dinlemek için
  Stream<User?> get authDurumu => _auth.authStateChanges();

  // Giriş Yapma İşlemi
  Future<UserCredential> girisYap(String email, String sifre) async {
    UserCredential userCredential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: sifre,
    );

    // Son giriş tarihini veritabanında güncelle
    if (userCredential.user != null) {
      await _db.ref().child("kullanicilar").child(userCredential.user!.uid).update({
        "sonGiris": DateTime.now().toIso8601String(),
      });
    }

    return userCredential;
  }

  // Kayıt Olma İşlemi (Artık UserModel alıyor)
  Future<UserCredential> kayitOl(UserModel userModel, String sifre) async {
    UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
      email: userModel.email,
      password: sifre,
    );

    User? user = userCredential.user;

    if (user != null) {
      // 1. Firebase Auth üzerinde kullanıcı adını güncelle
      await user.updateDisplayName(userModel.kullaniciAdi);

      // 2. Kullanıcının diğer tüm bilgilerini (Telefon vs.) veritabanına Model olarak kaydet
      await _db.ref().child("kullanicilar").child(user.uid).set(userModel.toMap());
    }

    return userCredential;
  }
}