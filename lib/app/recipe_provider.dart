import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../repositories/recipe_repository.dart';

class RecipeProvider with ChangeNotifier {
  final RecipeRepository _repository;

  List<Recipe> _allRecipes = [];
  List<Recipe> _filteredRecipes = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _selectedCategory;
  RecipeDifficulty? _selectedDifficulty;
  int? _maxPrepTime;

  RecipeProvider(this._repository) {
    _loadRecipes();
  }

  List<Recipe> get allRecipes => _allRecipes;
  List<Recipe> get filteredRecipes => _filteredRecipes;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  RecipeDifficulty? get selectedDifficulty => _selectedDifficulty;
  int? get maxPrepTime => _maxPrepTime;

  Future<void> _loadRecipes() async {
    _isLoading = true;
    notifyListeners();

    _allRecipes = await _repository.getAllRecipes();
    _applyFilters();

    _isLoading = false;
    notifyListeners();
  }

  void _applyFilters() {
    _filteredRecipes = _allRecipes;

    if (_searchQuery.isNotEmpty) {
      _filteredRecipes = _filteredRecipes.where((r) {
        final query = _searchQuery.toLowerCase();
        return r.title.toLowerCase().contains(query) ||
            r.description.toLowerCase().contains(query) ||
            r.ingredients.any((i) => i.name.toLowerCase().contains(query));
      }).toList();
    }

    if (_selectedCategory != null) {
      _filteredRecipes = _filteredRecipes
          .where((r) => r.categoryId == _selectedCategory)
          .toList();
    }

    if (_selectedDifficulty != null) {
      _filteredRecipes = _filteredRecipes
          .where((r) => r.difficulty == _selectedDifficulty)
          .toList();
    }

    if (_maxPrepTime != null) {
      _filteredRecipes = _filteredRecipes
          .where((r) => r.prepTimeMinutes <= _maxPrepTime!)
          .toList();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setCategory(String? categoryId) {
    _selectedCategory = categoryId;
    _applyFilters();
    notifyListeners();
  }

  void setDifficulty(RecipeDifficulty? difficulty) {
    _selectedDifficulty = difficulty;
    _applyFilters();
    notifyListeners();
  }

  void setMaxPrepTime(int? minutes) {
    _maxPrepTime = minutes;
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedDifficulty = null;
    _maxPrepTime = null;
    _applyFilters();
    notifyListeners();
  }

  Future<bool> toggleFavorite(String recipeId) async {
    final result = await _repository.toggleFavorite(recipeId);
    notifyListeners();
    return result;
  }

  Future<bool> isFavorite(String recipeId) async {
    return await _repository.isFavorite(recipeId);
  }

  Future<void> recordView(String recipeId) async {
    await _repository.recordRecipeView(recipeId);
  }

  Future<List<Recipe>> getFavorites() async {
    return await _repository.getFavoriteRecipes();
  }

  Future<List<Recipe>> getLastOpened() async {
    return await _repository.getLastOpenedRecipes();
  }

  Future<List<Recipe>> getHistory() async {
    return await _repository.getHistoryRecipes();
  }

  Future<Recipe?> getRandomRecipe() async {
    return await _repository.getRandomRecipe();
  }

  Future<Recipe?> getRecipeById(String id) async {
    return await _repository.getRecipeById(id);
  }

  Future<void> saveCustomRecipe(Recipe recipe) async {
    await _repository.saveCustomRecipe(recipe);
    await _loadRecipes();
  }
}
