class UserModel {
  final String? uid;
  final String kullaniciAdi;
  final String email;
  final String telefon;
  final String? sonGiris;

  UserModel({
    this.uid,
    required this.kullaniciAdi,
    required this.email,
    required this.telefon,
    this.sonGiris,
  });

  // Modeli Firebase'e yazdırabilmek için Map'e çeviren fonksiyon
  Map<String, dynamic> toMap() {
    return {
      'kullaniciAdi': kullaniciAdi,
      'email': email,
      'telefon': telefon,
      'sonGiris': sonGiris ?? DateTime.now().toIso8601String(),
    };
  }
}