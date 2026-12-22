
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

import '../../core/theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/cloudinary_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _nameController =
      TextEditingController();

  final ImagePicker _picker = ImagePicker();

  XFile? _selectedImage;
  Uint8List? _imageBytes;

  String? _photoUrl;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    _nameController.text = user?.displayName ?? '';
    _photoUrl = user?.photoURL;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Sélectionner une photo depuis la galerie.
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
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
          content: Text('Erreur lors du choix de la photo : $e'),
        ),
      );
    }
  }

  // Enregistrer le nom et la photo dans Firebase.
  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir votre nom.'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      String? newPhotoUrl = _photoUrl;

      // Si une nouvelle photo est sélectionnée,
      // on l'envoie d'abord vers Cloudinary.
      if (_selectedImage != null) {
        newPhotoUrl = await CloudinaryService().uploadImage(
          _selectedImage!,
        );
      }

      // Mise à jour du nom dans Firebase Authentication.
      await user.updateDisplayName(name);

      // Mise à jour de la photo si nécessaire.
      if (_selectedImage != null && newPhotoUrl != null) {
        await user.updatePhotoURL(newPhotoUrl);
      }

      // Recharger les informations utilisateur.
      await user.reload();

      final updatedUser = FirebaseAuth.instance.currentUser;

      if (!mounted) return;

      setState(() {
        _photoUrl = updatedUser?.photoURL ?? newPhotoUrl;
        _nameController.text = updatedUser?.displayName ?? name;
        _selectedImage = null;
        _imageBytes = null;
        _isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil modifié avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la modification : $e'),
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

  // Annuler les modifications.
  void _cancelEditing() {
    final user = FirebaseAuth.instance.currentUser;

    setState(() {
      _nameController.text = user?.displayName ?? '';
      _photoUrl = user?.photoURL;
      _selectedImage = null;
      _imageBytes = null;
      _isEditing = false;
    });
  }

  // Déconnexion.
  Future<void> _logout() async {
    try {
      await AuthService().logout();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de la déconnexion.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final String userName =
        user?.displayName != null &&
                user!.displayName!.isNotEmpty
            ? user.displayName!
            : 'Utilisateur';

    ImageProvider? profileImage;

    if (_imageBytes != null) {
      profileImage = MemoryImage(_imageBytes!);
    } else if (_photoUrl != null && _photoUrl!.isNotEmpty) {
      profileImage = NetworkImage(_photoUrl!);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // Photo de profil.
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor:
                    AppTheme.primary.withOpacity(0.12),
                backgroundImage: profileImage,
                child: profileImage == null
                    ? const Icon(
                        Icons.person,
                        size: 65,
                        color: AppTheme.primary,
                      )
                    : null,
              ),

              if (_isEditing)
                InkWell(
                  onTap: _isSaving ? null : _pickImage,
                  borderRadius: BorderRadius.circular(25),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),

          if (_isEditing)
            TextButton.icon(
              onPressed: _isSaving ? null : _pickImage,
              icon: const Icon(Icons.photo_library),
              label: const Text('Changer la photo'),
            ),

          const SizedBox(height: 15),

          // Nom.
          if (_isEditing)
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Nom complet',
                prefixIcon: const Icon(
                  Icons.person_outline,
                  color: AppTheme.primary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: AppTheme.primary,
                    width: 2,
                  ),
                ),
              ),
            )
          else
            Text(
              userName,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppTheme.text,
              ),
            ),

          const SizedBox(height: 8),

          Text(
            user?.email ?? '',
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 30),

          // Informations du compte.
          Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(
                Icons.email_outlined,
                color: AppTheme.primary,
              ),
              title: const Text('Mon adresse email'),
              subtitle: Text(user?.email ?? ''),
            ),
          ),

          const SizedBox(height: 15),

          // Boutons de modification.
          if (!_isEditing)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _isEditing = true;
                  });
                },
                icon: const Icon(Icons.edit),
                label: const Text('Modifier mon profil'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            )
          else ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveProfile,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _isSaving
                      ? 'Enregistrement...'
                      : 'Enregistrer les modifications',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _isSaving ? null : _cancelEditing,
                child: const Text('Annuler'),
              ),
            ),
          ],

          const SizedBox(height: 25),

          // Déconnexion.
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isSaving ? null : _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Déconnexion'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                padding: const EdgeInsets.all(14),
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Founa TN — La cuisine tunisienne, autrement ❤️',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
