class FoodAnalysisResult {
  final String foodName;
  final int totalCalories;
  final List<FoodItemDetail> items;
  final MacroNutrients macros;

  FoodAnalysisResult({
    required this.foodName,
    required this.totalCalories,
    required this.items,
    required this.macros,
  });

  factory FoodAnalysisResult.fromJson(Map<String, dynamic> json) {
    return FoodAnalysisResult(
      foodName: json['food_name'] ?? 'Bilinmeyen Yemek',
      totalCalories: json['total_calories'] is int 
          ? json['total_calories'] 
          : int.tryParse(json['total_calories'].toString()) ?? 0,
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => FoodItemDetail.fromJson(item))
              .toList() ?? [],
      macros: MacroNutrients.fromJson(json['macros'] ?? {}),
    );
  }
}

class FoodItemDetail {
  final String name;
  final String portion;
  final String calories;

  FoodItemDetail({
    required this.name,
    required this.portion,
    required this.calories,
  });

  factory FoodItemDetail.fromJson(Map<String, dynamic> json) {
    return FoodItemDetail(
      name: json['name'] ?? '',
      portion: json['portion'] ?? '',
      calories: json['calories'].toString(),
    );
  }
}

class MacroNutrients {
  final int protein;
  final int carbs;
  final int fat;

  MacroNutrients({
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  factory MacroNutrients.fromJson(Map<String, dynamic> json) {
    return MacroNutrients(
      protein: json['protein'] is int 
          ? json['protein'] 
          : int.tryParse(json['protein'].toString()) ?? 0,
      carbs: json['carbs'] is int 
          ? json['carbs'] 
          : int.tryParse(json['carbs'].toString()) ?? 0,
      fat: json['fat'] is int 
          ? json['fat'] 
          : int.tryParse(json['fat'].toString()) ?? 0,
    );
  }
}
