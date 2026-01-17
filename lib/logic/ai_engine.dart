import 'dart:math';
import '../models/board.dart';
import 'evaluator.dart';
import '../constants.dart';

class Move {
  int row;
  int col;
  Move(this.row, this.col);
}

class AIEngine {
  final Player aiPlayer;
  final Player humanPlayer;
  int maxDepth;

  final Evaluator evaluator = Evaluator();

  AIEngine({required this.aiPlayer, required this.humanPlayer, this.maxDepth = 8});

  Move getBestMove(Board board, {double timeLimit = 2.0}) {
    final start = DateTime.now();

    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        if (!board.isEmpty(r, c)) continue;
        board.setCell(r, c, aiPlayer);
        if (_checkWinnerQuick(board) == aiPlayer) {
          board.clear(r, c);
          return Move(r, c);
        }
        board.clear(r, c);
      }
    }

    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        if (!board.isEmpty(r, c)) continue;
        board.setCell(r, c, humanPlayer);
        if (_checkWinnerQuick(board) == humanPlayer) {
          board.clear(r, c);
          return Move(r, c);
        }
        board.clear(r, c);
      }
    }

    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        if (!board.isEmpty(r, c)) continue;
        board.setCell(r, c, aiPlayer);
        if (_hasOpenFour(board, aiPlayer)) {
          board.clear(r, c);
          return Move(r, c);
        }
        board.clear(r, c);
      }
    }

    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        if (!board.isEmpty(r, c)) continue;
        board.setCell(r, c, humanPlayer);
        if (_hasOpenFour(board, humanPlayer)) {
          board.clear(r, c);
          return Move(r, c);
        }
        board.clear(r, c);
      }
    }

    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        if (!board.isEmpty(r, c)) continue;
        board.setCell(r, c, aiPlayer);
        final counts = evaluator.patternCounts(board, aiPlayer);
        board.clear(r, c);
        if ((counts['openThreeCount'] ?? 0) >= 2) {
          return Move(r, c);
        }
      }
    }

    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        if (!board.isEmpty(r, c)) continue;
        board.setCell(r, c, humanPlayer);
        final counts = evaluator.patternCounts(board, humanPlayer);
        board.clear(r, c);
        if ((counts['openThreeCount'] ?? 0) >= 2) {
          return Move(r, c);
        }
      }
    }

    Move? bestMove;
    int bestValue = -1000000000;

    final candidates = _orderMoves(board, aiPlayer);

    for (int depth = 4; depth <= maxDepth; depth++) {
      final elapsed = DateTime.now().difference(start).inMilliseconds / 1000.0;
      if (elapsed >= timeLimit * 0.85) break;

      int alpha = -1000000000;
      int beta = 1000000000;
      Move? depthBestMove;
      int depthBestValue = -1000000000;

      for (final m in candidates.take(20)) {
        if (!board.isEmpty(m.row, m.col)) continue;

        final elapsed = DateTime.now().difference(start).inMilliseconds / 1000.0;
        if (elapsed >= timeLimit * 0.9) break;

        board.setCell(m.row, m.col, aiPlayer);
        final score = _minimax(board, depth - 1, alpha, beta, false, aiPlayer, start, timeLimit);
        board.clear(m.row, m.col);

        if (score > depthBestValue) {
          depthBestValue = score;
          depthBestMove = m;
        }

        alpha = max(alpha, depthBestValue);
        if (beta <= alpha) break;
      }

      if (depthBestMove != null && depthBestValue > bestValue) {
        bestValue = depthBestValue;
        bestMove = depthBestMove;
      }

      if (bestValue >= 50000000) break;
    }

    if (bestMove != null) return bestMove;

    // Fallback: find best candidate by static evaluation
    int bestEval = -1000000000;
    Move? fallbackMove;
    for (final m in candidates.take(15)) {
      if (!board.isEmpty(m.row, m.col)) continue;
      board.setCell(m.row, m.col, aiPlayer);
      final eval = evaluator.evaluate(board, aiPlayer, humanPlayer);
      board.clear(m.row, m.col);
      if (eval > bestEval) {
        bestEval = eval;
        fallbackMove = m;
      }
    }

    if (fallbackMove != null) return fallbackMove;
    return Move(board.size ~/ 2, board.size ~/ 2);
  }

  int _minimax(Board board, int depth, int alpha, int beta, bool maximizing, Player player, DateTime start, double timeLimit) {
    final elapsed = DateTime.now().difference(start).inMilliseconds / 1000.0;
    if (elapsed >= timeLimit * 0.95) {
      final opp = (player == Player.black) ? Player.white : Player.black;
      return evaluator.evaluate(board, player, opp);
    }

    final winner = _checkWinnerQuick(board);
    if (winner != null) {
      return winner == player ? 100000000 : -100000000;
    }

    if (depth == 0) {
      final opp = (player == Player.black) ? Player.white : Player.black;
      return evaluator.evaluate(board, player, opp);
    }

    if (maximizing) {
      int value = -1000000000;
      final moves = _orderMoves(board, player).take(15);

      for (final m in moves) {
        if (!board.isEmpty(m.row, m.col)) continue;

        board.setCell(m.row, m.col, player);
        final v = _minimax(board, depth - 1, alpha, beta, false, player, start, timeLimit);
        board.clear(m.row, m.col);

        value = max(value, v);
        alpha = max(alpha, value);
        if (beta <= alpha) break;
      }
      return value;
    } else {
      int value = 1000000000;
      final opp = (player == Player.black) ? Player.white : Player.black;
      final moves = _orderMoves(board, opp).take(15);

      for (final m in moves) {
        if (!board.isEmpty(m.row, m.col)) continue;

        board.setCell(m.row, m.col, opp);
        final v = _minimax(board, depth - 1, alpha, beta, true, player, start, timeLimit);
        board.clear(m.row, m.col);

        value = min(value, v);
        beta = min(beta, value);
        if (beta <= alpha) break;
      }
      return value;
    }
  }

  Player? _checkWinnerQuick(Board board) {
    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        final p = board.cells[r][c];
        if (p == Player.none) continue;

        if (_countInDirection(board, r, c, 1, 0, p) + _countInDirection(board, r, c, -1, 0, p) - 1 >= 5) return p;
        if (_countInDirection(board, r, c, 0, 1, p) + _countInDirection(board, r, c, 0, -1, p) - 1 >= 5) return p;
        if (_countInDirection(board, r, c, 1, 1, p) + _countInDirection(board, r, c, -1, -1, p) - 1 >= 5) return p;
        if (_countInDirection(board, r, c, 1, -1, p) + _countInDirection(board, r, c, -1, 1, p) - 1 >= 5) return p;
      }
    }
    return null;
  }

  int _countInDirection(Board b, int r, int c, int dr, int dc, Player p) {
    var cnt = 0;
    var rr = r;
    var cc = c;
    while (rr >= 0 && rr < b.size && cc >= 0 && cc < b.size && b.cells[rr][cc] == p) {
      cnt++;
      rr += dr;
      cc += dc;
    }
    return cnt;
  }

  List<Move> _orderMoves(Board board, Player player) {
    final moves = <Move>[];
    final Set<int> seen = {};

    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        if (board.cells[r][c] != Player.none) {
          for (var dr = -2; dr <= 2; dr++) {
            for (var dc = -2; dc <= 2; dc++) {
              final rr = r + dr;
              final cc = c + dc;
              if (rr < 0 || rr >= board.size || cc < 0 || cc >= board.size) continue;
              final key = rr * 100 + cc;
              if (seen.contains(key)) continue;
              if (board.cells[rr][cc] == Player.none) {
                seen.add(key);
                moves.add(Move(rr, cc));
              }
            }
          }
        }
      }
    }

    if (moves.isEmpty) {
      moves.add(Move(board.size ~/ 2, board.size ~/ 2));
      return moves;
    }

    final opp = (player == Player.black) ? Player.white : Player.black;
    final scored = <MapEntry<int, Move>>[];

    for (final m in moves) {
      if (!board.isEmpty(m.row, m.col)) continue;

      var score = 0;

      // Evaluate AI's move
      board.setCell(m.row, m.col, player);
      final playerWins = _checkWinnerQuick(board) == player;
      final playerOpenFour = _hasOpenFour(board, player);
      final playerClosedFour = _hasClosedFour(board, player);
      final playerCounts = evaluator.patternCounts(board, player);
      final playerOpenThrees = playerCounts['openThreeCount'] ?? 0;
      final playerEval = evaluator.evaluate(board, player, opp);
      board.clear(m.row, m.col);

      if (playerWins) {
        score += 100000000;
      } else if (playerOpenFour) {
        score += 10000000;
      } else if (playerOpenThrees >= 2) {
        score += 5000000;
      } else if (playerClosedFour) {
        score += 1000000;
      } else {
        score += playerEval;
      }

      // Evaluate blocking opponent
      board.setCell(m.row, m.col, opp);
      final oppWins = _checkWinnerQuick(board) == opp;
      final oppOpenFour = _hasOpenFour(board, opp);
      final oppClosedFour = _hasClosedFour(board, opp);
      final oppCounts = evaluator.patternCounts(board, opp);
      final oppOpenThrees = oppCounts['openThreeCount'] ?? 0;
      board.clear(m.row, m.col);

      if (oppWins) {
        score += 50000000; // Must block
      } else if (oppOpenFour) {
        score += 8000000; // Must block
      } else if (oppOpenThrees >= 2) {
        score += 3000000; // Must block fork
      } else if (oppClosedFour) {
        score += 800000;
      }

      scored.add(MapEntry(score, m));
    }

    scored.sort((a, b) => b.key.compareTo(a.key));
    return [for (final e in scored) e.value];
  }

  bool _hasOpenFour(Board board, Player player) {
    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        if (board.cells[r][c] != player) continue;

        final dirs = [[1, 0], [0, 1], [1, 1], [1, -1]];
        for (final d in dirs) {
          final dr = d[0];
          final dc = d[1];

          final prevR = r - dr;
          final prevC = c - dc;
          if (prevR >= 0 && prevR < board.size && prevC >= 0 && prevC < board.size &&
              board.cells[prevR][prevC] == player) continue;

          int cnt = 0;
          int rr = r;
          int cc = c;
          while (rr >= 0 && rr < board.size && cc >= 0 && cc < board.size &&
              board.cells[rr][cc] == player) {
            cnt++;
            rr += dr;
            cc += dc;
          }

          if (cnt == 4) {
            final endR = rr;
            final endC = cc;
            final startR = r - dr;
            final startC = c - dc;

            bool endEmpty = (endR >= 0 && endR < board.size && endC >= 0 && endC < board.size &&
                board.cells[endR][endC] == Player.none);
            bool startEmpty = (startR >= 0 && startR < board.size && startC >= 0 && startC < board.size &&
                board.cells[startR][startC] == Player.none);

            if (endEmpty && startEmpty) return true;
          }
        }
      }
    }
    return false;
  }

  bool _hasClosedFour(Board board, Player player) {
    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        if (board.cells[r][c] != player) continue;

        final dirs = [[1, 0], [0, 1], [1, 1], [1, -1]];
        for (final d in dirs) {
          final dr = d[0];
          final dc = d[1];

          int cnt = 0;
          int rr = r;
          int cc = c;
          while (rr >= 0 && rr < board.size && cc >= 0 && cc < board.size &&
              board.cells[rr][cc] == player) {
            cnt++;
            rr += dr;
            cc += dc;
          }

          if (cnt == 4) {
            final endR = rr;
            final endC = cc;
            final startR = r - dr;
            final startC = c - dc;

            bool endEmpty = (endR >= 0 && endR < board.size && endC >= 0 && endC < board.size &&
                board.cells[endR][endC] == Player.none);
            bool startEmpty = (startR >= 0 && startR < board.size && startC >= 0 && startC < board.size &&
                board.cells[startR][startC] == Player.none);

            if ((endEmpty && !startEmpty) || (!endEmpty && startEmpty)) return true;
          }
        }
      }
    }
    return false;
  }
}

List<Map<String, int>> computePlannedMovesSerialized(Map<String, dynamic> args) {
  final cellsDyn = args['cells'] as List<dynamic>;
  final aiInt = args['ai'] as int;
  final humanInt = args['human'] as int;
  final maxDepth = args['maxDepth'] as int? ?? 8;
  final timeLimit = (args['timeLimit'] as num?)?.toDouble() ?? 2.0;

  final board = Board(size: boardSize);
  for (var r = 0; r < boardSize; r++) {
    for (var c = 0; c < boardSize; c++) {
      final v = (cellsDyn[r][c] as num).toInt();
      if (v == 0) board.cells[r][c] = Player.none;
      if (v == 1) board.cells[r][c] = Player.black;
      if (v == 2) board.cells[r][c] = Player.white;
    }
  }

  final aiPlayer = (aiInt == 1) ? Player.black : Player.white;
  final humanPlayer = (humanInt == 1) ? Player.black : Player.white;
  final engine = AIEngine(aiPlayer: aiPlayer, humanPlayer: humanPlayer, maxDepth: maxDepth);

  final m = engine.getBestMove(board, timeLimit: timeLimit);

  final planned = <Map<String, int>>[];
  if (board.isEmpty(m.row, m.col)) {
    planned.add({'row': m.row, 'col': m.col});
  }

  return planned;
}