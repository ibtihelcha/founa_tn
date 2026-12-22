
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/recipe.dart';

class RecipeRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  RecipeRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _recipesCollection {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('recipes');
  }

  CollectionReference<Map<String, dynamic>> get _publicRecipesCollection {
    return _firestore.collection('public_recipes');
  }

  // Ajouter une recette personnelle et publique.
  Future<void> addRecipe(Recipe recipe) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté.');
    }

    final docRef = _recipesCollection.doc();
    final now = DateTime.now();

    final newRecipe = Recipe(
      id: docRef.id,
      title: recipe.title,
      description: recipe.description,
      category: recipe.category,
      authorId: user.uid,
      authorName: user.displayName ?? 'Utilisateur',
      ingredients: recipe.ingredients,
      steps: recipe.steps,
      preparationTime: recipe.preparationTime,
      cookingTime: recipe.cookingTime,
      servings: recipe.servings,
      imageUrl: recipe.imageUrl,
      createdAt: now,
      updatedAt: now,
    );

    final data = newRecipe.toMap();
    final batch = _firestore.batch();

    batch.set(docRef, data);
    batch.set(_publicRecipesCollection.doc(docRef.id), data);

    await batch.commit();
  }

  // Écouter les recettes personnelles en temps réel.
  Stream<List<Recipe>> getRecipes() {
    return _recipesCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Recipe.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Récupérer une recette personnelle.
  Future<Recipe?> getRecipeById(String id) async {
    final document = await _recipesCollection.doc(id).get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return Recipe.fromMap(document.id, document.data()!);
  }

  // Modifier une recette personnelle et sa publication.
  Future<void> updateRecipe(Recipe recipe) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté.');
    }

    final now = DateTime.now();

    final updatedRecipe = Recipe(
      id: recipe.id,
      title: recipe.title,
      description: recipe.description,
      category: recipe.category,
      authorId: user.uid,
      authorName: user.displayName ?? 'Utilisateur',
      ingredients: recipe.ingredients,
      steps: recipe.steps,
      preparationTime: recipe.preparationTime,
      cookingTime: recipe.cookingTime,
      servings: recipe.servings,
      imageUrl: recipe.imageUrl,
      createdAt: recipe.createdAt,
      updatedAt: now,
    );

    final data = updatedRecipe.toMap();
    final batch = _firestore.batch();

    batch.update(_recipesCollection.doc(recipe.id), data);

    batch.set(
      _publicRecipesCollection.doc(recipe.id),
      data,
      SetOptions(merge: true),
    );

    await batch.commit();
  }

  // Supprimer la recette personnelle et sa publication.
  Future<void> deleteRecipe(String id) async {
    final batch = _firestore.batch();

    batch.delete(_recipesCollection.doc(id));
    batch.delete(_publicRecipesCollection.doc(id));

    await batch.commit();
  }
}
