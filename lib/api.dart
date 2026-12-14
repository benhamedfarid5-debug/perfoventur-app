import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

/// Lit les formations directement sur perfoventur.com.
class PerfoventurApi {
  static const base = 'https://perfoventur.com/wp-json/tutor/v1';

  List<Formation>? _cache;

  Future<Map<String, dynamic>> _page(int n) async {
    final r = await http
        .get(Uri.parse('$base/courses?paged=$n'))
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) {
      throw Exception('Erreur du serveur (${r.statusCode})');
    }
    return (jsonDecode(r.body) as Map<String, dynamic>)['data'] as Map<String, dynamic>;
  }

  /// Toutes les formations (toutes les pages), sans doublons.
  Future<List<Formation>> formations({bool rafraichir = false}) async {
    if (_cache != null && !rafraichir) return _cache!;
    final premiere = await _page(1);
    final totalPages = (premiere['total_page'] as num?)?.toInt() ?? 1;
    final pages = <Map<String, dynamic>>[premiere];
    if (totalPages > 1) {
      pages.addAll(await Future.wait([for (var i = 2; i <= totalPages; i++) _page(i)]));
    }
    final vus = <int>{};
    final liste = <Formation>[];
    for (final p in pages) {
      for (final f in (p['posts'] as List? ?? [])) {
        final formation = Formation.fromJson(f as Map<String, dynamic>);
        if (vus.add(formation.id)) liste.add(formation);
      }
    }
    liste.sort((a, b) => a.titre.compareTo(b.titre));
    _cache = liste;
    return liste;
  }
}
