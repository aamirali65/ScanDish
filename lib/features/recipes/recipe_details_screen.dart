import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_theme.dart';
import '../../core/ui/state_views.dart';
import '../../core/ui/stat_tile.dart';
import '../../core/services/recipe_service.dart';
import '../../core/services/providers.dart';

class RecipeDetailsScreen extends ConsumerStatefulWidget {
  final String recipeId;
  const RecipeDetailsScreen({super.key, required this.recipeId});

  @override
  ConsumerState<RecipeDetailsScreen> createState() =>
      _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends ConsumerState<RecipeDetailsScreen> {
  Recipe? _recipe;
  bool _isLoading = true;

  // Active step timer variables
  Timer? _timer;
  int _secondsLeft = 300; // 5 minutes mock timer
  bool _isTimerRunning = false;

  @override
  void initState() {
    super.initState();
    _fetchRecipe();
  }

  Future<void> _fetchRecipe() async {
    final service = ref.read(recipeServiceProvider);
    final res = await service.getRecipeById(widget.recipeId);
    if (mounted) {
      setState(() {
        _recipe = res;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_isTimerRunning) {
      _timer?.cancel();
      setState(() {
        _isTimerRunning = false;
      });
    } else {
      setState(() {
        _isTimerRunning = true;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_secondsLeft > 0) {
          setState(() {
            _secondsLeft--;
          });
        } else {
          timer.cancel();
          setState(() {
            _isTimerRunning = false;
          });
          _showTimerCompleted();
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _secondsLeft = 300;
      _isTimerRunning = false;
    });
  }

  void _showTimerCompleted() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.dialogRadius),
        ),
        title: const Text('Cooking Step Done!'),
        content: const Text(
          'The timer has completed. Ready to move to the next chef step! 🍳🏆',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Awesome'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: context.appColors.primaryTeal,
          ),
        ),
      );
    }

    if (_recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Recipe not found.')),
      );
    }

    final recipe = _recipe!;

    return Scaffold(
      backgroundColor: context.appColors.background,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Hero Image Section
            Stack(
              children: [
                SizedBox(
                  height: 320,
                  width: double.infinity,
                  child: AppImage(url: recipe.imageUrl, fit: BoxFit.cover),
                ),
                // Custom Overlay shadow
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black45,
                          Colors.transparent,
                          Colors.black45,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                // Header row controls
                Positioned(
                  top: 50,
                  left: 20,
                  right: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.black26,
                        child: IconButton(
                          tooltip: 'Go back',
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                          onPressed: () => context.pop(),
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor: Colors.black26,
                        child: IconButton(
                          tooltip: recipe.isFavorited
                              ? 'Remove from favourites'
                              : 'Save recipe',
                          icon: Icon(
                            recipe.isFavorited
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: recipe.isFavorited
                                ? context.appColors.softRed
                                : Colors.white,
                          ),
                          onPressed: () async {
                            await ref
                                .read(recipeServiceProvider)
                                .toggleFavorite(recipe.id);
                            setState(() {
                              recipe.isFavorited = !recipe.isFavorited;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                // Title and Tags overlay on image bottom
                Positioned(
                  bottom: 24,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: recipe.tags.map((tag) {
                          return Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: context.appColors.primaryTeal.withValues(
                                alpha: 0.85,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              tag,
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        recipe.title,
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              color: Colors.white,
                              fontSize: 28,
                              letterSpacing: -0.01,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. Quick stats row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatTile(
                        Icons.schedule,
                        recipe.time,
                        'Cooking Time',
                      ),
                      _buildStatTile(
                        Icons.emoji_events_outlined,
                        recipe.difficulty,
                        'Difficulty',
                      ),
                      _buildStatTile(
                        Icons.local_fire_department_outlined,
                        '${recipe.calories} kcal',
                        'Calories',
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // 3. Chef's Insight Card (Japandi orange style)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: context.appColors.accentOrange.withValues(
                        alpha: 0.08,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: context.appColors.accentOrange.withValues(
                          alpha: 0.3,
                        ),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb,
                              color: context.appColors.accentOrange,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Chef's Professional Insight",
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.brown[800],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          recipe.chefInsight,
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            height: 1.45,
                            color: Colors.brown[900],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 4. Required Tools Section
                  if (recipe.tools.isNotEmpty) ...[
                    Text(
                      'Required Tools',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: recipe.tools.map((tool) {
                        return Chip(
                          label: Text(tool),
                          backgroundColor:
                              context.appColors.surfaceContainerLow,
                          labelStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          side: BorderSide.none,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 28),
                  ],

                  // 5. Ingredients Section
                  Text(
                    'Ingredients Required',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.appColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: recipe.ingredients.map((ingredient) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(top: 4.0),
                                child: Icon(
                                  Icons.radio_button_checked,
                                  color: context.appColors.primaryTealContainer,
                                  size: 14,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  ingredient,
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 6. Directions Steps Timeline with built-in action timer
                  Text(
                    'Step-by-Step Directions',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recipe.steps.length,
                    itemBuilder: (context, index) {
                      final step = recipe.steps[index];
                      final isFirstStep = index == 0;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: context.appColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor:
                                      context.appColors.primaryTeal,
                                  child: Text(
                                    step.number.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    step.title,
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              step.description,
                              style: GoogleFonts.nunito(
                                fontSize: 13,
                                color: context.appColors.textSecondary,
                                height: 1.5,
                              ),
                            ),

                            // If this is the active timer step, render our active controller:
                            if (isFirstStep) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: context.appColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.timer_outlined,
                                      color: context.appColors.primaryTeal,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      _formatTime(_secondsLeft),
                                      style: GoogleFonts.nunito(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: context.appColors.textPrimary,
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      tooltip: _isTimerRunning
                                          ? 'Pause timer'
                                          : 'Start timer',
                                      icon: Icon(
                                        _isTimerRunning
                                            ? Icons.pause_circle
                                            : Icons.play_circle,
                                        color: context.appColors.primaryTeal,
                                        size: 28,
                                      ),
                                      onPressed: _toggleTimer,
                                    ),
                                    IconButton(
                                      tooltip: 'Reset timer',
                                      icon: Icon(
                                        Icons.replay,
                                        color: context.appColors.textSecondary,
                                        size: 24,
                                      ),
                                      onPressed: _resetTimer,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile(IconData icon, String value, String label) {
    return StatTile(
      icon: icon,
      value: value,
      label: label,
      width: (MediaQuery.of(context).size.width - 64) / 3,
    );
  }
}
