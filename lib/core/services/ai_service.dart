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

  ScanResult({
    required this.ingredients,
    required this.suggestedDishes,
    required this.sauces,
    required this.cookingTime,
    required this.calories,
    required this.missingIngredients,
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
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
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

class AIService {
  // Simulate AI camera recognition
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
        'Tomato Basil Bruschetta',
        'Caprese Pasta Salad'
      ],
      sauces: ['Garlic Herb Butter', 'Creamy Marinara', 'Classic Pesto'],
      cookingTime: '30 min',
      calories: 450,
      missingIngredients: ['Chicken Breasts', 'Heavy Cream', 'Parmesan Cheese'],
    );
  }

  // Suggest quick starting questions for Chef AI
  List<String> getSuggestionChips() {
    return [
      'What can I cook with tomatoes and basil?',
      'Suggest a 15-minute healthy dinner.',
      'How do I make my marinara sauce thicker?',
      'Give me a low-calorie high-protein idea.'
    ];
  }

  // Chef chatbot response logic
  Future<String> getChefResponse(String userMessage) async {
    await Future.delayed(const Duration(seconds: 2)); // Mock thinking latency

    final msg = userMessage.toLowerCase();
    
    if (msg.contains('tomato') || msg.contains('basil')) {
      return "Ah, a classic combination! 🍅 With fresh tomatoes and basil, you are just steps away from a delicious Tuscan Creamy Chicken, a vibrant Caprese Salad, or a fresh Bruschetta. If you have chicken, I highly recommend my Tuscan Creamy Chicken recipe! Shall I walk you through the steps?";
    } else if (msg.contains('15-minute') || msg.contains('quick') || msg.contains('fast')) {
      return "For a lightning-fast gourmet dinner, try a Fresh Creamy Basil Pasta! Boil any pasta you have, toss it with a quick pan-sauce of olive oil, garlic, chopped tomatoes, and fold in fresh spinach & basil at the very end. Finish with grated Parmesan. Ready in just 12 minutes! 🍝";
    } else if (msg.contains('calorie') || msg.contains('healthy')) {
      return "Looking for healthy options? 🥗 An Avocado Power Bowl is your best bet! Combine ripe sliced avocado, baby spinach, quinoa, cherry tomatoes, and top it with a perfectly poached egg. It's packed with clean proteins, fiber, and healthy monounsaturated fats to keep you energized!";
    } else {
      final randomResponses = [
        "That sounds like an exciting culinary quest! 🍳 To give you the best recipe, could you tell me what main protein or vegetable you'd like to use?",
        "Cooking is all about expression! 🌟 I can help you turn that idea into a masterpiece. Do you have any dietary restrictions (like Gluten-Free or Vegan) that we should keep in mind?",
        "Excellent question! A great chef's trick is to always taste as you go. For that request, I suggest creating a simple pan sauce using garlic, butter, and whatever fresh herbs you have on hand. What ingredients do you currently have in your pantry?",
      ];
      return randomResponses[Random().nextInt(randomResponses.length)];
    }
  }
}
