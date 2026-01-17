import 'package:flutter/material.dart';
import 'game_screen.dart';
import '../logic/game_controller.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gomoku', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Gomoku',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Five in a Row',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 20),

                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 8,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: const Icon(Icons.person),
                            label: const Text('Human vs Human'),
                            onPressed: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const GameScreen(mode: GameMode.humanVsHuman)));
                            },
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              backgroundColor: Colors.white24,
                            ),
                            icon: const Icon(Icons.smart_toy),
                            label: const Text('Human vs AI'),
                            onPressed: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const GameScreen(mode: GameMode.humanVsAi)));
                            },
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacementNamed(context, '/splash');
                            },
                            child: const Text('Show Splash', style: TextStyle(decoration: TextDecoration.underline)),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Card(
                    color: Colors.white.withOpacity(0.92),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 6,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Rules of Gomoku',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          const Text(
                            '• Players alternate placing a stone of their color (Black plays first).',
                            style: TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '• The goal is to get five stones in a row horizontally, vertically, or diagonally.',
                            style: TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '• Overlines (more than five in a row) are usually counted as a win in standard Gomoku.',
                            style: TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '• No stone is moved once placed. If a player gets five in a row, they win immediately.',
                            style: TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 10),
                          const Text('Tips:', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          const Text('• Control the center and create multiple threats.', style: TextStyle(fontSize: 14)),
                          const SizedBox(height: 4),
                          const Text('• Block opponent lines and watch for forks.', style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text('Good luck Sabbir!', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
