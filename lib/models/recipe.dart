enum RecipeDifficulty {
  easy('Лёгко'),
  medium('Средне'),
  hard('Сложно');

  final String label;
  const RecipeDifficulty(this.label);
}

class RecipeCategory {
  final String id;
  final String name;
  final String emoji;

  const RecipeCategory({
    required this.id,
    required this.name,
    required this.emoji,
  });

  static const List<RecipeCategory> defaults = [
    RecipeCategory(id: 'feasts', name: 'Пиршества', emoji: '🍲'),
    RecipeCategory(id: 'baking', name: 'Чародейская выпечка', emoji: '🥖'),
    RecipeCategory(id: 'potions', name: 'Зелья', emoji: '🧪'),
    RecipeCategory(id: 'elixirs', name: 'Эликсиры', emoji: '🍷'),
    RecipeCategory(id: 'salads', name: 'Салаты', emoji: '🥗'),
    RecipeCategory(id: 'desserts', name: 'Десерты', emoji: '🍰'),
    RecipeCategory(id: 'hot', name: 'Горячие блюда', emoji: '🥩'),
    RecipeCategory(id: 'drinks', name: 'Напитки', emoji: '🍵'),
  ];
}

class Ingredient {
  final String name;
  final String amount;
  final String unit;

  const Ingredient({
    required this.name,
    required this.amount,
    required this.unit,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: json['name'] as String,
      amount: json['amount'] as String,
      unit: json['unit'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'amount': amount,
      'unit': unit,
    };
  }
}

class RecipeStep {
  final int order;
  final String instruction;
  final Duration? timer;

  const RecipeStep({
    required this.order,
    required this.instruction,
    this.timer,
  });

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    return RecipeStep(
      order: json['order'] as int,
      instruction: json['instruction'] as String,
      timer: json['timer'] != null
          ? Duration(seconds: json['timer'] as int)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order': order,
      'instruction': instruction,
      'timer': timer?.inSeconds,
    };
  }
}

class Recipe {
  final String id;
  final String title;
  final String description;
  final String categoryId;
  final String gradientStart;
  final String gradientEnd;
  final String emoji;
  final int prepTimeMinutes;
  final int servings;
  final RecipeDifficulty difficulty;
  final List<Ingredient> ingredients;
  final List<RecipeStep> steps;
  final DateTime createdAt;
  final bool isCustom;

  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.gradientStart,
    required this.gradientEnd,
    required this.emoji,
    required this.prepTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
    required this.createdAt,
    this.isCustom = false,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      categoryId: json['category_id'] as String,
      gradientStart: json['gradient_start'] as String? ?? '#6D4C32',
      gradientEnd: json['gradient_end'] as String? ?? '#3D2817',
      emoji: json['emoji'] as String? ?? '📜',
      prepTimeMinutes: json['prep_time_minutes'] as int,
      servings: json['servings'] as int,
      difficulty: RecipeDifficulty.values.firstWhere(
        (d) => d.name == json['difficulty'],
        orElse: () => RecipeDifficulty.medium,
      ),
      ingredients: (json['ingredients'] as List<dynamic>)
          .map((i) => Ingredient.fromJson(i as Map<String, dynamic>))
          .toList(),
      steps: (json['steps'] as List<dynamic>)
          .map((s) => RecipeStep.fromJson(s as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      isCustom: json['is_custom'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category_id': categoryId,
      'gradient_start': gradientStart,
      'gradient_end': gradientEnd,
      'emoji': emoji,
      'prep_time_minutes': prepTimeMinutes,
      'servings': servings,
      'difficulty': difficulty.name,
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
      'steps': steps.map((s) => s.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'is_custom': isCustom,
    };
  }

  String get gradientColors => '$gradientStart,$gradientEnd';
}
