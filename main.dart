import 'package:flutter/material.dart';

void main() => runApp(const RecipeBookApp());

class RecipeBookApp extends StatelessWidget {
  const RecipeBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recipe Book',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE56B35)),
        scaffoldBackgroundColor: const Color(0xFFFFFAF5),
      ),
      home: const RecipeHomeScreen(),
    );
  }
}

class Recipe {
  const Recipe({
    required this.name,
    required this.category,
    required this.time,
    required this.description,
    required this.ingredients,
    required this.steps,
    required this.icon,
  });

  final String name;
  final String category;
  final String time;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final IconData icon;
}

const recipes = <Recipe>[
  Recipe(
    name: 'Vegetable Fried Rice',
    category: 'Lunch',
    time: '25 min',
    description: 'A quick rice dish with colourful vegetables and mild spices.',
    ingredients: ['2 cups cooked rice', '1 cup mixed vegetables', '1 tbsp oil', '1 tbsp soy sauce', 'Salt and pepper'],
    steps: ['Heat oil in a pan.', 'Add vegetables and cook until tender.', 'Add cooked rice, soy sauce, salt and pepper.', 'Mix well and serve warm.'],
    icon: Icons.rice_bowl,
  ),
  Recipe(
    name: 'Masala Dosa',
    category: 'Breakfast',
    time: '30 min',
    description: 'Crispy dosa filled with a lightly spiced potato mixture.',
    ingredients: ['Dosa batter', '2 boiled potatoes', '1 onion', 'Mustard seeds', 'Turmeric and salt'],
    steps: ['Mash the boiled potatoes.', 'Cook onion and spices in a pan.', 'Add potatoes and mix.', 'Spread dosa batter on a hot pan.', 'Add potato filling, fold and serve.'],
    icon: Icons.breakfast_dining,
  ),
  Recipe(
    name: 'Fruit Salad',
    category: 'Dessert',
    time: '10 min',
    description: 'A refreshing bowl of seasonal fruits.',
    ingredients: ['1 apple', '1 banana', '1 cup grapes', '1 orange', 'A little honey (optional)'],
    steps: ['Wash all fruits.', 'Peel and chop fruits into bite-sized pieces.', 'Combine in a bowl.', 'Add honey if desired and serve chilled.'],
    icon: Icons.emoji_food_beverage,
  ),
];

class RecipeHomeScreen extends StatefulWidget {
  const RecipeHomeScreen({super.key});

  @override
  State<RecipeHomeScreen> createState() => _RecipeHomeScreenState();
}

class _RecipeHomeScreenState extends State<RecipeHomeScreen> {
  int selectedTab = 0;
  final Set<String> favorites = {};

  void toggleFavorite(Recipe recipe) {
    setState(() {
      if (!favorites.add(recipe.name)) favorites.remove(recipe.name);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isFavorites = selectedTab == 1;
    final visibleRecipes = recipes
        .where((recipe) => !isFavorites || favorites.contains(recipe.name))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Recipe Book', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: selectedTab == 2
          ? const AboutScreen()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                  child: Text(
                    isFavorites ? 'Your favourite recipes' : 'Find something delicious',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: visibleRecipes.isEmpty
                      ? const Center(child: Text('No favourites yet. Tap the heart on a recipe.'))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          itemCount: visibleRecipes.length,
                          itemBuilder: (context, index) {
                            final recipe = visibleRecipes[index];
                            return RecipeCard(
                              recipe: recipe,
                              isFavorite: favorites.contains(recipe.name),
                              onFavorite: () => toggleFavorite(recipe),
                            );
                          },
                        ),
                ),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) => setState(() => selectedTab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Recipes'),
          NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Favourites'),
          NavigationDestination(icon: Icon(Icons.info_outline), label: 'About'),
        ],
      ),
    );
  }
}

class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.isFavorite,
    required this.onFavorite,
  });

  final Recipe recipe;
  final bool isFavorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RecipeDetailScreen(
              recipe: recipe,
              isFavorite: isFavorite,
              onFavorite: onFavorite,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE7D8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(recipe.icon, size: 34, color: const Color(0xFFE56B35)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${recipe.category} • ${recipe.time}', style: const TextStyle(color: Colors.black54)),
                    const SizedBox(height: 4),
                    Text(recipe.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              IconButton(
                onPressed: onFavorite,
                icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.isFavorite,
    required this.onFavorite,
  });

  final Recipe recipe;
  final bool isFavorite;
  final VoidCallback onFavorite;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  bool favorite = false;

  @override
  void initState() {
    super.initState();
    favorite = widget.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        actions: [
          IconButton(
            onPressed: () {
              widget.onFavorite();
              setState(() => favorite = !favorite);
            },
            icon: Icon(favorite ? Icons.favorite : Icons.favorite_border,
                color: favorite ? Colors.red : null),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE7D8),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(recipe.icon, size: 86, color: const Color(0xFFE56B35)),
          ),
          const SizedBox(height: 18),
          Text(recipe.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('${recipe.category} • ${recipe.time}', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 12),
          Text(recipe.description, style: const TextStyle(fontSize: 16, height: 1.4)),
          const SizedBox(height: 22),
          const Text('Ingredients', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...recipe.ingredients.map((item) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.check_circle_outline, color: Color(0xFFE56B35)),
                title: Text(item),
              )),
          const SizedBox(height: 12),
          const Text('Preparation', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...List.generate(recipe.steps.length, (index) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 15,
                  backgroundColor: const Color(0xFFFFE7D8),
                  child: Text('${index + 1}', style: const TextStyle(color: Color(0xFFE56B35))),
                ),
                title: Text(recipe.steps[index]),
              )),
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book, size: 64, color: Color(0xFFE56B35)),
            SizedBox(height: 14),
            Text('About Recipe Book', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(
              'A simple recipe collection app. Browse recipes, view ingredients and preparation steps, and save favourites during this session.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
