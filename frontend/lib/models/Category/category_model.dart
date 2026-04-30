class CategoryModel {
  final int id;
  final String name;
  final String? imageUrl;
  final List<String> gallery;

  CategoryModel({
    required this.id,
    required this.name,
    this.imageUrl,
    this.gallery = const [],
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    try {
      // Détection du format (V4 vs V5)
      final bool isV4 = json.containsKey('attributes') && json['attributes'] != null;
      final dynamic data = isV4 ? json['attributes'] : json;
      final int id = json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0;

      String? url;
      // Lecture de l'image principale
      if (data['imageUrl'] != null) {
        final img = data['imageUrl'];
        if (isV4 && img['data'] != null) {
          url = img['data']['attributes']['url'];
        } else if (img is Map) {
          url = img['url'];
        }
      }

      // Lecture de la galerie
      List<String> galleryUrls = [];
      if (data['gallery'] != null) {
        final dynamic gall = isV4 ? data['gallery']['data'] : data['gallery'];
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

      return CategoryModel(
        id: id,
        name: data['name'] ?? 'Sans Nom',
        imageUrl: url,
        gallery: galleryUrls,
      );
    } catch (e) {
      print("❌ Erreur de parsing CategoryModel: $e");
      return CategoryModel(id: 0, name: "Erreur Format");
    }
  }
}
