import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'session_service.dart';
import 'device_id_source.dart';
import 'ai_service.dart';
import 'recipe_service.dart';
import 'community_service.dart';
import 'storage_service.dart';

// Service Providers
final deviceIdSourceProvider = Provider<DeviceIdSource>((ref) {
  return MemoryDeviceIdSource();
});

final sessionServiceProvider = Provider<SessionService>((ref) {
  final service = SessionService(deviceIds: ref.watch(deviceIdSourceProvider));
  ref.onDispose(() => service.dispose());
  return service;
});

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

final aiServiceProvider = Provider<AIService>((ref) {
  return AIService();
});

final recipeServiceProvider = Provider<RecipeService>((ref) {
  return RecipeService();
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

final detectedIngredientsProvider = NotifierProvider<DetectedIngredientsNotifier, List<String>>(() {
  return DetectedIngredientsNotifier();
});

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

/// App-wide theme selection. Persistence lands with the Hive layer (Phase 3);
/// until then the choice lasts for the session and defaults to the system mode.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void setMode(ThemeMode mode) {
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(() {
  return ThemeModeNotifier();
});

// Chat State Provider using AsyncNotifier
class ChatNotifier extends AsyncNotifier<List<ChatMessage>> {
  late final AIService _aiService;

  @override
  Future<List<ChatMessage>> build() async {
    _aiService = ref.watch(aiServiceProvider);
    return [
      ChatMessage(
        text: "Hello Chef! I'm your AI Cooking Assistant. Scan ingredients or ask me any culinary questions, and I'll whip up an idea for you!",
        isUser: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
      )
    ];
  }

  Future<void> sendMessage(String text) async {
    final userMsg = ChatMessage(text: text, isUser: true, timestamp: DateTime.now());
    final currentMessages = await future;
    final updatedMessages = [...currentMessages, userMsg];
    state = AsyncValue.data(updatedMessages);

    try {
      final responseText = await _aiService.getChefResponse(text);
      final aiMsg = ChatMessage(text: responseText, isUser: false, timestamp: DateTime.now());
      state = AsyncValue.data([...updatedMessages, aiMsg]);
    } catch (e) {
      final errorMsg = ChatMessage(text: "Sorry, I ran into a kitchen fire while answering that. Please try again!", isUser: false, timestamp: DateTime.now());
      state = AsyncValue.data([...updatedMessages, errorMsg]);
    }
  }
  
  void clearChat() {
    state = AsyncValue.data([
      ChatMessage(
        text: "Hello Chef! I'm your AI Cooking Assistant. Scan ingredients or ask me any culinary questions, and I'll whip up an idea for you!",
        isUser: false,
        timestamp: DateTime.now(),
      )
    ]);
  }
}

final chatProvider = AsyncNotifierProvider<ChatNotifier, List<ChatMessage>>(() {
  return ChatNotifier();
});
