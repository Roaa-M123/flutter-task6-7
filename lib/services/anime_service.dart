import 'package:animeproject/core/api_client.dart';
import 'package:animeproject/core/end_points.dart';
import 'package:dio/dio.dart';

import '../core/api_exception.dart';
import '../models/anime.dart';

class AnimePage {
  final List<Anime> animes;
  final bool hasNext;
  final int count;

  const AnimePage({
    required this.animes,
    required this.hasNext,
    required this.count,
  });
}

class AnimeService {
  final Dio _dio = ApiClient.instance.dio;

  static const _fields =
      "canonicalTitle,slug,description,averageRating,posterImage,episodeCount";

  static const int maxPageSize = 20;

  Future<AnimePage> getAnime({
    int offset = 0,
    int limit = maxPageSize,
    String? searchText,
  }) async {
    try {
      final Map<String, dynamic> query = {
        "page[limit]": limit,
        "page[offset]": offset,
        "fields[anime]": _fields,
      };


      if (searchText != null && searchText.isNotEmpty) {
        query["filter[text]"] = searchText;
      }

      final Response response = await _dio.get(
        EndPoints.anime,
        queryParameters: query,
      );
      return _parsePage(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (_) {
      throw const ApiException("Failed to read data from the server.");
    }
  }


  Future<List<Anime>> getAnimeByIds(List<String> ids) async {
    if (ids.isEmpty) return [];

    final results = <Anime>[];
    for (var i = 0; i < ids.length; i += maxPageSize) {
      final chunk = ids.sublist(
        i,
        i + maxPageSize > ids.length ? ids.length : i + maxPageSize,
      );

      final Map<String, dynamic> query = {
        "filter[id]": chunk.join(","),
        "fields[anime]": _fields,
        "page[limit]": maxPageSize,
      };

      try {
        final response = await _dio.get(
          EndPoints.anime,
          queryParameters: query,
        );
        final data = response.data["data"] as List;
        results.addAll(_parseList(data));
      } on DioException catch (e) {
        throw ApiException.fromDioException(e);
      } catch (_) {
        throw const ApiException("Failed to read data from the server.");
      }
    }
    return results;
  }

  AnimePage _parsePage(Map<String, dynamic> body) {
    final data = body["data"] as List? ?? const [];
    final animes = _parseList(data);

    final links = body['links'] as Map<String, dynamic>?;
    final hasNext = links != null && links["next"] != null;

    final meta = body["meta"] as Map<String, dynamic>?;
    final count = (meta?["count"] as int?) ?? animes.length;

    return AnimePage(animes: animes, hasNext: hasNext, count: count);
  }

  List<Anime> _parseList(List data) {
    final animes = <Anime>[];
    for (final item in data) {
      try {
        animes.add(Anime.fromJson(item as Map<String, dynamic>));
      } catch (_) {

      }
    }
    return animes;
  }
}
