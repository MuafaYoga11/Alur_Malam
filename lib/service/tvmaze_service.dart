import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/film.dart';

class TvMazeService {
  const TvMazeService();
  Future<List<Film>> getShows({http.Client? client}) async {
    final connection = client ?? http.Client();
    try {
      final response = await connection
          .get(Uri.https('api.tvmaze.com', '/shows'))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! List) throw const FormatException('Data serial tidak valid');
      return data
          .take(5)
          .map((item) => Film.fromJson(item as Map<String, dynamic>))
          .toList();
    } finally {
      if (client == null) connection.close();
    }
  }
}
