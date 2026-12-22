
import 'package:flutter/material.dart';

import '../../models/recipe.dart';
import '../../viewmodels/recipe_viewmodel.dart';

class EditRecipePage extends StatefulWidget {
  final Recipe recipe;

  const EditRecipePage({
    super.key,
    required this.recipe,
  });

  @override
  State<EditRecipePage> createState() => _EditRecipePageState();
}

class _EditRecipePageState extends State<EditRecipePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _ingredientsController;
  late final TextEditingController _stepsController;
  late final TextEditingController _preparationController;
  late final TextEditingController _cookingController;
  late final TextEditingController _servingsController;

  late String _selectedCategory;

  final RecipeViewModel _viewModel = RecipeViewModel();

  final List<String> _categories = [
    'Entrée',
    'Plat principal',
    'Dessert',
    'Boisson',
    'Salade',
    'Pâtisserie',
  ];

  @override
  void initState() {
    super.initState();

    final recipe = widget.recipe;

    _titleController = TextEditingController(text: recipe.title);
    _descriptionController =
        TextEditingController(text: recipe.description);
    _ingredientsController =
        TextEditingController(text: recipe.ingredients.join('\n'));
    _stepsController =
        TextEditingController(text: recipe.steps.join('\n'));
    _preparationController =
        TextEditingController(text: recipe.preparationTime.toString());
    _cookingController =
        TextEditingController(text: recipe.cookingTime.toString());
    _servingsController =
        TextEditingController(text: recipe.servings.toString());

    _selectedCategory = recipe.category;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    _preparationController.dispose();
    _cookingController.dispose();
    _servingsController.dispose();
    _viewModel.dispose();

    super.dispose();
  }

  Future<void> _updateRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    final oldRecipe = widget.recipe;

    final updatedRecipe = Recipe(
      id: oldRecipe.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      ingredients: _ingredientsController.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      steps: _stepsController.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      category: _selectedCategory,
      preparationTime: int.parse(_preparationController.text),
      cookingTime: int.parse(_cookingController.text),
      servings: int.parse(_servingsController.text),
      imageUrl: oldRecipe.imageUrl,
      createdAt: oldRecipe.createdAt,
      updatedAt: DateTime.now(),
    );

    final success = await _viewModel.updateRecipe(updatedRecipe);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recette modifiée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.errorMessage ?? 'Erreur lors de la modification.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF800020)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Ce champ est obligatoire';
          }

          if (keyboardType == TextInputType.number) {
            final number = int.tryParse(value.trim());

            if (number == null || number <= 0) {
              return 'Entrez un nombre valide supérieur à 0';
            }
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bordeaux = Color(0xFF800020);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text(
          'Modifier la recette',
          style: TextStyle(
            color: bordeaux,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFFFF8F0),
        elevation: 0,
        iconTheme: const IconThemeData(color: bordeaux),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Modifie ta recette préférée ✨',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: bordeaux,
              ),
            ),

            const SizedBox(height: 20),

            _buildTextField(
              controller: _titleController,
              label: 'Nom de la recette',
              icon: Icons.restaurant_menu,
            ),

            _buildTextField(
              controller: _descriptionController,
              label: 'Description',
              icon: Icons.description,
              maxLines: 3,
            ),

            DropdownButtonFormField<String>(
              value: _categories.contains(_selectedCategory)
                  ? _selectedCategory
                  : _categories.first,
              decoration: InputDecoration(
                labelText: 'Catégorie',
                prefixIcon: const Icon(
                  Icons.category,
                  color: bordeaux,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedCategory = value;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _ingredientsController,
              label: 'Ingrédients',
              icon: Icons.shopping_basket,
              maxLines: 5,
              hint: 'Un ingrédient par ligne',
            ),

            _buildTextField(
              controller: _stepsController,
              label: 'Étapes de préparation',
              icon: Icons.format_list_numbered,
              maxLines: 5,
              hint: 'Une étape par ligne',
            ),

            _buildTextField(
              controller: _preparationController,
              label: 'Temps de préparation (minutes)',
              icon: Icons.timer,
              keyboardType: TextInputType.number,
            ),

            _buildTextField(
              controller: _cookingController,
              label: 'Temps de cuisson (minutes)',
              icon: Icons.local_fire_department,
              keyboardType: TextInputType.number,
            ),

            _buildTextField(
              controller: _servingsController,
              label: 'Nombre de personnes',
              icon: Icons.people,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: _viewModel.isLoading
                    ? null
                    : _updateRecipe,
                style: ElevatedButton.styleFrom(
                  backgroundColor: bordeaux,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _viewModel.isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'Enregistrer les modifications',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
