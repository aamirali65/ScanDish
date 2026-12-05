import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/app_theme.dart';
import '../../core/config/app_router.dart';
import '../../core/services/providers.dart';
import '../../core/services/recipe_service.dart';
import '../../core/services/community_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final currentTab = ref.watch(currentTabProvider);

    final List<Widget> views = [
      const HomeDashboardView(),
      const DiscoverView(),
      const SizedBox.shrink(), // Scanner is opened as full screen
      const CommunityView(),
      const ProfileView(),
    ];

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: views[currentTab],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 24,
              offset: const Offset(0, -4),
            )
          ],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Home
                _buildNavItem(
                  index: 0,
                  icon: Icons.home,
                  filledIcon: Icons.home,
                  label: 'Home',
                  currentTab: currentTab,
                ),
                // Discover
                _buildNavItem(
                  index: 1,
                  icon: Icons.explore_outlined,
                  filledIcon: Icons.explore,
                  label: 'Discover',
                  currentTab: currentTab,
                ),
                // Scan (Floating Center Accent)
                GestureDetector(
                  onTap: () {
                    context.push(AppRouter.scanner);
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryTeal,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryTeal.withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: const Icon(
                          Icons.photo_camera,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Scan',
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Community
                _buildNavItem(
                  index: 3,
                  icon: Icons.group_outlined,
                  filledIcon: Icons.group,
                  label: 'Community',
                  currentTab: currentTab,
                ),
                // Profile
                _buildNavItem(
                  index: 4,
                  icon: Icons.person_outline,
                  filledIcon: Icons.person,
                  label: 'Profile',
                  currentTab: currentTab,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData filledIcon,
    required String label,
    required int currentTab,
  }) {
    final isActive = index == currentTab;
    return GestureDetector(
      onTap: () {
        ref.read(currentTabProvider.notifier).setTab(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primaryTeal.withValues(alpha: 0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? filledIcon : icon,
              color: isActive ? AppTheme.primaryTeal : AppTheme.textSecondary,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppTheme.primaryTeal : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------
// TAB VIEW 0: HOME DASHBOARD VIEW
// ---------------------------------------------
class HomeDashboardView extends ConsumerStatefulWidget {
  const HomeDashboardView({super.key});

  @override
  ConsumerState<HomeDashboardView> createState() => _HomeDashboardViewState();
}

class _HomeScreenCategory {
  final String label;
  final bool isActive;
  _HomeScreenCategory(this.label, {this.isActive = false});
}

class _HomeDashboardViewState extends ConsumerState<HomeDashboardView> {
  final List<_HomeScreenCategory> _categories = [
    _HomeScreenCategory('Breakfast', isActive: true),
    _HomeScreenCategory('Lunch'),
    _HomeScreenCategory('Dinner'),
    _HomeScreenCategory('Italian'),
    _HomeScreenCategory('Pakistani'),
  ];

  String _selectedCategory = 'Breakfast';

  @override
  Widget build(BuildContext context) {
    final recipeService = ref.watch(recipeServiceProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      // Custom TopAppBar
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: AppTheme.surfaceLight,
        titleSpacing: 20,
        leadingWidth: 0,
        leading: const SizedBox.shrink(),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuDolPjIaUtDi2WQ-Q40Xdj8U7WWhqT_xqmJuQ_Ls8FDcrgJcssIqS-i0BBKE3pabSzVfIUcT51oNfpNN1h8v0TR-sV5ETINGv_KRpnBxroFFHFzT70wDrpN0vWGuQFesAAWLrwnNZcYjH5lYg5Obk9oFWhQWI_DO-8kEd02G7jjOp7mnpm7321kCO-LCA7Lueq-HBwmLMznVEs0qIirYl9Lu88DwGSX_EyEweMGhvxHLFuLsV0Bvy_dhAFpHCurzStb75cpJ44zrQIX',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                user != null ? 'Good morning, ${user.displayName.split(' ')[0]}' : 'Good morning, Chef',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                  color: AppTheme.primaryTeal,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              ref.read(currentTabProvider.notifier).setTab(1); // Go to Discover/Search tab
            },
            icon: const Icon(Icons.search, color: AppTheme.primaryTeal, size: 28),
          ),
          IconButton(
            onPressed: () => context.push(AppRouter.notifications),
            icon: const Icon(Icons.notifications_none_outlined, color: AppTheme.primaryTeal, size: 26),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Action: Scan Ingredients Button
            ElevatedButton.icon(
              onPressed: () => context.push(AppRouter.scanner),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryTeal,
                shadowColor: Colors.black.withValues(alpha: 0.04),
                elevation: 4,
              ),
              icon: const Icon(Icons.photo_camera, color: Colors.white),
              label: const Text('Scan Ingredients'),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Let ScanDish suggest a recipe based on what you have.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Horizontal Categories Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((category) {
                  final isSelected = category.label == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: ChoiceChip(
                      label: Text(category.label),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCategory = category.label;
                          });
                        }
                      },
                      labelStyle: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? AppTheme.primaryTeal : AppTheme.textSecondary,
                      ),
                      selectedColor: AppTheme.primaryTeal.withValues(alpha: 0.1),
                      backgroundColor: AppTheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: BorderSide(
                          color: isSelected ? AppTheme.primaryTeal.withValues(alpha: 0.2) : Colors.transparent,
                        ),
                      ),
                      showCheckmark: false,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 32),

            // Trending Recipes Carousel
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trending Recipes',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    ref.read(currentTabProvider.notifier).setTab(1); // Go to Discover tab
                  },
                  child: const Text('See all', style: TextStyle(color: AppTheme.primaryTeal, fontSize: 12)),
                )
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<Recipe>>(
              future: recipeService.getTrendingRecipes(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 260,
                    child: Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal)),
                  );
                }
                final trending = snapshot.data!;
                final screenHeight = MediaQuery.of(context).size.height;
                return SizedBox(
                  height: screenHeight * 0.38,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: trending.length,
                    itemBuilder: (context, index) {
                      final recipe = trending[index];
                      return Container(
                        width: 280,
                        margin: const EdgeInsets.only(right: 16.0),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                context.push('/recipe/${recipe.id}');
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Recipe Image
                                  Stack(
                                    children: [
                                      SizedBox(
                                        height: 180,
                                        width: double.infinity,
                                        child: Image.network(recipe.imageUrl, fit: BoxFit.cover),
                                      ),
                                      Positioned(
                                        top: 16,
                                        right: 16,
                                        child: CircleAvatar(
                                          backgroundColor: Colors.white.withValues(alpha: 0.9),
                                          radius: 18,
                                          child: IconButton(
                                            padding: EdgeInsets.zero,
                                            icon: Icon(
                                              recipe.isFavorited ? Icons.favorite : Icons.favorite_border,
                                              color: AppTheme.softRed,
                                              size: 20,
                                            ),
                                            onPressed: () async {
                                              await recipeService.toggleFavorite(recipe.id);
                                              setState(() {});
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Details
                                  Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppTheme.accentOrange.withValues(alpha: 0.2),
                                                borderRadius: BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                recipe.tags.first,
                                                style: GoogleFonts.nunito(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.brown[800],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(Icons.schedule, size: 14, color: AppTheme.textSecondary),
                                            const SizedBox(width: 4),
                                            Text(recipe.time, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          recipe.title,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          recipe.description,
                                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 32),

            // Recommended section
            Text(
              'Recommended for you',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 22,
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Recipe>>(
              future: recipeService.getRecommendedRecipes(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal));
                }
                final recs = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recs.length,
                  itemBuilder: (context, index) {
                    final recipe = recs[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(24.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: InkWell(
                        onTap: () => context.push('/recipe/${recipe.id}'),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                recipe.imageUrl,
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    recipe.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    recipe.description,
                                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.star, color: AppTheme.primaryTeal, size: 14),
                                          const SizedBox(width: 4),
                                          Text(
                                            recipe.rating.toString(),
                                            style: const TextStyle(
                                              color: AppTheme.primaryTeal,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: const BoxDecoration(
                                          color: AppTheme.surfaceContainerLow,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.add, size: 16, color: AppTheme.textPrimary),
                                      )
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRouter.aiChat),
        backgroundColor: AppTheme.primaryTeal,
        shape: const CircleBorder(),
        child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
      ),
    );
  }
}

// ---------------------------------------------
// TAB VIEW 1: DISCOVER VIEW
// ---------------------------------------------
class DiscoverView extends ConsumerStatefulWidget {
  const DiscoverView({super.key});

  @override
  ConsumerState<DiscoverView> createState() => _DiscoverViewState();
}

class _DiscoverViewState extends ConsumerState<DiscoverView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recipeService = ref.watch(recipeServiceProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Discover Recipes'),
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          // Elegant Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search ingredients, meals...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Filter Chips Row
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: ['All', 'Healthy', 'Dinner', 'Italian', 'Pakistani', 'Gluten-Free'].map((filter) {
                  final isSelected = filter == _selectedFilter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
                      selectedColor: AppTheme.primaryTeal.withValues(alpha: 0.15),
                      backgroundColor: AppTheme.surfaceContainerLowest,
                      labelStyle: GoogleFonts.nunito(
                        color: isSelected ? AppTheme.primaryTeal : AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      showCheckmark: false,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Masonry Grid layout of recipes
          Expanded(
            child: FutureBuilder<List<Recipe>>(
              future: recipeService.searchRecipes(_searchQuery),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal));
                }
                
                var list = snapshot.data!;
                if (_selectedFilter != 'All') {
                  list = list.where((r) => r.tags.contains(_selectedFilter)).toList();
                }

                if (list.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.restaurant, size: 64, color: AppTheme.outlineVariant),
                        const SizedBox(height: 16),
                        Text(
                          'No recipes found',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: AppTheme.textSecondary,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final recipe = list[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(24.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => context.push('/recipe/${recipe.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  SizedBox(
                                    width: double.infinity,
                                    height: double.infinity,
                                    child: Image.network(recipe.imageUrl, fit: BoxFit.cover),
                                  ),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: CircleAvatar(
                                      backgroundColor: Colors.white.withValues(alpha: 0.9),
                                      radius: 16,
                                      child: Icon(Icons.favorite, color: recipe.isFavorited ? AppTheme.softRed : AppTheme.outlineVariant, size: 16),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    recipe.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        recipe.time,
                                        style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                                      ),
                                      Row(
                                        children: [
                                          const Icon(Icons.star, color: AppTheme.primaryTeal, size: 12),
                                          const SizedBox(width: 2),
                                          Text(
                                            recipe.rating.toString(),
                                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                          )
                                        ],
                                      )
                                    ],
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

// ---------------------------------------------
// TAB VIEW 3: COMMUNITY FEED VIEW
// ---------------------------------------------
class CommunityView extends ConsumerStatefulWidget {
  const CommunityView({super.key});

  @override
  ConsumerState<CommunityView> createState() => _CommunityViewState();
}

class _CommunityViewState extends ConsumerState<CommunityView> {
  final TextEditingController _postController = TextEditingController();
  bool _isPosting = false;

  @override
  void dispose() {
    _postController.dispose();
    super.dispose();
  }

  Future<void> _submitPost() async {
    final text = _postController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _isPosting = true;
    });

    await ref.read(communityServiceProvider).createPost(text, null);
    _postController.clear();
    
    setState(() {
      _isPosting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final communityService = ref.watch(communityServiceProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Community Feed'),
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          // Create Post Box
          Container(
            padding: const EdgeInsets.all(16.0),
            color: AppTheme.surfaceContainerLowest,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  backgroundImage: NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuDolPjIaUtDi2WQ-Q40Xdj8U7WWhqT_xqmJuQ_Ls8FDcrgJcssIqS-i0BBKE3pabSzVfIUcT51oNfpNN1h8v0TR-sV5ETINGv_KRpnBxroFFHFzT70wDrpN0vWGuQFesAAWLrwnNZcYjH5lYg5Obk9oFWhQWI_DO-8kEd02G7jjOp7mnpm7321kCO-LCA7Lueq-HBwmLMznVEs0qIirYl9Lu88DwGSX_EyEweMGhvxHLFuLsV0Bvy_dhAFpHCurzStb75cpJ44zrQIX'),
                  radius: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      TextField(
                        controller: _postController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: "What are you cooking today, Chef?",
                          filled: true,
                          fillColor: AppTheme.surfaceContainerLow,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.image_outlined, color: AppTheme.primaryTeal),
                            onPressed: () {},
                          ),
                          ElevatedButton(
                            onPressed: _isPosting ? null : _submitPost,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(80, 36),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: _isPosting
                                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Text('Post', style: TextStyle(fontSize: 12)),
                          )
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Community Feed List
          Expanded(
            child: FutureBuilder<List<CommunityPost>>(
              future: communityService.getFeedPosts(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal));
                }
                final posts = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header: Creator Profile
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundImage: NetworkImage(post.creatorAvatar),
                                  radius: 22,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(post.creatorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                      Text(post.creatorTitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                                    ],
                                  ),
                                ),
                                OutlinedButton(
                                  onPressed: () async {
                                    await communityService.toggleFollowCreator(post.id);
                                    setState(() {});
                                  },
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(80, 32),
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    side: BorderSide(color: post.isFollowingCreator ? AppTheme.outlineVariant : AppTheme.primaryTeal),
                                  ),
                                  child: Text(
                                    post.isFollowingCreator ? 'Following' : 'Follow',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: post.isFollowingCreator ? AppTheme.textSecondary : AppTheme.primaryTeal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Post text content
                            Text(post.content, style: const TextStyle(fontSize: 14, height: 1.4)),
                            const SizedBox(height: 12),

                            // Optional Post Image
                            if (post.postImage != null) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.network(
                                  post.postImage!,
                                  width: double.infinity,
                                  height: 200,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],

                            // Actions: Likes & comments
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(
                                    post.isLiked ? Icons.favorite : Icons.favorite_border,
                                    color: post.isLiked ? AppTheme.softRed : AppTheme.textSecondary,
                                  ),
                                  onPressed: () async {
                                    await communityService.toggleLike(post.id);
                                    setState(() {});
                                  },
                                ),
                                Text('${post.likes} likes', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                const SizedBox(width: 24),
                                const Icon(Icons.chat_bubble_outline, size: 20, color: AppTheme.textSecondary),
                                const SizedBox(width: 8),
                                Text('${post.comments} comments', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                const Spacer(),
                                Text(post.timeAgo, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

// ---------------------------------------------
// TAB VIEW 4: PROFILE VIEW
// ---------------------------------------------
class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: AppTheme.primaryTeal),
            onPressed: () => context.push(AppRouter.settings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // User Avatar Card
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: NetworkImage(
                          user?.photoUrl ??
                              'https://lh3.googleusercontent.com/aida-public/AB6AXuDolPjIaUtDi2WQ-Q40Xdj8U7WWhqT_xqmJuQ_Ls8FDcrgJcssIqS-i0BBKE3pabSzVfIUcT51oNfpNN1h8v0TR-sV5ETINGv_KRpnBxroFFHFzT70wDrpN0vWGuQFesAAWLrwnNZcYjH5lYg5Obk9oFWhQWI_DO-8kEd02G7jjOp7mnpm7321kCO-LCA7Lueq-HBwmLMznVEs0qIirYl9Lu88DwGSX_EyEweMGhvxHLFuLsV0Bvy_dhAFpHCurzStb75cpJ44zrQIX',
                        ),
                      ),
                      if (user?.isPremium == true)
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppTheme.accentOrange,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.star, color: Colors.white, size: 16),
                        )
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.displayName ?? 'Chef Cook',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  Text(
                    user?.anonymousLabel ?? 'Anonymous chef',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  if (user?.isPremium == true)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.accentOrange.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'PRO MEMBER',
                        style: TextStyle(
                          color: Colors.deepOrange,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // User Stats Row
            Row(
              children: [
                _buildStatItem('Saved', '14'),
                const SizedBox(width: 12),
                _buildStatItem('Uploaded', '3'),
                const SizedBox(width: 12),
                _buildStatItem('Scans', '42'),
              ],
            ),
            const SizedBox(height: 24),

            // Profile Quick Shortcuts
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.restaurant_menu, color: AppTheme.primaryTeal),
                    title: const Text('My Custom Recipes'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRouter.uploadRecipe),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.star_outline, color: AppTheme.accentOrange),
                    title: const Text('Upgrade to Premium'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRouter.premium),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.info_outline, color: AppTheme.primaryTeal),
                    title: const Text('About ScanDish'),
                    subtitle: const Text('Version 1.0.0 • Anonymous install', style: TextStyle(fontSize: 12)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'ScanDish',
                        applicationVersion: '1.0.0+1',
                        applicationLegalese: 'ScanDish: Fridge Recipe Scanner',
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.primaryTeal),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
