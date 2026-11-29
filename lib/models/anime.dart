import 'package:flutter/foundation.dart';
class Anime {
  final String id;
  final String name;
  final String desc;
  final String image;

  final String rating;


  final String episodeCount;

  static const String placeholderImage =
      "https://placehold.co/200x280/png?text=No+Image";

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
    required this.episodeCount,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    final id = data["id"]?.toString() ?? "";
    final attributes = data["attributes"] as Map<String, dynamic>?;


    final canonicalTitle = attributes?["canonicalTitle"];
    final slug = attributes?["slug"];
    final name = (canonicalTitle is String && canonicalTitle.isNotEmpty)
        ? canonicalTitle
        : (slug is String && slug.isNotEmpty)
        ? slug
        : "Untitled";

    final description = attributes?["description"];
    final desc = (description is String && description.trim().isNotEmpty)
        ? description.trim()
        : "No description";

    // Poster image: the whole "posterImage" object can be null, and so can
    // any single size inside it.
    final posterImage = attributes?["posterImage"] as Map<String, dynamic>?;

    final large = posterImage?["large"];
    final small = posterImage?["small"];
    final original = posterImage?["original"];

    final image = (large is String && large.isNotEmpty)
        ? large
        : (small is String && small.isNotEmpty)
        ? small
        : (original is String && original.isNotEmpty)
        ? original
        : placeholderImage;

    debugPrint('Poster Image: ${attributes?["posterImage"]}');
    final averageRating = attributes?["averageRating"];
    final rating = (averageRating is String && averageRating.isNotEmpty)
        ? averageRating
        : "N/A";


    final episodeCount = attributes?["episodeCount"];
    final episodes =
    (episodeCount is int) ? "$episodeCount ep" : "N/A";

    return Anime(
      id: id,
      name: name,
      desc: desc,
      image: image,
      rating: rating,
      episodeCount: episodes,
    );
  }
}
