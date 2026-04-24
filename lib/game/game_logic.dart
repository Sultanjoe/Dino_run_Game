class GameLogic {
  double obstacleSpeed = 0.008;

  final double maxSpeed = 0.02;

  void updateSpeed(int timeAlive) {
    // naik tiap 5 detik
    double newSpeed = 0.008 + (timeAlive ~/ 5) * 0.0015;

    if (newSpeed > maxSpeed) {
      obstacleSpeed = maxSpeed;
    } else {
      obstacleSpeed = newSpeed;
    }
  }
}