import 'package:flutter/material.dart';
import 'package:uts_3006/models/model_foods.dart';
import 'package:uts_3006/pages/page_detail_foods.dart';
import 'package:uts_3006/services/api_service.dart';

class PageFoodsJson extends StatefulWidget {
  const PageFoodsJson({super.key});

  @override
  State<PageFoodsJson> createState() => _PageFoodsJsonState();
}

class _PageFoodsJsonState extends State<PageFoodsJson> {
  late Future<ModelFoods> futureFoods;
  List<Meal> allFoods = [];
  List<Meal> filteredFoods = [];
  TextEditingController txtSearch = TextEditingController();
  bool isGrid = false;

  @override
  void initState() {
    super.initState();
    futureFoods = ApiService.fetchDataFoods();
  }

  void searchFoods(String keyword) {
    final results = allFoods.where((food) {
      final name = food.strMeal.toLowerCase();
      final input = keyword.toLowerCase();
      return name.contains(input);
    }).toList();

    setState(() {
      filteredFoods = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Menu Masakan"),
        backgroundColor: Colors.purpleAccent,
        actions: [
          IconButton(
            icon: Icon(isGrid ? Icons.list : Icons.grid_view),
            onPressed: () {
              setState(() {
                isGrid = !isGrid;
              });
            },
          ),
        ],
      ),
      body: FutureBuilder<ModelFoods>(
        future: futureFoods,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text("Terjadi Kesalahan Load Data"));
          }
          if (!snapshot.hasData || snapshot.data!.meals.isEmpty) {
            return const Center(child: Text("Data Kosong"));
          }

          if (allFoods.isEmpty) {
            allFoods = snapshot.data!.meals;
            filteredFoods = allFoods;
          }

          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: txtSearch,
                  decoration: InputDecoration(
                    hintText: "Cari makanan...",
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (value) => searchFoods(value),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: filteredFoods.isEmpty
                      ? const Center(child: Text("Maaf, masakan tidak ditemukan."))
                      : isGrid
                      ? buildGridView()
                      : buildListView(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildListView() {
    return ListView.builder(
      itemCount: filteredFoods.length,
      itemBuilder: (context, index) {
        final food = filteredFoods[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 4,
          child: ListTile(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PageDetailFoods(food: food),
              ),
            ),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                food.strMealThumb,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
              ),
            ),
            title: Text(
              food.strMeal,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            subtitle: Text(
              food.strArea,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        );
      },
    );
  }

  Widget buildGridView() {
    return GridView.builder(
      itemCount: filteredFoods.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3 / 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final food = filteredFoods[index];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PageDetailFoods(food: food),
            ),
          ),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 4,
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(10),
                    ),
                    child: Image.network(
                      food.strMealThumb,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      Text(
                        food.strMeal,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.purpleAccent,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        food.strArea,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
