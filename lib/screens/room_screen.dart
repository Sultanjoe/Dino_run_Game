import '../models/player.dart';

class RoomState {
  static String roomCode = "QWERTY";
  static bool isAdmin = false;

  static List<Player> players = [];

  static void createRoom(String name) {
    players = [];
    players.add(Player(name: name, isAdmin: true));
    isAdmin = true;
  }

  static void joinRoom(String name) {
    if (players.length < 4) {
      players.add(Player(name: name));
    }
  }
}