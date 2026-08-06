import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe.dart';

class LocalStorageService {
  static const String _favoritesKey = 'favorites';
  static const String _historyKey = 'history';
  static const String _lastOpenedKey = 'last_opened';
  static const String _customRecipesKey = 'custom_recipes';

  Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoritesKey) ?? [];
  }

  Future<void> setFavorites(List<String> recipeIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, recipeIds);
  }

  Future<bool> toggleFavorite(String recipeId) async {
    final favorites = await getFavorites();
    if (favorites.contains(recipeId)) {
      favorites.remove(recipeId);
    } else {
      favorites.add(recipeId);
    }
    await setFavorites(favorites);
    return !favorites.contains(recipeId);
  }

  Future<bool> isFavorite(String recipeId) async {
    final favorites = await getFavorites();
    return favorites.contains(recipeId);
  }

  Future<List<String>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? [];
  }

  Future<void> addToHistory(String recipeId) async {
    final history = await getHistory();
    history.remove(recipeId);
    history.insert(0, recipeId);
    if (history.length > 20) {
      history.removeLast();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_historyKey, history);
  }

  Future<List<String>> getLastOpened() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_lastOpenedKey) ?? [];
  }

  Future<void> addLastOpened(String recipeId) async {
    final lastOpened = await getLastOpened();
    lastOpened.remove(recipeId);
    lastOpened.insert(0, recipeId);
    if (lastOpened.length > 5) {
      lastOpened.removeLast();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_lastOpenedKey, lastOpened);
  }

  Future<List<Recipe>> getCustomRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_customRecipesKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    return jsonList.map((json) => Recipe.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> saveCustomRecipe(Recipe recipe) async {
    final customRecipes = await getCustomRecipes();
    customRecipes.add(recipe);
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(customRecipes.map((r) => r.toJson()).toList());
    await prefs.setString(_customRecipesKey, jsonString);
  }

  Future<void> deleteCustomRecipe(String recipeId) async {
    final customRecipes = await getCustomRecipes();
    customRecipes.removeWhere((r) => r.id == recipeId);
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(customRecipes.map((r) => r.toJson()).toList());
    await prefs.setString(_customRecipesKey, jsonString);
  }
}
