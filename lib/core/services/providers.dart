import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'session_service.dart';
import 'device_id_source.dart';
import 'ai_service.dart';
import 'recipe_service.dart';
import 'community_service.dart';
import 'storage_service.dart';
import 'capture_service.dart';
import 'entitlement_service.dart';
import 'scan_quota_service.dart';
import 'ad_service.dart';
import '../telemetry/telemetry.dart';
import '../storage/hive_store.dart';
import '../storage/hive_keys.dart';

/// Persistence store. Overridden in `main` with the opened Hive boxes; the
/// in-memory default keeps unit tests and first-run failures working.
final hiveStoreProvider = Provider<HiveStore>((ref) => HiveStore.memory());

final deviceIdSourceProvider = Provider<DeviceIdSource>((ref) {
  return StoredDeviceIdSource(ref.watch(hiveStoreProvider));
});

final entitlementSourceProvider = Provider<EntitlementSource>((ref) {
  return StoredEntitlementSource(ref.watch(hiveStoreProvider));
});

final sessionServiceProvider = Provider<SessionService>((ref) {
  final service = SessionService(
    deviceIds: ref.watch(deviceIdSourceProvider),
    entitlement: ref.watch(entitlementSourceProvider),
  );
  ref.onDispose(() => service.dispose());
  return service;
});

/// Real RevenueCat + Play Billing replaces this mock in Phase 8 (ADR-016).
final entitlementServiceProvider = Provider<EntitlementService>((ref) {
  return MockEntitlementService(
    session: ref.watch(sessionServiceProvider),
    source: ref.watch(entitlementSourceProvider),
  );
});

final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider)?.isPremium ?? false;
});

final scanQuotaServiceProvider = Provider<ScanQuotaService>((ref) {
  return ScanQuotaService(ref.watch(hiveStoreProvider));
});

/// Firebase Analytics replaces the logging sink in Phase 8.
final telemetryProvider = Provider<Telemetry>(
  (ref) => const LoggingTelemetry(),
);

final adServiceProvider = Provider<AdService>((ref) => const TestAdService());

/// Reactive anonymous profile. Replaces the removed mock `AuthService` reads.
class SessionNotifier extends Notifier<UserProfile?> {
  @override
  UserProfile? build() {
    final service = ref.watch(sessionServiceProvider);
    final subscription = service.sessionChanges.listen((user) => state = user);
    ref.onDispose(subscription.cancel);
    unawaited(service.startAnonymousSession().then((user) => state = user));
    return service.currentUser;
  }
}

final currentUserProvider = NotifierProvider<SessionNotifier, UserProfile?>(
  SessionNotifier.new,
);

final aiServiceProvider = Provider<AiService>((ref) {
  return FakeAiService();
});

final captureServiceProvider = Provider<CaptureService>((ref) {
  return ImagePickerCaptureService();
});

final recipeServiceProvider = Provider<RecipeService>((ref) {
  final store = ref.watch(hiveStoreProvider);
  final customRecipes = store
      .getStringList(HiveKeys.customRecipes)
      .map(
        (raw) => Recipe.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
          isCustom: true,
        ),
      )
      .toList();
  return RecipeService(
    favoriteIds: store.getStringList(HiveKeys.favorites).toSet(),
    customRecipes: customRecipes,
    onFavoritesChanged: (ids) =>
        store.setStringList(HiveKeys.favorites, ids.toList()),
    onCustomRecipesChanged: (recipes) => store.setStringList(
      HiveKeys.customRecipes,
      recipes.map((recipe) => jsonEncode(recipe.toJson())).toList(),
    ),
  );
});

final communityServiceProvider = Provider<CommunityService>((ref) {
  return CommunityService();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// UI & Scanning State Providers using Notifier pattern for Riverpod 3.x
class DetectedIngredientsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => ['Roma Tomato', 'Fresh Basil', 'Garlic'];

  void addIngredient(String ingredient) {
    state = [...state, ingredient];
  }

  void clear() {
    state = [];
  }
}

final detectedIngredientsProvider =
    NotifierProvider<DetectedIngredientsNotifier, List<String>>(() {
      return DetectedIngredientsNotifier();
    });

/// The photo waiting for analysis. Scanner writes it; the result screen reads it
/// and passes the label to the AI service.
class CapturedScanNotifier extends Notifier<CapturedScan?> {
  @override
  CapturedScan? build() => null;

  void set(CapturedScan scan) {
    state = scan;
  }

  void clear() {
    state = null;
  }
}

final capturedScanProvider =
    NotifierProvider<CapturedScanNotifier, CapturedScan?>(
      CapturedScanNotifier.new,
    );

class CurrentTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int index) {
    state = index;
  }
}

final currentTabProvider = NotifierProvider<CurrentTabNotifier, int>(() {
  return CurrentTabNotifier();
});

/// App-wide theme selection, persisted across restarts.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final stored = ref.watch(hiveStoreProvider).getInt(HiveKeys.themeMode);
    if (stored != null && stored >= 0 && stored < ThemeMode.values.length) {
      return ThemeMode.values[stored];
    }
    return ThemeMode.system;
  }

  void setMode(ThemeMode mode) {
    ref.read(hiveStoreProvider).setInt(HiveKeys.themeMode, mode.index);
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(() {
  return ThemeModeNotifier();
});

/// First-run flag. Splash uses it to skip onboarding for returning users.
class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(hiveStoreProvider).getBool(HiveKeys.onboardingComplete);

  Future<void> complete() async {
    await ref
        .read(hiveStoreProvider)
        .setBool(HiveKeys.onboardingComplete, true);
    state = true;
  }
}

final onboardingCompleteProvider = NotifierProvider<OnboardingNotifier, bool>(
  () {
    return OnboardingNotifier();
  },
);

// Chat State Provider using AsyncNotifier
class ChatNotifier extends AsyncNotifier<List<ChatMessage>> {
  late final AiService _aiService;
  late final HiveStore _store;

  ChatMessage get _greeting => ChatMessage(
    text:
        "Hello Chef! I'm your AI Cooking Assistant. Scan ingredients or ask me any culinary questions, and I'll whip up an idea for you!",
    isUser: false,
    timestamp: DateTime.now(),
  );

  @override
  Future<List<ChatMessage>> build() async {
    _aiService = ref.watch(aiServiceProvider);
    _store = ref.watch(hiveStoreProvider);
    final saved = _loadSaved();
    return saved.isEmpty ? [_greeting] : saved;
  }

  List<ChatMessage> _loadSaved() {
    final raw = _store.getStringList(HiveKeys.chatHistory);
    final messages = <ChatMessage>[];
    for (final entry in raw) {
      try {
        messages.add(
          ChatMessage.fromJson(jsonDecode(entry) as Map<String, dynamic>),
        );
      } on FormatException {
        // Skip a corrupt entry rather than lose the whole history.
      }
    }
    return messages;
  }

  Future<void> _persist(List<ChatMessage> messages) {
    return _store.setStringList(
      HiveKeys.chatHistory,
      messages.map((message) => jsonEncode(message.toJson())).toList(),
    );
  }

  Future<void> sendMessage(String text) async {
    final userMsg = ChatMessage(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    final currentMessages = await future;
    final updatedMessages = [...currentMessages, userMsg];
    state = AsyncValue.data(updatedMessages);

    try {
      ref.read(telemetryProvider).track(TelemetryEvent.chatMessageSent);
      final ingredients = ref.read(detectedIngredientsProvider);
      final responseText = await _aiService.getChefResponse(
        text,
        ingredients: ingredients,
      );
      final aiMsg = ChatMessage(
        text: responseText.trim(),
        isUser: false,
        timestamp: DateTime.now(),
      );
      final next = [...updatedMessages, aiMsg];
      state = AsyncValue.data(next);
      await _persist(next);
    } catch (e) {
      final errorMsg = ChatMessage(
        text: 'Sorry, I could not answer that. Please try again.',
        isUser: false,
        timestamp: DateTime.now(),
      );
      final next = [...updatedMessages, errorMsg];
      state = AsyncValue.data(next);
      await _persist(next);
    }
  }

  Future<void> clearChat() async {
    final greeting = _greeting;
    state = AsyncValue.data([greeting]);
    await _persist([greeting]);
  }
}

final chatProvider = AsyncNotifierProvider<ChatNotifier, List<ChatMessage>>(() {
  return ChatNotifier();
});
