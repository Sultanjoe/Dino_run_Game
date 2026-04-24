class Player {
  String name;
  int lives;
  int timeAlive;
  bool isAlive;
  bool isAdmin;

  Player({
    required this.name,
    this.lives = 3,
    this.timeAlive = 0,
    this.isAlive = true,
    this.isAdmin = false,
  });
}