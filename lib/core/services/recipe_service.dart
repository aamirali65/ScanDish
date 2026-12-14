import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// A recipe from the bundled catalogue (or one the user created).
///
/// Models are immutable except [isFavorited], which mirrors the persisted
/// favourite set held by [RecipeService].
class Recipe {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final List<String> tags;
  final String time;
  final String difficulty;
  final int calories;
  final String chefInsight;
  final List<String> ingredients;
  final List<InstructionStep> steps;
  final double rating;
  final List<String> tools;
  final bool isTrending;
  final bool isRecommended;
  final bool isCustom;
  bool isFavorited;

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.tags,
    required this.time,
    required this.difficulty,
    required this.calories,
    required this.chefInsight,
    required this.ingredients,
    required this.steps,
    this.rating = 4.8,
    this.tools = const [],
    this.isTrending = false,
    this.isRecommended = false,
    this.isCustom = false,
    this.isFavorited = false,
  });

  factory Recipe.fromJson(Map<String, dynamic> json, {bool isCustom = false}) {
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      imageUrl: json['image'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>? ?? const []).cast<String>(),
      time: json['time'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? 'Easy',
      calories: (json['calories'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      chefInsight: json['chefInsight'] as String? ?? '',
      tools: (json['tools'] as List<dynamic>? ?? const []).cast<String>(),
      ingredients: (json['ingredients'] as List<dynamic>? ?? const [])
          .cast<String>(),
      steps: (json['steps'] as List<dynamic>? ?? const [])
          .map((step) => InstructionStep.fromJson(step as Map<String, dynamic>))
          .toList(),
      isTrending: json['trending'] as bool? ?? false,
      isRecommended: json['recommended'] as bool? ?? false,
      isCustom: isCustom,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': imageUrl,
      'tags': tags,
      'time': time,
      'difficulty': difficulty,
      'calories': calories,
      'rating': rating,
      'chefInsight': chefInsight,
      'tools': tools,
      'ingredients': ingredients,
      'steps': steps.map((step) => step.toJson()).toList(),
      'trending': isTrending,
      'recommended': isRecommended,
    };
  }

  Recipe copyWith({bool? isFavorited}) {
    return Recipe(
      id: id,
      title: title,
      description: description,
      imageUrl: imageUrl,
      tags: tags,
      time: time,
      difficulty: difficulty,
      calories: calories,
      rating: rating,
      chefInsight: chefInsight,
      tools: tools,
      ingredients: ingredients,
      steps: steps,
      isTrending: isTrending,
      isRecommended: isRecommended,
      isCustom: isCustom,
      isFavorited: isFavorited ?? this.isFavorited,
    );
  }
}

class InstructionStep {
  final int number;
  final String title;
  final String description;

  InstructionStep({
    required this.number,
    required this.title,
    required this.description,
  });

  factory InstructionStep.fromJson(Map<String, dynamic> json) {
    return InstructionStep(
      number: (json['number'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'number': number, 'title': title, 'description': description};
  }
}

/// Reads the bundled catalogue. Kept separate so tests can inject a fake.
class RecipeRepository {
  RecipeRepository({this.assetPath = 'assets/recipes/recipes.json'});

  final String assetPath;

  Future<List<Recipe>> loadCatalogue() async {
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final recipes = (decoded['recipes'] as List<dynamic>? ?? const []);
    return recipes
        .map((entry) => Recipe.fromJson(entry as Map<String, dynamic>))
        .toList(growable: true);
  }
}

/// In-memory store for the catalogue plus favourites.
///
/// Phase 3 wires persistence (Hive) through [onFavoritesChanged]; until then the
/// set starts empty and lasts for the session.
class RecipeService {
  RecipeService({
    RecipeRepository? repository,
    Set<String> favoriteIds = const {},
    List<Recipe> customRecipes = const [],
    this.onFavoritesChanged,
    this.onCustomRecipesChanged,
  }) : _repository = repository ?? RecipeRepository(),
       _favoriteIds = {...favoriteIds} {
    _custom.addAll(customRecipes);
  }

  final RecipeRepository _repository;
  final Set<String> _favoriteIds;
  final List<Recipe> _custom = [];
  final Future<void> Function(Set<String> favoriteIds)? onFavoritesChanged;
  final Future<void> Function(List<Recipe> recipes)? onCustomRecipesChanged;

  List<Recipe>? _recipes;
  Future<List<Recipe>>? _loading;

  Future<List<Recipe>> _all() async {
    if (_recipes != null) {
      _applyFavorites(_recipes!);
      return _recipes!;
    }
    _loading ??= _repository.loadCatalogue();
    final loaded = await _loading!;
    _recipes = [...loaded, ..._custom];
    _applyFavorites(_recipes!);
    return _recipes!;
  }

  void _applyFavorites(List<Recipe> recipes) {
    for (final recipe in recipes) {
      recipe.isFavorited = _favoriteIds.contains(recipe.id);
    }
  }

  Future<List<Recipe>> getTrendingRecipes() async {
    final recipes = await _all();
    return recipes.where((r) => r.isTrending).toList();
  }

  Future<List<Recipe>> getRecommendedRecipes() async {
    final recipes = await _all();
    return recipes.where((r) => r.isRecommended).toList();
  }

  Future<List<Recipe>> getAllRecipes() async => List.unmodifiable(await _all());

  Future<List<Recipe>> getFavorites() async {
    final recipes = await _all();
    return recipes.where((r) => r.isFavorited).toList();
  }

  Future<Recipe?> getRecipeById(String id) async {
    final recipes = await _all();
    for (final recipe in recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  Future<List<Recipe>> searchRecipes(String query) async {
    final recipes = await _all();
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return recipes;
    return recipes.where((r) {
      return r.title.toLowerCase().contains(trimmed) ||
          r.description.toLowerCase().contains(trimmed) ||
          r.tags.any((tag) => tag.toLowerCase().contains(trimmed)) ||
          r.ingredients.any((item) => item.toLowerCase().contains(trimmed));
    }).toList();
  }

  Future<void> toggleFavorite(String recipeId) async {
    final recipes = await _all();
    final index = recipes.indexWhere((r) => r.id == recipeId);
    if (index == -1) return;
    final recipe = recipes[index];
    recipe.isFavorited = !recipe.isFavorited;
    if (recipe.isFavorited) {
      _favoriteIds.add(recipeId);
    } else {
      _favoriteIds.remove(recipeId);
    }
    await onFavoritesChanged?.call({..._favoriteIds});
  }

  Future<bool> createRecipe(Recipe recipe) async {
    final recipes = await _all();
    if (recipes.any((r) => r.id == recipe.id)) return false;
    _custom.insert(0, recipe);
    recipes.insert(0, recipe);
    await onCustomRecipesChanged?.call(List.unmodifiable(_custom));
    return true;
  }

  /// Favourite ids, so a persistence layer can store them.
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  List<Recipe> get customRecipes => List.unmodifiable(_custom);
}
