import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/config/app_theme.dart';
import 'package:scandish/core/services/ai_service.dart';
import 'package:scandish/core/services/capture_service.dart';
import 'package:scandish/core/services/providers.dart';
import 'package:scandish/features/scanner/scan_result_screen.dart';

/// 1×1 PNG so `Image.memory` can decode without assets.
final Uint8List _onePixelPng = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

class _StubAiService implements AiService {
  _StubAiService({this.result, this.failuresBeforeSuccess = 0});

  final ScanResult? result;
  int failuresBeforeSuccess;
  int scans = 0;

  @override
  Future<ScanResult> scanIngredients(String imageRef) async {
    scans += 1;
    if (scans <= failuresBeforeSuccess) {
      throw Exception('boom');
    }
    return result ??
        ScanResult(
          ingredients: [
            DetectedIngredient(name: 'Roma Tomato', confidence: 0.9),
          ],
          suggestedDishes: const ['Tuscan Creamy Chicken'],
          dishRecipeIds: const {
            'Tuscan Creamy Chicken': 'tuscan-creamy-chicken',
          },
          sauces: const ['Pesto'],
          cookingTime: '30 min',
          calories: 400,
          missingIngredients: const ['Chicken'],
        );
  }

  @override
  Future<String> getChefResponse(
    String userMessage, {
    List<String> ingredients = const [],
  }) async {
    return 'ok';
  }

  @override
  List<String> getSuggestionChips() => const ['What can I cook?'];
}

Future<ProviderContainer> _pumpScreen(
  WidgetTester tester,
  AiService aiService, {
  CapturedScan? capture,
}) async {
  final container = ProviderContainer(
    overrides: [aiServiceProvider.overrideWithValue(aiService)],
  );
  addTearDown(container.dispose);
  if (capture != null) {
    container.read(capturedScanProvider.notifier).set(capture);
  }

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ScanResultScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  return container;
}

void main() {
  testWidgets('an empty result shows a clear empty state', (tester) async {
    await _pumpScreen(
      tester,
      _StubAiService(
        result: ScanResult(
          ingredients: const [],
          suggestedDishes: const [],
          sauces: const [],
          cookingTime: '',
          calories: 0,
          missingIngredients: const [],
        ),
      ),
    );

    expect(find.text('No ingredients found'), findsOneWidget);
    expect(find.text('Take a new photo'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsNothing);
  });

  testWidgets('a failure offers a retry that recovers', (tester) async {
    final ai = _StubAiService(failuresBeforeSuccess: 1);
    await _pumpScreen(tester, ai);

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(ai.scans, 2);
    expect(find.text('Detected Ingredients'), findsOneWidget);
  });

  testWidgets('without a photo the result says it is a sample', (tester) async {
    await _pumpScreen(tester, _StubAiService());

    expect(
      find.text('Sample scan. Take a photo to analyse your own ingredients.'),
      findsOneWidget,
    );
  });

  testWidgets('with a photo the result shows it and hides the sample note', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      _StubAiService(),
      capture: CapturedScan(
        bytes: _onePixelPng,
        label: 'fridge.png',
        source: CaptureSource.camera,
      ),
    );

    expect(find.text('Your photo'), findsOneWidget);
    expect(find.textContaining('Sample scan'), findsNothing);
  });
}
