
import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../repositories/recipe_repository.dart';

class RecipeViewModel extends ChangeNotifier {
  final RecipeRepository _repository;

  RecipeViewModel({
    RecipeRepository? repository,
  }) : _repository = repository ?? RecipeRepository();

  bool isLoading = false;
  String? errorMessage;

  // Récupérer les recettes en temps réel
  Stream<List<Recipe>> get recipesStream {
    return _repository.getRecipes();
  }

  // Ajouter une recette
  Future<bool> addRecipe(Recipe recipe) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _repository.addRecipe(recipe);

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Modifier une recette
  Future<bool> updateRecipe(Recipe recipe) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _repository.updateRecipe(recipe);

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Supprimer une recette
  Future<bool> deleteRecipe(String id) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _repository.deleteRecipe(id);

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

