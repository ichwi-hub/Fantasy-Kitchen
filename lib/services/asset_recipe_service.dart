import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/recipe.dart';

class AssetRecipeService {
  static const String _recipesFile = 'assets/recipes.json';

  Future<List<Recipe>> loadBuiltInRecipes() async {
    try {
      final String jsonString = await rootBundle.loadString(_recipesFile);
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList.map((json) => Recipe.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error loading built-in recipes: $e');
      return [];
    }
  }
}
