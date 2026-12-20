
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/theme/app_theme.dart';
import '../../services/auth_service.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _logout(BuildContext context) async {
    try {
      await AuthService().logout();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de la déconnexion.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = AuthService().currentUser;

    final String userName =
        user?.displayName?.isNotEmpty == true
            ? user!.displayName!
            : 'Utilisateur';

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,

        title: const Text(
          'Founa TN',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),

        actions: [
          IconButton(
            tooltip: 'Profil',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Le profil sera disponible prochainement.'),
                ),
              );
            },
            icon: const Icon(
              Icons.person_outline,
              color: AppTheme.primary,
            ),
          ),

          IconButton(
            tooltip: 'Déconnexion',
            onPressed: () => _logout(context),
            icon: const Icon(
              Icons.logout,
              color: AppTheme.primary,
            ),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // Bienvenue
            Text(
              'Ahlan bik, $userName ! 👋',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppTheme.text,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Découvrez le plaisir de cuisiner tunisien.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 25),

            // Bannière principale
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),

              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),

              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Icon(
                    Icons.restaurant_menu,
                    color: Colors.white,
                    size: 35,
                  ),

                  SizedBox(height: 15),

                  Text(
                    'Votre cuisine, votre inspiration !',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    'Planifiez vos repas et découvrez de nouvelles recettes tunisiennes.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Fonctionnalités
            const Text(
              'Que souhaitez-vous faire ?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.text,
              ),
            ),

            const SizedBox(height: 15),

            _buildFeature(
              Icons.restaurant_menu,
              'Découvrir les recettes',
              'Explorez les spécialités tunisiennes.',
              context,
            ),

            _buildFeature(
              Icons.calendar_month,
              'Planifier mes repas',
              'Organisez vos menus de la semaine.',
              context,
            ),

            _buildFeature(
              Icons.shopping_cart_outlined,
              'Ma liste de courses',
              'Préparez vos achats facilement.',
              context,
            ),

            _buildFeature(
              Icons.smart_toy_outlined,
              'Assistant culinaire IA',
              'Posez vos questions à notre assistant.',
              context,
            ),

            const SizedBox(height: 20),

            // Signature
            const Center(
              child: Text(
                'Founa TN — La cuisine tunisienne, autrement ❤️',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Carte de fonctionnalité
  Widget _buildFeature(
    IconData icon,
    String title,
    String subtitle,
    BuildContext context,
  ) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),

      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),

        leading: CircleAvatar(
          backgroundColor: AppTheme.primary.withOpacity(0.12),
          child: Icon(
            icon,
            color: AppTheme.primary,
          ),
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.text,
          ),
        ),

        subtitle: Text(subtitle),

        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: AppTheme.primary,
        ),

        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$title : bientôt disponible !'),
            ),
          );
        },
      ),
    );
  }
}
