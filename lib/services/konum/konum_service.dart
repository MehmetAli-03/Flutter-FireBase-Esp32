import 'package:dio/dio.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../model/veri/HavaDurum_model.dart';
class Location{
  Future<String> getLocation()async {
    //Kullanıcının konumu açıkmı kontrol ettik
    final bool serviceEnabled=await Geolocator.isLocationServiceEnabled();
    if(!serviceEnabled)
    {
      Future.error("Konum Servisiniz Kapalı");
    }
    //Kullanıcj konuk izni vermiş mi kontrol ettik
    LocationPermission  permission=await Geolocator.checkPermission();
    if(permission==LocationPermission.denied)
    {
      permission=await Geolocator.requestPermission();
      if(permission==LocationPermission.denied)
      {
        // yine vermemeişse hata döndürdük
        Future.error("Konum İzini Vermelisiniz");
      }
    }
    // Kullanıcının Poziyonu aldık
    final Position position =await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
    );
    // kullanıcının poziyon yerleşmimi bulduk
    final List<Placemark> placemark =await placemarkFromCoordinates(position.latitude, position.longitude);
    // Şehrimizi Kaydettik
    return placemark[0].administrativeArea ?? "";
  }

}
