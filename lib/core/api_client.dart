import 'package:animeproject/core/end_points.dart';
import 'package:dio/dio.dart';

class ApiClient{
  ApiClient._internal();

  static final ApiClient instance = ApiClient._internal();
  final Dio dio=Dio(
    BaseOptions(
      baseUrl:EndPoints.baseUrl,

      // How long to wait while opening the connection to the server.
      connectTimeout: const Duration(seconds: 10),

      // How long to wait for the server to send the response back.
      receiveTimeout: const Duration(seconds: 15),

      // How long to wait while uploading the request body (useful for POST/PUT).
      sendTimeout: const Duration(seconds: 10),

      // Headers sent with every request. Kitsu uses the JSON:API format.
    ),
  );

}