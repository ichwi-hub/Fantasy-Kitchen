import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../models/recipe.dart';
import '../app/recipe_provider.dart';
import 'cooking_mode_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final String recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    final provider = context.read<RecipeProvider>();
    final isFav = await provider.isFavorite(widget.recipeId);
    if (mounted) {
      setState(() => _isFavorite = isFav);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Recipe?>(
        future: context.read<RecipeProvider>().getRecipeById(widget.recipeId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final recipe = snapshot.data;
          if (recipe == null) {
            return const Center(child: Text('Рецепт не найден'));
          }

          // Record view when recipe is loaded
          context.read<RecipeProvider>().recordView(recipe.id);

          return CustomScrollView(
            slivers: [
              // Hero image with gradient
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: AppColors.background,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          _hexToColor(recipe.gradientStart),
                          _hexToColor(recipe.gradientEnd),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        recipe.emoji,
                        style: const TextStyle(fontSize: 100),
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite ? Colors.red : AppColors.accent,
                    ),
                    onPressed: _toggleFavorite,
                  ),
                ],
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        recipe.title,
                        style: const TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.parchment,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Description
                      Text(
                        recipe.description,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 16,
                          color: AppColors.parchment.withOpacity(0.8),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Meta info
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _MetaInfo(
                            icon: Icons.access_time,
                            label: '${recipe.prepTimeMinutes} мин',
                          ),
                          _MetaInfo(
                            icon: Icons.people,
                            label: '${recipe.servings} порц.',
                          ),
                          _MetaInfo(
                            icon: Icons.difficulty,
                            label: recipe.difficulty.label,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // Ingredients
                      const Text(
                        'Компоненты',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.parchment,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...recipe.ingredients.map((ingredient) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${ingredient.amount} ${ingredient.unit} ${ingredient.name}',
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 16,
                                  color: AppColors.parchment,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                      const SizedBox(height: 32),

                      // Steps
                      const Text(
                        'Приготовление',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.parchment,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...recipe.steps.map((step) => Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.accent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.accent),
                              ),
                              child: Center(
                                child: Text(
                                  '${step.order}',
                                  style: const TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                step.instruction,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 16,
                                  color: AppColors.parchment,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                      const SizedBox(height: 40),

                      // Start cooking button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _startCookingMode(recipe),
                          icon: const Icon(Icons.chef_hat, size: 28),
                          label: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'Начать ритуал приготовления',
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _toggleFavorite() async {
    final provider = context.read<RecipeProvider>();
    final result = await provider.toggleFavorite(widget.recipeId);
    if (mounted) {
      setState(() => _isFavorite = !result);
    }
  }

  void _startCookingMode(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CookingModeScreen(recipe: recipe),
      ),
    );
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    return Color(int.parse(hex, radix: 16));
  }
}

class _MetaInfo extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaInfo({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.accent, size: 28),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 14,
            color: AppColors.parchment,
          ),
        ),
      ],
    );
  }
}
