import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/services/recipe_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled catalogue loads every recipe with complete data', () async {
    final recipes = await RecipeRepository().loadCatalogue();

    expect(recipes.length, greaterThanOrEqualTo(6));
    for (final recipe in recipes) {
      expect(recipe.id, isNotEmpty);
      expect(recipe.title, isNotEmpty);
      expect(recipe.description, isNotEmpty);
      expect(
        recipe.ingredients,
        isNotEmpty,
        reason: '${recipe.id} has no ingredients',
      );
      expect(recipe.steps, isNotEmpty, reason: '${recipe.id} has no steps');
      expect(recipe.chefInsight, isNotEmpty);
      expect(recipe.imageUrl.startsWith('assets/'), isTrue);
    }
  });

  test('every recipe image is bundled', () async {
    final recipes = await RecipeRepository().loadCatalogue();
    for (final recipe in recipes) {
      final data = await rootBundle.load(recipe.imageUrl);
      expect(
        data.lengthInBytes,
        greaterThan(1000),
        reason: '${recipe.imageUrl} is empty',
      );
    }
  });

  test('trending, recommended and search use the catalogue flags', () async {
    final service = RecipeService();

    final trending = await service.getTrendingRecipes();
    final recommended = await service.getRecommendedRecipes();
    expect(trending, isNotEmpty);
    expect(recommended, isNotEmpty);
    expect(trending.every((r) => r.isTrending), isTrue);

    final pasta = await service.searchRecipes('basil');
    expect(pasta.map((r) => r.id), contains('creamy-basil-pasta'));

    final byIngredient = await service.searchRecipes('sun-dried');
    expect(byIngredient.map((r) => r.id), contains('tuscan-creamy-chicken'));

    expect(await service.getRecipeById('not-a-recipe'), isNull);
    expect(
      (await service.getRecipeById('shoyu-ramen'))?.title,
      'Classic Shoyu Ramen',
    );
  });

  test('favourites start from stored ids and toggle', () async {
    Set<String> persisted = {};
    final service = RecipeService(
      favoriteIds: {'shoyu-ramen'},
      onFavoritesChanged: (ids) async => persisted = ids,
    );

    final ramen = await service.getRecipeById('shoyu-ramen');
    expect(ramen?.isFavorited, isTrue);

    await service.toggleFavorite('shoyu-ramen');
    expect((await service.getRecipeById('shoyu-ramen'))?.isFavorited, isFalse);
    expect(persisted, isEmpty);

    await service.toggleFavorite('avocado-power-bowl');
    expect(persisted, {'avocado-power-bowl'});
    expect((await service.getFavorites()).map((r) => r.id), [
      'avocado-power-bowl',
    ]);
  });

  test('custom recipes are added once and serialise back to JSON', () async {
    final service = RecipeService();
    final custom = Recipe(
      id: 'my-soup',
      title: 'My Soup',
      description: 'Quick soup',
      imageUrl: 'assets/images/recipes/tomato-basil-soup.jpg',
      tags: const ['Vegetarian'],
      time: '10 min',
      difficulty: 'Easy',
      calories: 120,
      chefInsight: 'Add salt at the end.',
      ingredients: const ['Tomato'],
      steps: [
        InstructionStep(number: 1, title: 'Cook', description: 'Simmer.'),
      ],
      isCustom: true,
    );

    expect(await service.createRecipe(custom), isTrue);
    expect(await service.createRecipe(custom), isFalse);
    expect((await service.getAllRecipes()).first.id, 'my-soup');
    expect(Recipe.fromJson(custom.toJson(), isCustom: true).title, 'My Soup');
  });
}
