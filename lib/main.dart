import 'package:flutter/material.dart';
import 'services/asset_recipe_service.dart';
import 'services/local_storage_service.dart';
import 'repositories/recipe_repository.dart';
import 'app/recipe_provider.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final assetService = AssetRecipeService();
  final storageService = LocalStorageService();
  final repository = RecipeRepository(
    assetService: assetService,
    storageService: storageService,
  );

  runApp(FantasyKitchenApp(repository: repository));
}

class FantasyKitchenApp extends StatefulWidget {
  final RecipeRepository repository;

  const FantasyKitchenApp({super.key, required this.repository});

  @override
  State<FantasyKitchenApp> createState() => _FantasyKitchenAppState();
}

class _FantasyKitchenAppState extends State<FantasyKitchenApp> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => RecipeProvider(widget.repository),
        ),
      ],
      child: MaterialApp(
        title: 'Fantasy Kitchen',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: _showSplash
            ? SplashScreen(onComplete: _onSplashComplete)
            : const HomeScreen(),
      ),
    );
  }

  void _onSplashComplete() {
    setState(() => _showSplash = false);
  }
}
