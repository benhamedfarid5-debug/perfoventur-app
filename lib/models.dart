/// Une formation telle que renvoyée par le site (Tutor LMS).
class Formation {
  final int id;
  final String titre;
  final String slug;
  final String image;
  final int prix;
  final String categorieSlug;
  final String categorieNom;

  Formation({
    required this.id,
    required this.titre,
    required this.slug,
    required this.image,
    required this.prix,
    required this.categorieSlug,
    required this.categorieNom,
  });

  bool get gratuite => prix == 0;

  factory Formation.fromJson(Map<String, dynamic> j) {
    final cats = (j['course_category'] as List?) ?? [];
    final cat = cats.isNotEmpty ? cats.first as Map<String, dynamic> : null;
    final slug = (cat?['slug'] ?? 'autres').toString();
    return Formation(
      id: j['ID'] as int,
      titre: (j['post_title'] ?? '').toString(),
      slug: (j['post_name'] ?? '').toString(),
      image: (j['thumbnail_url'] ?? '').toString(),
      prix: int.tryParse('${j['price'] ?? 0}') ?? 0,
      categorieSlug: slug,
      categorieNom: Categories.nomComplet(slug, (cat?['name'] ?? 'Autres').toString()),
    );
  }
}

/// Noms complets des catégories (le site coupe certains noms).
class Categories {
  static const _noms = {
    'bureautique': 'Bureautique',
    'cao-dao': 'CAO / DAO',
    'comptabilite': 'Comptabilité',
    'developpeme': 'Développement',
    'infographie': 'Infographie',
    'langues': 'Langues',
    'management': 'Management',
    'montage-vide': 'Montage vidéo',
    'productivite': 'Productivité',
    'reconversio': 'Reconversion',
    'securite': 'Sécurité',
    'soft-skills': 'Soft skills',
    'vente-mar': 'Vente / Marketing',
  };

  static String nomComplet(String slug, String parDefaut) => _noms[slug] ?? parDefaut;
}
