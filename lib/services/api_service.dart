import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/game.dart';
import '../models/game_detail.dart';

class ApiService {
  static const String _baseUrl = 'https://www.freetogame.com/api';
  static const String _corsProxy = 'https://corsproxy.io/?';

  static String _url(String path) {
    final target = '$_baseUrl$path';
    return kIsWeb ? '$_corsProxy${Uri.encodeComponent(target)}' : target;
  }

  static Future<List<Game>> fetchGames() async {
    final response = await http.get(Uri.parse(_url('/games')));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Game.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Gagal memuat daftar game (${response.statusCode})');
  }

  static Future<GameDetail> fetchGameDetail(int id) async {
    final response = await http.get(Uri.parse(_url('/game?id=$id')));
    if (response.statusCode == 200) {
      return GameDetail.fromJson(json.decode(response.body));
    }
    throw Exception('Gagal memuat detail game (${response.statusCode})');
  }
}