import 'package:flutter_test/flutter_test.dart';
import 'package:gomoku_ai/logic/ai_engine.dart';
import 'package:gomoku_ai/models/board.dart';

void main() {
  test('AI prefers extending open-three to creating open-four over blocking opponent', () {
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

    final engine = AIEngine(aiPlayer: ai, humanPlayer: human);
    final move = engine.getBestMove(board, timeLimit: 1.0);

    final preferredPositions = {
      '${4},${3}', // extend left
      '${4},${7}', // extend right
    };

    final chosen = '${move.row},${move.col}';
    expect(preferredPositions.contains(chosen), isTrue,
        reason: 'AI should prioritize extending its own open-three to create open-four');
  });
}

