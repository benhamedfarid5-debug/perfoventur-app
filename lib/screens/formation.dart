import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';

/// Page d'une formation. Les vidéos (gratuites puis verrouillées)
/// et le paiement Google Play seront ajoutés aux étapes suivantes.
class EcranFormation extends StatelessWidget {
  final Formation formation;
  const EcranFormation({super.key, required this.formation});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(formation.categorieNom)),
      body: ListView(
        children: [
          Image.network(
            formation.image,
            height: 260,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox(height: 120, child: Icon(Icons.school, size: 60)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formation.titre, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Catégorie : ${formation.categorieNom}', style: TextStyle(color: Colors.grey.shade700)),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.play_circle_fill, color: Couleurs.accent, size: 36),
                      SizedBox(width: 12),
                      Expanded(child: Text('Les vidéos de cette formation arrivent à la prochaine étape.')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
