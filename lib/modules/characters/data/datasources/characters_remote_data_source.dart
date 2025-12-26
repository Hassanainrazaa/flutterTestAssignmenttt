import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/character_model.dart';

// Remote data source for fetching characters via REST API.
// Returns an empty list when the API responds with 404 (no more pages).
class CharactersRemoteDataSource {
  final http.Client _client;

  CharactersRemoteDataSource({http.Client? client}) : _client = client ?? http.Client();

  Future<List<CharacterModel>> fetchCharacters({required int page}) async {
    // Rick and Morty API pagination: /character?page=X
    final uri = Uri.parse('${AppConstants.baseUrl}/character?page=$page');
    AppLogger.d('Fetching characters page=$page', tag: 'CHAR_API');
    final response = await _client.get(uri);

    AppLogger.d('Response status=${response.statusCode}', tag: 'CHAR_API');

    if (response.statusCode == 404) {
      AppLogger.d('Reached end of pages (404).', tag: 'CHAR_API');
      return <CharacterModel>[];
    }

    if (response.statusCode != 200) {
      throw Exception('Failed to load characters');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid response');
    }

    final results = decoded['results'];
    if (results is! List) {
      return <CharacterModel>[];
    }

    return results
        .whereType<Map>()
        .map((e) => CharacterModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
