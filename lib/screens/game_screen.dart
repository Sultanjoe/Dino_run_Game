import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../game/game_logic.dart';
import '../models/player.dart';
import 'finish_screen.dart';

class GameScreen extends StatefulWidget {
  final List<Player> players;

  const GameScreen({super.key, required this.players});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<Player> players;

  double dinoY = 0;
  double velocity = 0;
  bool isJumping = false;

  double obstacleX = 1;
  bool isBird = false;

  int lives = 3;
  final double groundHeight = 40;
  bool isSpectating = false;
  Color flashColor = Colors.transparent;

  final game = GameLogic();
  final Random rand = Random();

  late Timer gameLoop;
  late Timer timerSeconds;

  @override
  void initState() {
    super.initState();

    players = widget.players;

    // ⏱️ TIMER MULTIPLAYER
    timerSeconds = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        for (var p in players) {
          if (p.isAlive) {
            p.timeAlive++;
          }
        }
      });
    });

    // 🎮 GAME LOOP
    gameLoop = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      setState(() {
        velocity -= 0.8;
        dinoY += velocity;

        if (dinoY < 0) {
          dinoY = 0;
          velocity = 0;
          isJumping = false;
        }

        if (dinoY > 100) {
          dinoY = 100;
        }

        obstacleX -= game.obstacleSpeed;

        if (obstacleX < -0.2) {
          obstacleX = 1;
          isBird = rand.nextBool();
        }

        game.updateSpeed(players[0].timeAlive);

        if (isColliding()) {
          lives--;
          players[0].lives = lives;
          obstacleX = 1;

          flashColor = Colors.red;

          Future.delayed(const Duration(milliseconds: 120), () {
            if (mounted) {
              setState(() => flashColor = Colors.transparent);
            }
          });

          if (lives <= 0) {
            isSpectating = true;
            players[0].isAlive = false;
          }
        }

        if (players.every((p) => !p.isAlive)) {
          gameLoop.cancel();
          timerSeconds.cancel();
          goToFinish();
        }
      });
    });
  }

  bool isColliding() {
    double dinoLeft = 40;
    double dinoRight = 80;

    double gameWidth = MediaQuery.of(context).size.width * 0.9;

    double obstacleLeft = gameWidth * obstacleX;
    double obstacleRight = obstacleLeft + 40;

    bool horizontal = dinoRight > obstacleLeft && dinoLeft < obstacleRight;

    if (!horizontal) return false;

    if (!isBird) {
      return dinoY <= 5;
    }

    return dinoY > 40;
  }

  void jump() {
    if (!isJumping && !isSpectating) {
      velocity = 12;
      isJumping = true;
    }
  }

  void goToFinish() {
    players.sort((a, b) => b.timeAlive.compareTo(a.timeAlive));

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => FinishScreen(players: players)),
    );
  }

  @override
  void dispose() {
    gameLoop.cancel();
    timerSeconds.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double gameWidth = MediaQuery.of(context).size.width * 0.9;

    return Scaffold(
      body: GestureDetector(
        onTap: jump,
        child: Stack(
          children: [
            // 🌄 BACKGROUND
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF87CEEB), Color(0xFFE0F7FA)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // 🔙 BACK BUTTON (MINIMAL)
            Positioned(
              top: 40,
              left: 20,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
            ),

            // 🏆 LEADERBOARD (UPGRADE)
            Positioned(
              top: 40,
              right: 20,
              child: Container(
                width: 150,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: players.map((p) {
                    bool isYou = p == players[0];

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        "${p.name} ${p.timeAlive}s",
                        style: TextStyle(
                          color: isYou ? Colors.amber : Colors.white,
                          fontWeight: isYou
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // 🎮 GAME AREA
            Center(
              child: Container(
                width: gameWidth,
                height: 220,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.black, width: 2),
                ),
                child: Stack(
                  children: [
                    // ❤️ LIVES + LABEL
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Row(
                        children: [
                          const Icon(Icons.favorite, color: Colors.red),
                          const SizedBox(width: 5),
                          Text(
                            "$lives",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),

                    // ⏱️ TIMER
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Text(
                        "${players[0].timeAlive}s",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),

                    // 🌄 GROUND
                    Positioned(
                      bottom: 40,
                      left: 0,
                      right: 0,
                      child: Container(height: 4, color: Colors.black),
                    ),

                    // 🦖 DINO (LEBIH BESAR)
                    Positioned(
                      bottom: 40 + dinoY,
                      left: 40,
                      child: const Icon(Icons.pets, size: 40),
                    ),

                    // 🌵 OBSTACLE
                    Positioned(
                      bottom: isBird
                          ? groundHeight +
                                50 // burung tetap di atas
                          : groundHeight - 8, // 👈 TURUNIN DIKIT BIAR NEMPEL
                      left: gameWidth * obstacleX,
                      child: Icon(isBird ? Icons.air : Icons.terrain, size: 40),
                    ),
                  ],
                ),
              ),
            ),

            // 👀 SPECTATE OVERLAY
            if (isSpectating)
              Container(
                color: Colors.black.withValues(alpha: 0.6),
                child: const Center(
                  child: Text(
                    "👀 SPECTATING",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            // 🔥 HIT EFFECT
            IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                color: flashColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
