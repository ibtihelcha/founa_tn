
import 'package:flutter/material.dart';

import '../../models/recipe.dart';
import '../../viewmodels/recipe_viewmodel.dart';
import 'add_recipe_page.dart';
import 'edit_recipe_page.dart';

class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key});

  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  late final RecipeViewModel _viewModel;

  static const Color bordeaux = Color(0xFF800020);
  static const Color cream = Color(0xFFFFF8F0);

  @override
  void initState() {
    super.initState();
    _viewModel = RecipeViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openAddRecipePage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddRecipePage(),
      ),
    );
  }

  void _openEditRecipePage(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditRecipePage(
          recipe: recipe,
        ),
      ),
    );
  }

  Future<void> _deleteRecipe(Recipe recipe) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer la recette'),
          content: Text(
            'Voulez-vous vraiment supprimer "${recipe.title}" ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Supprimer',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    final success = await _viewModel.deleteRecipe(recipe.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Recette supprimée avec succès !'
              : _viewModel.errorMessage ??
                  'Erreur lors de la suppression.',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  // Image de la recette depuis Cloudinary
  Widget _buildRecipeImage(Recipe recipe) {
    final imageUrl = recipe.imageUrl;

    if (imageUrl == null || imageUrl.trim().isEmpty) {
      return Container(
        width: 110,
        height: 110,
        decoration: BoxDecoration(
          color: const Color(0xFFF5E6EA),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.restaurant,
          color: bordeaux,
          size: 40,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        imageUrl,
        width: 110,
        height: 110,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }

          return Container(
            width: 110,
            height: 110,
            color: const Color(0xFFF5E6EA),
            child: const Center(
              child: CircularProgressIndicator(
                color: bordeaux,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 110,
            height: 110,
            color: const Color(0xFFF5E6EA),
            child: const Icon(
              Icons.broken_image_outlined,
              color: bordeaux,
              size: 40,
            ),
          );
        },
      ),
    );
  }

  // Carte d'une recette
  Widget _buildRecipeCard(Recipe recipe) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openEditRecipePage(recipe),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _buildRecipeImage(recipe),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      recipe.category,
                      style: const TextStyle(
                        color: bordeaux,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 15,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${recipe.preparationTime + recipe.cookingTime} min',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    Row(
                      children: [
                        const Icon(
                          Icons.people_outline,
                          size: 15,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${recipe.servings} personnes',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Column(
                children: [
                  IconButton(
                    tooltip: 'Modifier',
                    onPressed: () => _openEditRecipePage(recipe),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: bordeaux,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Supprimer',
                    onPressed: () => _deleteRecipe(recipe),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Message quand aucune recette n'existe
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.restaurant_menu,
              size: 85,
              color: bordeaux,
            ),

            const SizedBox(height: 18),

            const Text(
              'Aucune recette pour le moment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Ajoute tes recettes tunisiennes préférées '
              'et retrouve-les facilement !',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _openAddRecipePage,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter une recette'),
              style: ElevatedButton.styleFrom(
                backgroundColor: bordeaux,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,

      appBar: AppBar(
        title: const Text(
          'Mes recettes',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: bordeaux,
          ),
        ),
        backgroundColor: cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: bordeaux),
      ),

      body: StreamBuilder<List<Recipe>>(
        stream: _viewModel.recipesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: bordeaux,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Erreur lors du chargement des recettes.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {});
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            );
          }

          final recipes = snapshot.data ?? [];

          if (recipes.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              return _buildRecipeCard(recipes[index]);
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: bordeaux,
        foregroundColor: Colors.white,
        tooltip: 'Ajouter une recette',
        onPressed: _openAddRecipePage,
        child: const Icon(Icons.add),
      ),
    );
  }
}
