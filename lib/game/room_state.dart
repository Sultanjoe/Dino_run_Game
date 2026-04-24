import '../models/player.dart';

class RoomState {
  static String roomCode = "";
  static List<Player> players = [];
  static bool isAdmin = false;

  static void createRoom(String username) {
    roomCode = "ABC123"; // sementara
    players = [
      Player(name: username, isAdmin: true),
    ];
    isAdmin = true;
  }

  static void joinRoom(String username) {
    if (players.length < 4) {
      players.add(Player(name: username));
    }
    isAdmin = false;
  }
}