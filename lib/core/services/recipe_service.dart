import 'dart:async';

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
    this.isFavorited = false,
  });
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
}

class RecipeService {
  final List<Recipe> _recipes = [];

  RecipeService() {
    _initMockRecipes();
  }

  void _initMockRecipes() {
    _recipes.addAll([
      Recipe(
        id: 'tuscan-creamy-chicken',
        title: 'Tuscan Creamy Chicken',
        description: 'A rich and comforting weeknight dinner, featuring tender chicken breasts smothered in a luxurious garlic, sun-dried tomato, and spinach cream sauce.',
        imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuBRPNCcF847rreunr2NPP3a6qdx2ZPqx8rzyDszgLlJVZt2UUPu19D5FyY10QiGmXJ98q2HfgCn-XG4VuNYpbJSC8z9f2wAf_xEDnS74Eyt-S4bT-R8Rk9o3ejxD12PniYDFxG7nNcpR1sA5I2r8iAI-t5xVlyooEYRtj-mVdHNhbw_g-6q9XgIQsozs3aqL1MaOaUjSA_oVNjsCBVznzjLSzpGnp8KsTlm6hNXhoJfOf5Rcv_reX9j3ibCxMeuzaHAQ63bymEPi-SB',
        tags: ['High Protein', 'Gluten-Free'],
        time: '30 min',
        difficulty: 'Medium',
        calories: 450,
        chefInsight: "For an extra depth of flavor, use the oil from the sun-dried tomato jar to sear the chicken instead of regular olive oil. It infuses the meat with a sweet, concentrated umami note.",
        ingredients: [
          '2 large chicken breasts, halved horizontally',
          '1 tbsp olive oil (or sun-dried tomato oil)',
          '3 cloves garlic, minced',
          '1/2 cup sun-dried tomatoes, drained and chopped',
          '1 cup heavy cream (or half & half)',
          '2 cups fresh baby spinach',
          '1/4 cup grated Parmesan cheese'
        ],
        steps: [
          InstructionStep(
            number: 1,
            title: 'Sear the Chicken',
            description: 'Season chicken breasts generously with salt and pepper. Heat oil in a large skillet over medium-high heat. Add chicken and sear until golden brown and cooked through, about 5-6 minutes per side. Remove chicken from the skillet and set aside on a plate.'
          ),
          InstructionStep(
            number: 2,
            title: 'Build the Flavor Base',
            description: 'In the same skillet, reduce heat to medium. Add the minced garlic and sauté for about 30 seconds until fragrant. Stir in the chopped sun-dried tomatoes and cook for another minute.'
          ),
          InstructionStep(
            number: 3,
            title: 'Create the Sauce',
            description: 'Pour in the heavy cream and bring to a gentle simmer. Let it simmer for 2-3 minutes to thicken slightly. Stir in the fresh spinach and let it wilt down into the sauce.'
          ),
          InstructionStep(
            number: 4,
            title: 'Finish & Serve',
            description: 'Stir in the grated Parmesan cheese until melted and smooth. Return the cooked chicken back to the skillet, spooning the sauce over the top. Simmer for 1 more minute until heated through. Serve immediately.'
          ),
        ],
        tools: ['Large Skillet', "Chef's Knife", 'Measuring Cups', 'Cheese Grater'],
        rating: 4.9,
        isFavorited: true,
      ),
      Recipe(
        id: 'avocado-power-bowl',
        title: 'Avocado Power Bowl',
        description: 'Rich in protein and healthy fats for a great start. A vibrant bento-styled breakfast container.',
        imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuARIbvWUGvMGff8tT_VevsG2OALLhZBUt0rkpwa_MdJrck3_r_t8TyGSLeur9_jTlmlOTMWia404FpsvNNkzQvIBv5FdekmKQiV5RcSi1uyRDlhHzXRsExLHuSrBVWAOrZEDrBblktt7PL7DS6yIlGJtJw8O37uaUHq_de0uku7-SJoQ8iWeGel_j65BiUpnZ-z3Fi5LU4yCcyaep--Rp18XTBGSDyScrDPhDGAiRXXZUhpeincJqyX-toq0go6AXVDJsQEJlngXJfy',
        tags: ['Healthy', 'Breakfast'],
        time: '15 min',
        difficulty: 'Easy',
        calories: 320,
        chefInsight: "A drop of fresh lime juice on the sliced avocados keeps them perfectly green and adds a beautiful, zesty brightness.",
        ingredients: [
          '1 ripe Haas avocado, sliced',
          '1 cup organic baby spinach',
          '1/2 cup cooked quinoa',
          '6 cherry tomatoes, halved',
          '1 large egg, poached',
          '1 tbsp toasted pumpkin seeds',
          '1 tsp lemon vinaigrette'
        ],
        steps: [
          InstructionStep(
            number: 1,
            title: 'Prep the Base',
            description: 'Add a clean bed of fresh baby spinach and cooked quinoa to a shallow minimalist serving bowl.'
          ),
          InstructionStep(
            number: 2,
            title: 'Assemble Ingredients',
            description: 'Carefully arrange the sliced avocado, halved cherry tomatoes, and pumpkin seeds in separate rows on top.'
          ),
          InstructionStep(
            number: 3,
            title: 'Top with Egg',
            description: 'Gently slide the poached egg into the center. Drizzle the lemon vinaigrette over the top, season with flaky salt and serve.'
          )
        ],
        tools: ['Medium Bowl', 'Poaching Cup', 'Paring Knife'],
        rating: 4.9,
        isFavorited: true,
      ),
      Recipe(
        id: 'shoyu-ramen',
        title: 'Classic Shoyu Ramen',
        description: 'Deep, rich broth with perfectly tender pork. An incredibly satisfying authentic ramen experience.',
        imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDuTVrfw4rEFAUc4cQ7bQwKI8t0JWlMuxq8mdxlFfeOMVhKZtXJ6EVhpZP9XRVIxwMzXxoFQ0k9-P6faCETl4A5q3oCM82FQkZTYcQAw6op2WPRbbYiT0h6ZxPOlbKr0PMblxXHHuUvYIxu1qcyfbzdZ0l7jvfefJl7_szrDR5aejhP4fLIe_5nSoS_IEEIwdmk81hNT6iH7NeIVD0f12rwfFScCOCPAoA8fju4ueZywy8Ym7TPtS9bvqql4WxULIqldUcOsIfbdq2V',
        tags: ['Dinner', 'Italian', 'Asian'],
        time: '45 min',
        difficulty: 'Hard',
        calories: 680,
        chefInsight: "Boil the eggs for exactly 6 minutes and 15 seconds, then immediately plunge them into an ice bath to get a beautiful custard-like jammy yolk.",
        ingredients: [
          '2 packs fresh ramen noodles',
          '4 cups pork or chicken bone broth',
          '4 slices chashu pork belly',
          '2 soft-boiled eggs, halved',
          '1/2 cup fresh scallions, sliced',
          '2 tbsp shoyu tare sauce',
          '1 sheet nori seaweed, cut into quarters'
        ],
        steps: [
          InstructionStep(
            number: 1,
            title: 'Simmer the Broth',
            description: 'Bring the bone broth to a steady simmer, stirring in the shoyu tare to create a glossy, deep brown savory soup base.'
          ),
          InstructionStep(
            number: 2,
            title: 'Boil noodles',
            description: 'Cook fresh noodles in boiling water for exactly 2 minutes, then drain thoroughly.'
          ),
          InstructionStep(
            number: 3,
            title: 'Assemble',
            description: 'Divide the hot noodles into large ceramic bowls. Ladle the boiling shoyu broth over noodles. Top each with two pork slices, jammy egg halves, fresh scallions, and a sheet of nori.'
          )
        ],
        tools: ['Deep Ramen Bowls', 'Noodle Strainer', 'Stockpot'],
        rating: 4.7,
        isFavorited: false,
      ),
      Recipe(
        id: 'creamy-basil-pasta',
        title: 'Creamy Basil Pasta',
        description: 'A quick, elegant dinner using fresh ingredients. Twirled perfectly in a garlic cream sauce.',
        imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDGp9TxQTa50GgncIywovj3PVejOEc45bH5K6I5Uu9_j36SJbqycWzS6o_62DuMZQguMmfb0Lbtf6PnePCbmNOb53mrBuFX9cV7mYrUNgt3lGy86TxuoRUsd8Iw4mou5Yv-ySVAeNlJWlP_8LHnCj1hNBD7h3hc6yQ1olgcQDi4zi5jC0HXrmK86kOSSX1SDJxcHL1v2_yULFIhFwdby_x7qOrmn1Ux5wlmtE6d9HqeF6qGS6MUJZYpqwfkoZTfWGJEx8ayj4ph0PgX',
        tags: ['Italian', 'Dinner', 'Vegetarian'],
        time: '20 min',
        difficulty: 'Easy',
        calories: 390,
        chefInsight: "Save a cup of pasta boiling water! Starchy water is the secret to emulsifying with the cream and making the sauce perfectly velvety and sticky.",
        ingredients: [
          '8 oz spaghetti or fettuccine',
          '2 tbsp salted butter',
          '3 cloves garlic, crushed',
          '1/2 cup heavy cream',
          '1 cup fresh sweet basil leaves',
          '1/3 cup Parmesan cheese, grated',
          '1/2 tsp crushed red pepper flakes'
        ],
        steps: [
          InstructionStep(
            number: 1,
            title: 'Boil Pasta',
            description: 'Cook pasta in salted boiling water until al dente. Reserve 1/2 cup water, then drain.'
          ),
          InstructionStep(
            number: 2,
            title: 'Make Butter Garlic Cream',
            description: 'Melt butter in a pan over medium heat. Sauté crushed garlic until gold. Stir in heavy cream and let bubble.'
          ),
          InstructionStep(
            number: 3,
            title: 'Toss & Emulsify',
            description: 'Add the pasta directly to the sauce, pour in the grated cheese and fresh basil. Toss vigorously, adding reserved pasta water if needed to reach a glossy coating.'
          )
        ],
        tools: ['Pasta Pot', 'Large Saute Pan', 'Tongs'],
        rating: 4.9,
        isFavorited: false,
      ),
      Recipe(
        id: 'chicken-biryani',
        title: 'Authentic Chicken Biryani',
        description: 'Aromatic rice layered with spiced, tender chicken. A masterpiece of traditional Pakistani spice and slow cooking.',
        imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDVKOk6dpvMzorSOvfqBh1xYcvcd_VQ71deCiQjFkee0DM_y_V72KtwPMCiEG_NXaJkCrX0WsCUlvJ0-1WgczfpWIP-wJ05fHvxVNEOfMHWbs4fl5scJf9LDdctgEQGNR0QLJU-sT-PCwuC-8Kc80q4JPOuV0n8iao3UTxwz3JCzNfvJze-iHuJhrZWrkyNtUe1n9vIytM9QRA992XVNkyOj6roL4e_g0yEZIc4ovfJQ8kNuALyWjLkrfvIxbEmkkAwZAcCg-r-TEyt',
        tags: ['Pakistani', 'Dinner', 'High Protein'],
        time: '60 min',
        difficulty: 'Hard',
        calories: 550,
        chefInsight: "Always use long-grain Basmati rice. Soak the rice for 30 minutes before boiling, and cook it to exactly 70% done before layering to prevent sogginess during 'Dum' steaming.",
        ingredients: [
          '2 cups premium Basmati rice',
          '1 lb chicken thighs, cut in pieces',
          '1 cup yogurt, whisked',
          '2 large onions, thinly sliced',
          '2 tbsp ginger-garlic paste',
          '3 tbsp Biryani masala spice blend',
          '1/2 cup fresh mint & coriander',
          'A pinch of saffron soaked in warm milk'
        ],
        steps: [
          InstructionStep(
            number: 1,
            title: 'Marinate the Chicken',
            description: 'Combine chicken with yogurt, ginger-garlic paste, half the sliced onions (fried until brown), and Biryani masala. Let marinate for 30 minutes.'
          ),
          InstructionStep(
            number: 2,
            title: 'Boil Basmati Rice',
            description: 'Cook soaked rice in highly salted water with whole spices (cardamom, cloves, bay leaf) until 70% cooked. Drain and set aside.'
          ),
          InstructionStep(
            number: 3,
            title: 'Layer & Steam (Dum)',
            description: 'In a heavy pot, cook the marinated chicken until tender. Layer the parboiled rice over the chicken, sprinkle fresh mint, coriander, and saffron milk. Seal the pot with foil and steam on very low heat for 15 minutes.'
          )
        ],
        tools: ['Heavy Bottom Pot (Biryani Handi)', 'Frying Pan', 'Rice Strainer'],
        rating: 4.8,
        isFavorited: false,
      ),
    ]);
  }

  Future<List<Recipe>> getTrendingRecipes() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _recipes.where((r) => r.tags.contains('Healthy') || r.tags.contains('Breakfast') || r.id == 'shoyu-ramen').toList();
  }

  Future<List<Recipe>> getRecommendedRecipes() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _recipes.where((r) => r.id == 'creamy-basil-pasta' || r.id == 'chicken-biryani' || r.id == 'tuscan-creamy-chicken').toList();
  }

  Future<Recipe?> getRecipeById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _recipes.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<Recipe>> searchRecipes(String query) async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (query.isEmpty) return _recipes;
    final lowercaseQuery = query.toLowerCase();
    return _recipes.where((r) {
      return r.title.toLowerCase().contains(lowercaseQuery) ||
          r.description.toLowerCase().contains(lowercaseQuery) ||
          r.tags.any((tag) => tag.toLowerCase().contains(lowercaseQuery));
    }).toList();
  }

  Future<void> toggleFavorite(String recipeId) async {
    final index = _recipes.indexWhere((r) => r.id == recipeId);
    if (index != -1) {
      _recipes[index].isFavorited = !_recipes[index].isFavorited;
    }
  }

  Future<bool> createRecipe(Recipe recipe) async {
    await Future.delayed(const Duration(seconds: 2));
    _recipes.insert(0, recipe);
    return true;
  }
}
