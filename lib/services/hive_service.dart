import 'package:hive_flutter/hive_flutter.dart';
import '../models/game.dart';

class HiveService {
  static const String _boxName = 'library';

  static Box<String> get _box => Hive.box<String>(_boxName);

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(_boxName);
  }

  static List<Game> getLibrary() {
    return _box.values.map((s) => Game.fromJsonString(s)).toList();
  }

  static bool isInLibrary(int gameId) {
    return _box.containsKey(gameId.toString());
  }

  static Future<void> addGame(Game game) async {
    await _box.put(game.id.toString(), game.toJsonString());
  }

  static Future<void> removeGame(int gameId) async {
    await _box.delete(gameId.toString());
  }

  static int getCount() => _box.length;
}
