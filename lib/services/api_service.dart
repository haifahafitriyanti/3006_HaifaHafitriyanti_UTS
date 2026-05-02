import 'dart:convert';

import 'package:uts_3006/models/model_foods.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String urlFoods =
      "https://www.themealdb.com/api/json/v1/1/filter.php?c=Seafood";

  static Future<ModelFoods> fetchDataFoods() async {
    final response = await http.get(Uri.parse(urlFoods));

    if (response.statusCode == 200) {
      return modelFoodsFromJson(response.body);
    } else {
      throw Exception("Gagal mengambil data");
    }
  }
}
