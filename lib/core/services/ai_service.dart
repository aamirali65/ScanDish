import 'dart:async';
import 'dart:math';

class DetectedIngredient {
  final String name;
  final double confidence;

  DetectedIngredient({required this.name, required this.confidence});
}

class ScanResult {
  final List<DetectedIngredient> ingredients;
  final List<String> suggestedDishes;
  final List<String> sauces;
  final String cookingTime;
  final int calories;
  final List<String> missingIngredients;

  /// Dish name to catalogue recipe id. A dish with no mapping opens the
  /// fallback recipe.
  final Map<String, String> dishRecipeIds;

  ScanResult({
    required this.ingredients,
    required this.suggestedDishes,
    required this.sauces,
    required this.cookingTime,
    required this.calories,
    required this.missingIngredients,
    this.dishRecipeIds = const {},
  });
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      text: json['text'] as String? ?? '',
      isUser: json['isUser'] as bool? ?? false,
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// AI boundary. Phase 5 replaces [FakeAiService] with a Cloudflare Worker call;
/// the UI only depends on this interface (ADR-016).
abstract class AiService {
  Future<ScanResult> scanIngredients(String imageRef);

  List<String> getSuggestionChips();

  /// [ingredients] is the current scan context. The answer must mention them
  /// when they are present, so the chef reply fits the user's kitchen.
  Future<String> getChefResponse(
    String userMessage, {
    List<String> ingredients = const [],
  });
}

/// Deterministic local implementation, so the whole loop works without network.
class FakeAiService implements AiService {
  // Simulate AI camera recognition
  @override
  Future<ScanResult> scanIngredients(String imagePathOrUrl) async {
    await Future.delayed(const Duration(seconds: 3)); // Mock scanning latency

    // Returns rich ingredients list matching the mock screens
    return ScanResult(
      ingredients: [
        DetectedIngredient(name: 'Roma Tomato', confidence: 0.96),
        DetectedIngredient(name: 'Fresh Basil', confidence: 0.92),
        DetectedIngredient(name: 'Garlic', confidence: 0.88),
      ],
      suggestedDishes: [
        'Tuscan Creamy Chicken',
        'Roasted Tomato Basil Soup',
        'Creamy Basil Pasta',
      ],
      dishRecipeIds: const {
        'Tuscan Creamy Chicken': 'tuscan-creamy-chicken',
        'Roasted Tomato Basil Soup': 'tomato-basil-soup',
        'Creamy Basil Pasta': 'creamy-basil-pasta',
      },
      sauces: ['Garlic Herb Butter', 'Creamy Marinara', 'Classic Pesto'],
      cookingTime: '30 min',
      calories: 450,
      missingIngredients: ['Chicken Breasts', 'Heavy Cream', 'Parmesan Cheese'],
    );
  }

  // Suggest quick starting questions for Chef AI
  @override
  List<String> getSuggestionChips() {
    return [
      'What can I cook with tomatoes and basil?',
      'Suggest a 15-minute healthy dinner.',
      'How do I make my marinara sauce thicker?',
      'Give me a low-calorie high-protein idea.',
    ];
  }

  // Chef chatbot response logic
  @override
  Future<String> getChefResponse(
    String userMessage, {
    List<String> ingredients = const [],
  }) async {
    await Future.delayed(const Duration(seconds: 2)); // Mock thinking latency

    final msg = userMessage.toLowerCase();
    final context = _ingredientContext(ingredients);

    if (msg.contains('tomato') || msg.contains('basil')) {
      return "$context Tomato and basil is a classic pair. With them you can make Tuscan Creamy Chicken, a tomato basil soup, or a fresh bruschetta. If you have chicken, start with Tuscan Creamy Chicken. Shall I walk you through the steps?";
    } else if (msg.contains('15-minute') ||
        msg.contains('quick') ||
        msg.contains('fast')) {
      return "$context For a fast dinner, try Creamy Basil Pasta. Boil any pasta you have and toss it with olive oil, garlic and chopped tomato. Fold in spinach and basil at the end, then finish with parmesan. It is ready in about 12 minutes.";
    } else if (msg.contains('calorie') || msg.contains('healthy')) {
      return "$context An Avocado Power Bowl is a good choice. Add sliced avocado, baby spinach, quinoa and cherry tomatoes, then top it with a poached egg. It has protein and healthy fats. Nutrition values are estimates.";
    } else {
      final randomResponses = [
        "Tell me the main protein or vegetable you want to use, and I will suggest a recipe.",
        "Do you have any dietary restrictions, such as gluten-free or vegan? I will keep them in mind.",
        "A simple pan sauce with garlic, butter and fresh herbs will lift almost any dish. Taste as you cook and add salt at the end.",
      ];
      return '$context${randomResponses[Random().nextInt(randomResponses.length)]}';
    }
  }

  /// Reads back the scanned ingredients, so the answer clearly uses the
  /// user's own kitchen context. Returns an empty string when nothing was scanned.
  String _ingredientContext(List<String> ingredients) {
    final cleaned = ingredients
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
    if (cleaned.isEmpty) return '';
    final list = cleaned.length == 1
        ? cleaned.first
        : '${cleaned.sublist(0, cleaned.length - 1).join(', ')} and ${cleaned.last}';
    return 'I can see $list from your scan. ';
  }
}
