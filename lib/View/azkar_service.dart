// azkar_service.dart
import 'dart:convert';
import 'package:azkar/model/models.dart';
import 'package:flutter/services.dart' show rootBundle;

class AzkarService {
  static const String _dataPath = 'assets/azkar_data.json';

  Future<List<AzkarCategory>> loadAzkarData() async {
    try {
      final String response = await rootBundle.loadString(_dataPath);
      final List<dynamic> jsonList = json.decode(response);
      
      return jsonList.map((json) => AzkarCategory.fromJson(json)).toList();

    } catch (e) {
      print('Error loading Azkar data: $e');
      return []; 
    }
  }
}