import 'dart:io';
import '../lib/models/board.dart';
import '../lib/logic/ai_engine.dart';

void main() {
  final board = Board(size: 10);
  final ai = Player.black;
  final human = Player.white;

  // AI open-three horizontally at row 4: positions (4,4),(4,5),(4,6)
  board.setCell(4, 4, ai);
  board.setCell(4, 5, ai);
  board.setCell(4, 6, ai);

  // Opponent open-three vertically at col 2: positions (2,2),(3,2),(4,2)
  board.setCell(2, 2, human);
  board.setCell(3, 2, human);
  board.setCell(4, 2, human);

  final engine = AIEngine(aiPlayer: ai, humanPlayer: human, maxDepth: 3);
  final move = engine.getBestMove(board, timeLimit: 0.5);

  print('AI selected move: (${move.row}, ${move.col})');

  final preferredSet = {
    '${4},${3}', // extend left
    '${4},${7}', // extend right
  };

  final chosen = '${move.row},${move.col}';
  if (!preferredSet.contains(chosen)) {
    print('Test FAILED: AI did not prioritize extending its open-three.');
    exit(1);
  }
  print('Test PASSED: AI prioritized extending its open-three.');
  exit(0);
}

