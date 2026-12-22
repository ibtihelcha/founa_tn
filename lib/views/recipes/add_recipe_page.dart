
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/recipe.dart';
import '../../viewmodels/recipe_viewmodel.dart';
import '../../services/cloudinary_service.dart';

class AddRecipePage extends StatefulWidget {
  const AddRecipePage({super.key});

  @override
  State<AddRecipePage> createState() => _AddRecipePageState();
}

class _AddRecipePageState extends State<AddRecipePage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();
  final _preparationController = TextEditingController();
  final _cookingController = TextEditingController();
  final _servingsController = TextEditingController(text: '4');

  final RecipeViewModel _viewModel = RecipeViewModel();
  final ImagePicker _imagePicker = ImagePicker();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  XFile? _selectedImage;
  Uint8List? _imageBytes;

  bool _isSaving = false;

  String _selectedCategory = 'Plat principal';

  final List<String> _categories = [
    'Entrée',
    'Plat principal',
    'Dessert',
    'Boisson',
    'Salade',
    'Pâtisserie',
  ];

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

  // Sélectionner une image
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _selectedImage = image;
        _imageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible de sélectionner l’image : $e'),
        ),
      );
    }
  }

  // Supprimer l'image sélectionnée
  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _imageBytes = null;
    });
  }

  // Enregistrer la recette
  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      String? imageUrl;

      // Upload de l'image vers Cloudinary
      if (_selectedImage != null) {
        imageUrl = await _cloudinaryService.uploadImage(
          _selectedImage!,
        );
      }

      final now = DateTime.now();

      final recipe = Recipe(
        id: '',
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
        imageUrl: imageUrl,
        createdAt: now,
        updatedAt: now,
      );

      final success = await _viewModel.addRecipe(recipe);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Recette ajoutée avec succès !'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      } else {
        throw Exception(
          _viewModel.errorMessage ?? 'Erreur lors de l’enregistrement.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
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
          prefixIcon: Icon(
            icon,
            color: const Color(0xFF800020),
          ),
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

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Photo de la recette',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF800020),
          ),
        ),

        const SizedBox(height: 12),

        if (_imageBytes != null)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  _imageBytes!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                  onPressed: _removeImage,
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                ),
              ),
            ],
          )
        else
          InkWell(
            onTap: _isSaving ? null : _pickImage,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF800020).withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    size: 45,
                    color: Color(0xFF800020),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Ajouter une photo',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF800020),
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Choisissez une image depuis votre galerie',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const bordeaux = Color(0xFF800020);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),

      appBar: AppBar(
        title: const Text(
          'Ajouter une recette',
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
              'Partage tes recettes préférées ! 🍲',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: bordeaux,
              ),
            ),

            const SizedBox(height: 20),

            _buildImagePicker(),

            const SizedBox(height: 15),

            _buildTextField(
              controller: _titleController,
              label: 'Nom de la recette',
              icon: Icons.restaurant_menu,
              hint: 'Ex : Couscous tunisien',
            ),

            _buildTextField(
              controller: _descriptionController,
              label: 'Description',
              icon: Icons.description,
              maxLines: 3,
            ),

            DropdownButtonFormField<String>(
              value: _selectedCategory,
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
              onChanged: _isSaving
                  ? null
                  : (value) {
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
                onPressed: _isSaving ? null : _saveRecipe,
                style: ElevatedButton.styleFrom(
                  backgroundColor: bordeaux,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSaving
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('Enregistrement...'),
                        ],
                      )
                    : const Text(
                        'Enregistrer la recette',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
