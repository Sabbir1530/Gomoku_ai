import '../models/board.dart';
import 'ai_engine.dart';

enum GameMode { humanVsHuman, humanVsAi }

class GameController {
  Board board;
  Player currentPlayer;
  GameMode mode;
  AIEngine? ai;

  GameController({required this.mode})
      : board = Board(),
        currentPlayer = Player.black {
    if (mode == GameMode.humanVsAi) {
      ai = AIEngine(aiPlayer: Player.white, humanPlayer: Player.black);
    }
  }

  bool makeMove(int row, int col) {
    if (!board.isEmpty(row, col)) return false;

    board.place(row, col, currentPlayer);
    final won = checkWinner(row, col);
    if (!won) switchTurn();
    return won;
  }

  bool applyAIMove(int row, int col) {
    if (!board.isEmpty(row, col)) return false;
    board.place(row, col, ai!.aiPlayer);
    final won = checkWinner(row, col);
    if (!won) currentPlayer = Player.black; // back to human
    return won;
  }

  void switchTurn() {
    currentPlayer = (currentPlayer == Player.black) ? Player.white : Player.black;
  }

  bool checkWinner(int row, int col) {
    final Player p = board.cells[row][col];
    List<List<int>> directions = [
      [1, 0], [0, 1], [1, 1], [1, -1]
    ];

    for (var dir in directions) {
      int count = 1;
      int r = row + dir[0], c = col + dir[1];
      while (r >= 0 && r < board.size && c >= 0 && c < board.size && board.cells[r][c] == p) {
        count++;
        r += dir[0];
        c += dir[1];
      }

      r = row - dir[0];
      c = col - dir[1];
      while (r >= 0 && r < board.size && c >= 0 && c < board.size && board.cells[r][c] == p) {
        count++;
        r -= dir[0];
        c -= dir[1];
      }

      if (count >= 5) return true;
    }
    return false;
  }

  List<List<int>> serializeBoard() {
    final res = List.generate(board.size, (_) => List.filled(board.size, 0));
    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        final val = board.cells[r][c];
        res[r][c] = (val == Player.none) ? 0 : (val == Player.black ? 1 : 2);
      }
    }
    return res;
  }
}
