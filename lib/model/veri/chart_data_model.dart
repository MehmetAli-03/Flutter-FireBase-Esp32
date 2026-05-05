import 'package:fl_chart/fl_chart.dart';

class ChartDataModel {
  final List<Map<String, String>> gecmisVeriler;
  final List<FlSpot> spotVerileri;
  final double ortalama;

  ChartDataModel({
    required this.gecmisVeriler,
    required this.spotVerileri,
    required this.ortalama,
  });
}