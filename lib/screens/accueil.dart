import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import 'formation.dart';

class EcranAccueil extends StatefulWidget {
  const EcranAccueil({super.key});

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil> {
  late Future<List<Formation>> _chargement;
  String _categorie = 'toutes';
  String _recherche = '';

  @override
  void initState() {
    super.initState();
    _chargement = api.formations();
  }

  void _recharger() {
    setState(() => _chargement = api.formations(rafraichir: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PERFOVENTUR', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
      ),
      body: FutureBuilder<List<Formation>>(
        future: _chargement,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _Erreur(onReessayer: _recharger);
          }
          final toutes = snap.data!;
          final categories = <String, String>{};
          for (final f in toutes) {
            categories[f.categorieSlug] = f.categorieNom;
          }
          final filtrees = toutes.where((f) {
            final okCat = _categorie == 'toutes' || f.categorieSlug == _categorie;
            final okTexte = _recherche.isEmpty || f.titre.toLowerCase().contains(_recherche.toLowerCase());
            return okCat && okTexte;
          }).toList();

          return RefreshIndicator(
            onRefresh: () async => _recharger(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _Bandeau(total: toutes.length)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Rechercher une formation…',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      onChanged: (v) => setState(() => _recherche = v),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        _Puce(texte: 'Toutes', actif: _categorie == 'toutes', onTap: () => setState(() => _categorie = 'toutes')),
                        for (final e in categories.entries)
                          _Puce(texte: e.value, actif: _categorie == e.key, onTap: () => setState(() => _categorie = e.key)),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => _CarteFormation(formation: filtrees[i]),
                      childCount: filtrees.length,
                    ),
                  ),
                ),
                if (filtrees.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(padding: EdgeInsets.all(32), child: Center(child: Text('Aucune formation trouvée'))),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Bandeau extends StatelessWidget {
  final int total;
  const _Bandeau({required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      color: Couleurs.principal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('N°1 en Algérie', style: TextStyle(color: Couleurs.accent, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('Formez-vous. Évoluez.\nPrenez une longueur d\'avance.',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.25)),
          const SizedBox(height: 10),
          Text('$total formations • 100 % en ligne • Attestation à la fin',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
        ],
      ),
    );
  }
}

class _Puce extends StatelessWidget {
  final String texte;
  final bool actif;
  final VoidCallback onTap;
  const _Puce({required this.texte, required this.actif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: ChoiceChip(
        label: Text(texte),
        selected: actif,
        onSelected: (_) => onTap(),
        selectedColor: Couleurs.accent,
        labelStyle: TextStyle(color: actif ? Colors.white : Couleurs.principal, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _CarteFormation extends StatelessWidget {
  final Formation formation;
  const _CarteFormation({required this.formation});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EcranFormation(formation: formation)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Image.network(
                formation.image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Couleurs.principal.withValues(alpha: 0.1),
                  child: const Icon(Icons.school, size: 40, color: Couleurs.principal),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                formation.titre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Text(
                formation.gratuite ? 'Gratuit' : formation.categorieNom,
                style: TextStyle(
                  color: formation.gratuite ? Colors.green.shade700 : Colors.grey.shade600,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Erreur extends StatelessWidget {
  final VoidCallback onReessayer;
  const _Erreur({required this.onReessayer});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('Pas de connexion internet.\nVérifiez votre réseau.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onReessayer, child: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}
