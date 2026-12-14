import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/services/ai_service.dart';
import 'package:scandish/core/services/recipe_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'fake scan returns ingredients, dishes and a nutrition estimate',
    () async {
      final service = FakeAiService();

      final result = await service.scanIngredients('fridge.jpg');

      expect(result.ingredients, isNotEmpty);
      expect(result.ingredients.first.confidence, inInclusiveRange(0, 1));
      expect(result.suggestedDishes, isNotEmpty);
      expect(result.sauces, isNotEmpty);
      expect(result.missingIngredients, isNotEmpty);
      expect(result.calories, greaterThan(0));
    },
  );

  test('every suggested dish resolves to a bundled recipe', () async {
    final result = await FakeAiService().scanIngredients('fridge.jpg');
    final recipes = await RecipeService().getAllRecipes();
    final ids = recipes.map((recipe) => recipe.id).toSet();

    for (final dish in result.suggestedDishes) {
      final recipeId = result.dishRecipeIds[dish];
      expect(recipeId, isNotNull, reason: '$dish has no recipe mapping');
      expect(ids, contains(recipeId));
    }
  });

  test('chef answers are deterministic and contain no emoji', () async {
    final service = FakeAiService();

    final first = await service.getChefResponse(
      'What can I cook with tomatoes?',
    );
    final second = await service.getChefResponse(
      'What can I cook with tomatoes?',
    );
    expect(first, second);

    final emoji = RegExp(
      r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]',
      unicode: true,
    );
    expect(emoji.hasMatch(first), isFalse);
    expect(service.getSuggestionChips(), isNotEmpty);
  });
}
