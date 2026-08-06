import '../models/recipe.dart';
import 'asset_recipe_service.dart';
import 'local_storage_service.dart';

class RecipeRepository {
  final AssetRecipeService _assetService;
  final LocalStorageService _storageService;

  RecipeRepository({
    required AssetRecipeService assetService,
    required LocalStorageService storageService,
  })  : _assetService = assetService,
        _storageService = storageService;

  Future<List<Recipe>> getAllRecipes() async {
    final builtIn = await _assetService.loadBuiltInRecipes();
    final custom = await _storageService.getCustomRecipes();
    return [...builtIn, ...custom];
  }

  Future<Recipe?> getRecipeById(String id) async {
    final recipes = await getAllRecipes();
    try {
      return recipes.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<List<Recipe>> getRecipesByCategory(String categoryId) async {
    final recipes = await getAllRecipes();
    return recipes.where((r) => r.categoryId == categoryId).toList();
  }

  Future<List<Recipe>> searchRecipes(String query) async {
    final recipes = await getAllRecipes();
    final lowerQuery = query.toLowerCase();
    return recipes.where((r) {
      return r.title.toLowerCase().contains(lowerQuery) ||
          r.description.toLowerCase().contains(lowerQuery) ||
          r.ingredients.any((i) => i.name.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  Future<List<Recipe>> getFavoriteRecipes() async {
    final favoriteIds = await _storageService.getFavorites();
    final recipes = await getAllRecipes();
    return recipes.where((r) => favoriteIds.contains(r.id)).toList();
  }

  Future<bool> toggleFavorite(String recipeId) async {
    return await _storageService.toggleFavorite(recipeId);
  }

  Future<bool> isFavorite(String recipeId) async {
    return await _storageService.isFavorite(recipeId);
  }

  Future<void> recordRecipeView(String recipeId) async {
    await _storageService.addLastOpened(recipeId);
    await _storageService.addToHistory(recipeId);
  }

  Future<List<Recipe>> getLastOpenedRecipes() async {
    final lastOpenedIds = await _storageService.getLastOpened();
    final recipes = await getAllRecipes();
    final recipeMap = {for (var r in recipes) r.id: r};
    return lastOpenedIds
        .map((id) => recipeMap[id])
        .where((r) => r != null)
        .cast<Recipe>()
        .toList();
  }

  Future<List<Recipe>> getHistoryRecipes() async {
    final historyIds = await _storageService.getHistory();
    final recipes = await getAllRecipes();
    final recipeMap = {for (var r in recipes) r.id: r};
    return historyIds
        .map((id) => recipeMap[id])
        .where((r) => r != null)
        .cast<Recipe>()
        .toList();
  }

  Future<Recipe?> getRandomRecipe() async {
    final recipes = await getAllRecipes();
    if (recipes.isEmpty) return null;
    final random = DateTime.now().millisecondsSinceEpoch % recipes.length;
    return recipes[random];
  }

  Future<void> saveCustomRecipe(Recipe recipe) async {
    await _storageService.saveCustomRecipe(recipe);
  }

  Future<void> deleteCustomRecipe(String recipeId) async {
    await _storageService.deleteCustomRecipe(recipeId);
  }
}
