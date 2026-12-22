import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'recipe_details_page.dart';

class CommunityRecipeCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const CommunityRecipeCard({
    super.key,
    required this.data,
  });

  int _readInt(dynamic value, int defaultValue) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? defaultValue;
  }

  List<String> _readStringList(dynamic value) {
    if (value is! List) return [];

    return value
        .map((item) => item.toString())
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final String title = data['title']?.toString() ?? 'Sans titre';
    final String description =
        data['description']?.toString() ?? '';
    final String category =
        data['category']?.toString() ?? 'Autre';
    final String authorName =
        data['authorName']?.toString() ?? 'Utilisateur';

    final String? imageUrl =
        data['imageUrl']?.toString();

    final int preparationTime =
        _readInt(data['preparationTime'], 0);
    final int cookingTime =
        _readInt(data['cookingTime'], 0);
    final int servings =
        _readInt(data['servings'], 1);

    final List<String> ingredients =
        _readStringList(data['ingredients']);

    final List<String> steps =
        _readStringList(data['steps']);

    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl != null && imageUrl.isNotEmpty)
            Image.network(
              imageUrl,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;

                return Container(
                  height: 200,
                  color: Colors.grey.shade200,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primary,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return _buildImagePlaceholder();
              },
            )
          else
            _buildImagePlaceholder(),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor:
                          AppTheme.primary.withOpacity(0.12),
                      child: const Icon(
                        Icons.person,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Publié par $authorName',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.text,
                  ),
                ),

                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    category,
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                if (description.isNotEmpty)
                  Text(
                    description,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),

                const SizedBox(height: 14),

                Wrap(
                  spacing: 18,
                  runSpacing: 10,
                  children: [
                    _buildRecipeInfo(
                      Icons.access_time,
                      '${preparationTime + cookingTime} min',
                    ),
                    _buildRecipeInfo(
                      Icons.restaurant,
                      '$servings personne(s)',
                    ),
                    _buildRecipeInfo(
                      Icons.list_alt,
                      '${ingredients.length} ingrédients',
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return RecipeDetailsPage(
                              title: title,
                              description: description,
                              category: category,
                              authorName: authorName,
                              ingredients: ingredients,
                              steps: steps,
                              preparationTime: preparationTime,
                              cookingTime: cookingTime,
                              servings: servings,
                              imageUrl: imageUrl,
                            );
                          },
                        ),
                      );
                    },
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Voir la recette'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(
                        color: AppTheme.primary,
                      ),
                      padding: const EdgeInsets.all(13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 200,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.restaurant_menu,
        size: 65,
        color: AppTheme.primary,
      ),
    );
  }

  Widget _buildRecipeInfo(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 17,
          color: AppTheme.primary,
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}