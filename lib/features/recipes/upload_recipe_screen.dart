import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_theme.dart';
import '../../core/services/providers.dart';
import '../../core/services/recipe_service.dart';

class UploadRecipeScreen extends ConsumerStatefulWidget {
  const UploadRecipeScreen({super.key});

  @override
  ConsumerState<UploadRecipeScreen> createState() => _UploadRecipeScreenState();
}

class _UploadRecipeScreenState extends ConsumerState<UploadRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _timeController = TextEditingController(text: '25 min');
  final _caloriesController = TextEditingController(text: '350');
  final _insightController = TextEditingController();

  final List<String> _ingredients = [];
  final _ingredientInputController = TextEditingController();

  final List<InstructionStep> _steps = [];
  final _stepTitleController = TextEditingController();
  final _stepDescController = TextEditingController();

  bool _isUploading = false;
  String _difficulty = 'Easy';

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _timeController.dispose();
    _caloriesController.dispose();
    _insightController.dispose();
    _ingredientInputController.dispose();
    _stepTitleController.dispose();
    _stepDescController.dispose();
    super.dispose();
  }

  void _addIngredient() {
    final text = _ingredientInputController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _ingredients.add(text);
        _ingredientInputController.clear();
      });
    }
  }

  void _addStep() {
    final title = _stepTitleController.text.trim();
    final desc = _stepDescController.text.trim();
    if (title.isNotEmpty && desc.isNotEmpty) {
      setState(() {
        _steps.add(
          InstructionStep(
            number: _steps.length + 1,
            title: title,
            description: desc,
          ),
        );
        _stepTitleController.clear();
        _stepDescController.clear();
      });
    }
  }

  Future<void> _submitRecipe() async {
    if (!_formKey.currentState!.validate()) return;
    if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one ingredient.')),
      );
      return;
    }
    if (_steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one instruction step.'),
        ),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    final newRecipe = Recipe(
      id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      // No image picker yet (Phase 4), so the project-owned cover placeholder
      // is used until a picked photo can be stored.
      imageUrl: 'assets/images/placeholders/recipe-cover.jpg',
      tags: ['Uploaded', _difficulty],
      time: _timeController.text.trim(),
      difficulty: _difficulty,
      calories: int.tryParse(_caloriesController.text) ?? 300,
      chefInsight: _insightController.text.isNotEmpty
          ? _insightController.text.trim()
          : "Enjoy cooking your fresh homemade recipe!",
      ingredients: _ingredients,
      steps: _steps,
      rating: 5.0,
      isFavorited: true,
    );

    final success = await ref
        .read(recipeServiceProvider)
        .createRecipe(newRecipe);

    if (success && mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.dialogRadius),
          ),
          title: const Text('Recipe Shared!'),
          content: const Text(
            'Your culinary masterpiece has been successfully uploaded to your ScanDish book and shared! 🌟🍲',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                context.pop(); // Go back
              },
              child: const Text('Great'),
            ),
          ],
        ),
      );
    }

    setState(() {
      _isUploading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: const Text('Upload Recipe'),
        leading: IconButton(
          tooltip: 'Go back',
          icon: Icon(Icons.arrow_back, color: context.appColors.primaryTeal),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cover Photo Selector
              Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  color: context.appColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  border: Border.all(
                    color: context.appColors.outlineVariant,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      color: context.appColors.primaryTeal,
                      size: 36,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Upload cover photo',
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.appColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Title
              Text(
                'General Details',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Recipe Title',
                  hintText: 'e.g. Creamy Marinara Pasta',
                  filled: true,
                  fillColor: context.appColors.surfaceContainerLow,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Title is required' : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Write a short recipe description...',
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: context.appColors.surfaceContainerLow,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (val) => val == null || val.isEmpty
                    ? 'Description is required'
                    : null,
              ),

              const SizedBox(height: 24),

              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width > 600
                        ? (MediaQuery.of(context).size.width - 72) / 3
                        : double.infinity,
                    child: TextFormField(
                      controller: _timeController,
                      decoration: InputDecoration(
                        labelText: 'Cooking Time',
                        hintText: '20 min',
                        filled: true,
                        fillColor: context.appColors.surfaceContainerLow,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 18,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppTheme.buttonRadius,
                          ),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: (val) =>
                          val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width > 600
                        ? (MediaQuery.of(context).size.width - 72) / 3
                        : double.infinity,
                    child: Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: context.appColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(
                          AppTheme.buttonRadius,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: _difficulty,
                          borderRadius: BorderRadius.circular(16),
                          items: ['Easy', 'Medium', 'Hard'].map((item) {
                            return DropdownMenuItem<String>(
                              value: item,
                              child: Text(item),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _difficulty = val;
                              });
                            }
                          },
                          hint: const Text('Difficulty'),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width > 600
                        ? (MediaQuery.of(context).size.width - 72) / 3
                        : double.infinity,
                    child: TextFormField(
                      controller: _caloriesController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Calories',
                        hintText: '250',
                        filled: true,
                        fillColor: context.appColors.surfaceContainerLow,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 18,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppTheme.buttonRadius,
                          ),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: (val) =>
                          val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Chef Insight
              Text(
                'Chef Insight Tip',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _insightController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText:
                      "Add professional cooking advice for this recipe...",
                ),
              ),
              const SizedBox(height: 28),

              // Ingredients
              Text(
                'Ingredients List',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ingredientInputController,
                      decoration: const InputDecoration(
                        hintText: 'Ingredient (e.g. 2 cloves Garlic)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    backgroundColor: context.appColors.primaryTeal,
                    child: IconButton(
                      tooltip: 'Add ingredient',
                      icon: const Icon(Icons.add, color: Colors.white),
                      onPressed: _addIngredient,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_ingredients.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.appColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: _ingredients.map((ing) {
                      return ListTile(
                        leading: Icon(
                          Icons.check,
                          color: context.appColors.primaryTeal,
                          size: 18,
                        ),
                        title: Text(ing, style: const TextStyle(fontSize: 14)),
                        trailing: IconButton(
                          tooltip: 'Remove item',
                          icon: Icon(
                            Icons.delete_outline,
                            color: context.appColors.softRed,
                          ),
                          onPressed: () {
                            setState(() {
                              _ingredients.remove(ing);
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 28),

              // Steps
              Text(
                'Directions (Steps)',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.appColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _stepTitleController,
                      decoration: const InputDecoration(
                        hintText: 'Step Title (e.g. Prep chicken)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _stepDescController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Detailed description',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _addStep,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Step'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (_steps.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _steps.length,
                  itemBuilder: (context, index) {
                    final step = _steps[index];
                    return Card(
                      margin: const EdgeInsets.only(top: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 12,
                          backgroundColor: context.appColors.primaryTeal,
                          child: Text(
                            step.number.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        title: Text(
                          step.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          step.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          tooltip: 'Remove item',
                          icon: Icon(
                            Icons.delete_outline,
                            color: context.appColors.softRed,
                          ),
                          onPressed: () {
                            setState(() {
                              _steps.removeAt(index);
                              // Re-number
                              for (int i = 0; i < _steps.length; i++) {
                                _steps[i] = InstructionStep(
                                  number: i + 1,
                                  title: _steps[i].title,
                                  description: _steps[i].description,
                                );
                              }
                            });
                          },
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 40),

              // Publish CTA
              ElevatedButton(
                onPressed: _isUploading ? null : _submitRecipe,
                child: _isUploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Text('Publish Recipe'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
