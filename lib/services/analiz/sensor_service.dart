import 'package:firebase_database/firebase_database.dart';

import '../../model/veri/sensor_model.dart';


class SensorService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // 1. Öneri Sayfası İçin: "ortalamalar" düğümünü dinler
  Stream<SensorModel> get ortalamalarStream {
    return _db.ref('ortalamalar').onValue.map((event) {
      if (event.snapshot.value != null) {
        final map = event.snapshot.value as Map<dynamic, dynamic>;
        return SensorModel.fromMap(map);
      }
      // Veri yoksa varsayılan değer döner
      return SensorModel(temperature: 0, humidity: 0, pH: 0, npk: 0, agirmetal: 0);
    });
  }

  // 2. Analiz Sayfası İçin: "veri" düğümündeki EN SON veriyi dinler
  Stream<SensorModel?> get sonVeriStream {
    return _db.ref('veri').onValue.map((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        // Anahtarları (tarihleri) sıralayıp en sonuncuyu alıyoruz
        final sortedKeys = data.keys.toList()..sort();
        final lastKey = sortedKeys.last;
        final lastData = Map<String, dynamic>.from(data[lastKey]);

        return SensorModel.fromMap(lastData, lastKey);
      }
      return null;
    });
  }
}