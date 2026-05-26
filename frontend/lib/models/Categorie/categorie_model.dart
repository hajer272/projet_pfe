class CategorieModel {
  final int id;
  final String nom;
  final String? imageUrl;
  final List<String> galerie;

  CategorieModel({
    required this.id,
    required this.nom,
    this.imageUrl,
    this.galerie = const [],
  });

  factory CategorieModel.fromJson(Map<String, dynamic> json) {
    try {
      // Détection du format (V4 vs V5)
      final bool isV4 = json.containsKey('attributes') && json['attributes'] != null;
      final dynamic data = isV4 ? json['attributes'] : json;
      final int id = json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0;

      String? url;
      // Lecture de l'image principale
      // Note: On utilise le champ Strapi 'image' qui est mappé sur 'imageUrl'
      if (data['image'] != null) {
        final img = data['image'];
        if (isV4 && img['data'] != null) {
          url = img['data']['attributes']['url'];
        } else if (img is Map) {
          url = img['url'];
        }
      }

      // Lecture de la galerie
      List<String> galleryUrls = [];
      if (data['galerie'] != null) {
        final dynamic gall = isV4 ? data['galerie']['data'] : data['galerie'];
        if (gall is List) {
          for (var item in gall) {
            if (isV4 && item['attributes'] != null) {
              galleryUrls.add(item['attributes']['url'] as String);
            } else if (item is Map && item['url'] != null) {
              galleryUrls.add(item['url'] as String);
            }
          }
        }
      }

      return CategorieModel(
        id: id,
        nom: data['nom'] ?? 'Sans Nom',
        imageUrl: url,
        galerie: galleryUrls,
      );
    } catch (e) {
      print("Erreur de parsing CategorieModel: $e");
      return CategorieModel(id: 0, nom: "Erreur Format");
    }
  }
}
