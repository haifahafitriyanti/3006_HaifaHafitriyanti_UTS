import 'package:flutter/material.dart';
import 'package:uts_3006/models/model_foods.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PageDetailFoods extends StatefulWidget {
  final Meal food;

  const PageDetailFoods({super.key, required this.food});

  @override
  State<PageDetailFoods> createState() => _PageDetailFoodsState();
}

class _PageDetailFoodsState extends State<PageDetailFoods> {
  Map<String, dynamic>? detailMeal;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://www.themealdb.com/api/json/v1/1/lookup.php?i=${widget.food.idMeal}',
        ),
      );

      final data = json.decode(response.body);

      setState(() {
        detailMeal = data['meals'][0];
        isLoading = false;
      });
    } catch (e) {
      isLoading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.food.strMeal),
        backgroundColor: Colors.purpleAccent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                  child: Image.network(
                    widget.food.strMealThumb,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.food.strMeal,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 18,
                            color: Colors.red,
                          ),
                          const SizedBox(width: 5),
                          Text(widget.food.strArea),
                        ],
                      ),

                      const SizedBox(height: 10),
                      Text("Kategori: ${detailMeal?['strCategory'] ?? '-'}"),
                      const SizedBox(height: 10),
                      Text("ID Meal: ${widget.food.idMeal}"),
                      const SizedBox(height: 20),

                      const Text(
                        "Daftar bahan-bahan",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ..._buildIngredients(),
                      const SizedBox(height: 20),

                      const Text(
                        "Instruksi Memasak",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        detailMeal?['strInstructions'] ?? "Tidak ada instruksi",
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  List<Widget> _buildIngredients() {
    List<Widget> list = [];

    for (int i = 1; i <= 20; i++) {
      final ingredient = detailMeal?['strIngredient$i'];
      final measure = detailMeal?['strMeasure$i'];

      if (ingredient != null && ingredient.toString().isNotEmpty) {
        list.add(Text("- $ingredient (${measure ?? ""})"));
      }
    }

    return list;
  }
}
