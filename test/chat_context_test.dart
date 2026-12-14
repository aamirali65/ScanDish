import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/services/ai_service.dart';
import 'package:scandish/core/services/providers.dart';

/// Answers at once and echoes the ingredients it was given, so the chat wiring
/// can be tested without the fake model's delay.
class _InstantAiService implements AiService {
  final List<List<String>> ingredientCalls = [];
  final List<String> questions = [];

  @override
  Future<String> getChefResponse(
    String userMessage, {
    List<String> ingredients = const [],
  }) async {
    questions.add(userMessage);
    ingredientCalls.add(ingredients);
    return 'Answer uses: ${ingredients.join(', ')}';
  }

  @override
  Future<ScanResult> scanIngredients(String imageRef) async => ScanResult(
    ingredients: [DetectedIngredient(name: 'Tomato', confidence: 0.9)],
    suggestedDishes: const ['Tuscan Creamy Chicken'],
    sauces: const ['Pesto'],
    cookingTime: '30 min',
    calories: 400,
    missingIngredients: const ['Chicken'],
  );

  @override
  List<String> getSuggestionChips() => const ['What can I cook?'];
}

void main() {
  group('fake chef answer uses the scan', () {
    test('mentions every scanned ingredient', () async {
      final answer = await FakeAiService().getChefResponse(
        'What can I cook with tomatoes?',
        ingredients: ['Roma Tomato', 'Fresh Basil', 'Garlic'],
      );

      expect(answer, contains('Roma Tomato'));
      expect(answer, contains('Fresh Basil'));
      expect(answer, contains('Garlic'));
      expect(answer, contains('from your scan'));
    });

    test('reads naturally for one or two ingredients', () async {
      final service = FakeAiService();

      expect(
        await service.getChefResponse('Quick dinner?', ingredients: ['Onion']),
        contains('I can see Onion from your scan.'),
      );
      expect(
        await service.getChefResponse(
          'Quick dinner?',
          ingredients: ['Onion', 'Rice'],
        ),
        contains('I can see Onion and Rice from your scan.'),
      );
    });

    test('ignores blank names and adds no prefix without a scan', () async {
      final service = FakeAiService();

      final noContext = await service.getChefResponse('What can I cook?');
      expect(noContext, isNot(contains('from your scan')));
      expect(noContext.trimLeft(), noContext.trimLeft().trim());

      final blanks = await service.getChefResponse(
        'What can I cook?',
        ingredients: ['', '  '],
      );
      expect(blanks, isNot(contains('from your scan')));
    });
  });

  group('chat notifier wiring', () {
    test('sends the detected ingredients with the question', () async {
      final ai = _InstantAiService();
      final container = ProviderContainer(
        overrides: [aiServiceProvider.overrideWithValue(ai)],
      );
      addTearDown(container.dispose);

      await container.read(chatProvider.future);
      container
          .read(detectedIngredientsProvider.notifier)
          .addIngredient('Onion');

      await container
          .read(chatProvider.notifier)
          .sendMessage('What can I cook?');

      expect(ai.questions, ['What can I cook?']);
      expect(ai.ingredientCalls.single, contains('Onion'));
      final messages = container.read(chatProvider).value!;
      expect(messages.last.text, contains('Onion'));
      expect(messages.last.isUser, isFalse);
    });

    test('clear chat keeps the greeting and drops the history', () async {
      final container = ProviderContainer(
        overrides: [aiServiceProvider.overrideWithValue(_InstantAiService())],
      );
      addTearDown(container.dispose);

      await container.read(chatProvider.notifier).clearChat();
      final messages = container.read(chatProvider).value!;

      expect(messages, hasLength(1));
      expect(messages.single.isUser, isFalse);
    });
  });
}
