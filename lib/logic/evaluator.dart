import '../models/board.dart';

const int WIN_SCORE = 100000000;
const int FIVE_SCORE = 50000000;
const int OPEN_FOUR = 5000000;
const int CLOSED_FOUR = 500000;
const int OPEN_THREE = 50000;
const int CLOSED_THREE = 5000;
const int OPEN_TWO = 1000;
const int CLOSED_TWO = 200;

const Map<String, int> PATTERN_SCORES = {
  // Five in a row
  '11111': FIVE_SCORE,

  // Open four (both ends open) - guaranteed win
  '011110': OPEN_FOUR,

  // Closed four (one end blocked) - can become winning
  '211110': CLOSED_FOUR,
  '011112': CLOSED_FOUR,
  '11011': CLOSED_FOUR,
  '11101': CLOSED_FOUR,
  '10111': CLOSED_FOUR,
  '11110': CLOSED_FOUR ~/ 2,
  '01111': CLOSED_FOUR ~/ 2,

  // Open three (both ends open) - can create fork
  '011100': OPEN_THREE,
  '001110': OPEN_THREE,
  '010110': OPEN_THREE,
  '011010': OPEN_THREE,

  // Closed three (one end blocked)
  '211100': CLOSED_THREE,
  '001112': CLOSED_THREE,
  '211010': CLOSED_THREE,
  '010112': CLOSED_THREE,
  '211001': CLOSED_THREE,
  '100112': CLOSED_THREE,
  '11100': CLOSED_THREE ~/ 2,
  '00111': CLOSED_THREE ~/ 2,
  '10110': CLOSED_THREE ~/ 2,
  '01101': CLOSED_THREE ~/ 2,

  // Open two
  '001100': OPEN_TWO,
  '011000': OPEN_TWO,
  '010100': OPEN_TWO,
  '001010': OPEN_TWO,
  '000110': OPEN_TWO,

  // Closed two
  '211000': CLOSED_TWO,
  '000112': CLOSED_TWO,
  '210100': CLOSED_TWO,
  '001012': CLOSED_TWO,
  '11000': CLOSED_TWO ~/ 2,
  '00011': CLOSED_TWO ~/ 2,
};

class Evaluator {
  int evaluate(Board board, Player aiPlayer, Player humanPlayer) {
    if (_hasFive(board, aiPlayer)) return WIN_SCORE;
    if (_hasFive(board, humanPlayer)) return -WIN_SCORE;

    final playerResult = _evaluatePlayerWithCounts(board, aiPlayer);
    final oppResult = _evaluatePlayerWithCounts(board, humanPlayer);

    int playerScore = playerResult['score'] ?? 0;
    int oppScore = oppResult['score'] ?? 0;

    final int playerOpenFours = playerResult['openFourCount'] ?? 0;
    final int playerClosedFours = playerResult['closedFourCount'] ?? 0;
    final int playerOpenThrees = playerResult['openThreeCount'] ?? 0;
    final int oppOpenFours = oppResult['openFourCount'] ?? 0;
    final int oppClosedFours = oppResult['closedFourCount'] ?? 0;
    final int oppOpenThrees = oppResult['openThreeCount'] ?? 0;

    if (playerOpenFours >= 1) {
      playerScore += OPEN_FOUR * 2;
    }

    if (playerOpenThrees >= 2) {
      playerScore += OPEN_THREE * 10;
    }

    if (playerClosedFours >= 1) {
      playerScore += CLOSED_FOUR;
    }

    if (oppOpenFours >= 1) {
      oppScore = oppScore * 3;
    }

    if (oppOpenThrees >= 2) {
      oppScore = oppScore * 2;
    }

    if (oppClosedFours >= 1) {
      oppScore = (oppScore * 13) ~/ 10;
    }

    int centerBonus = 0;
    final center = board.size ~/ 2;
    for (var r = center - 2; r <= center + 2; r++) {
      for (var c = center - 2; c <= center + 2; c++) {
        if (r >= 0 && r < board.size && c >= 0 && c < board.size) {
          if (board.cells[r][c] == aiPlayer) {
            final dist = (r - center).abs() + (c - center).abs();
            centerBonus += (5 - dist) * 50;
          }
        }
      }
    }

    playerScore += centerBonus;

    return playerScore - oppScore;
  }

  Map<String, int> patternCounts(Board board, Player player) {
    return _evaluatePlayerWithCounts(board, player);
  }

  Map<String, int> _evaluatePlayerWithCounts(Board board, Player player) {
    int total = 0;
    int openThreeCount = 0;
    int closedThreeCount = 0;
    int openFourCount = 0;
    int closedFourCount = 0;

    final lines = _extractLines(board);
    for (final line in lines) {
      final encoded = _encodeLine(line, player);
      total += _scoreEncodedLine(encoded);
      openThreeCount += _countPatternOccurrences(encoded, _openThreePatterns);
      closedThreeCount += _countPatternOccurrences(encoded, _closedThreePatterns);
      openFourCount += _countPatternOccurrences(encoded, _openFourPatterns);
      closedFourCount += _countPatternOccurrences(encoded, _closedFourPatterns);
    }

    return {
      'score': total,
      'openThreeCount': openThreeCount,
      'closedThreeCount': closedThreeCount,
      'openFourCount': openFourCount,
      'closedFourCount': closedFourCount,
    };
  }

  bool _hasFive(Board board, Player player) {
    final lines = _extractLines(board);
    for (final line in lines) {
      final encoded = _encodeLine(line, player);
      if (encoded.contains('11111')) return true;
    }
    return false;
  }

  String _encodeLine(List<Player> line, Player player) {
    final opp = (player == Player.black) ? Player.white : Player.black;
    final sb = StringBuffer();
    for (final cell in line) {
      if (cell == player) {
        sb.write('1');
      } else if (cell == opp) {
        sb.write('2');
      } else {
        sb.write('0');
      }
    }
    return sb.toString();
  }

  int _scoreEncodedLine(String encoded) {
    var score = 0;

    final sortedPatterns = PATTERN_SCORES.entries.toList()
      ..sort((a, b) => b.key.length.compareTo(a.key.length));

    final matched = <int>{};

    for (final entry in sortedPatterns) {
      var idx = encoded.indexOf(entry.key);
      while (idx != -1) {
        // Check if this overlaps with already matched positions
        bool hasOverlap = false;
        for (int i = idx; i < idx + entry.key.length; i++) {
          if (matched.contains(i)) {
            hasOverlap = true;
            break;
          }
        }

        if (!hasOverlap) {
          score += entry.value;
          for (int i = idx; i < idx + entry.key.length; i++) {
            matched.add(i);
          }
        }

        idx = encoded.indexOf(entry.key, idx + 1);
      }
    }

    return score;
  }

  int _countPatternOccurrences(String encoded, List<String> patterns) {
    var count = 0;
    for (final p in patterns) {
      var idx = encoded.indexOf(p);
      while (idx != -1) {
        count += 1;
        idx = encoded.indexOf(p, idx + 1);
      }
    }
    return count;
  }

  static const List<String> _openThreePatterns = [
    '011100',
    '001110',
    '011010',
    '010110',
  ];

  static const List<String> _closedThreePatterns = [
    '211100',
    '001112',
    '211010',
    '010112',
    '11100',
    '00111',
  ];

  static const List<String> _openFourPatterns = [
    '011110',
  ];

  static const List<String> _closedFourPatterns = [
    '211110',
    '011112',
    '11011',
    '11101',
    '10111',
    '11110',
    '01111',
  ];

  List<List<Player>> _extractLines(Board board) {
    final lines = <List<Player>>[];
    final size = board.size;
    final g = board.cells;

    // Rows
    for (var i = 0; i < size; i++) {
      lines.add(List<Player>.from(g[i]));
    }

    // Columns
    for (var i = 0; i < size; i++) {
      final col = <Player>[];
      for (var x = 0; x < size; x++) {
        col.add(g[x][i]);
      }
      lines.add(col);
    }

    // Diagonal (top-left to bottom-right)
    for (var d = -size + 1; d < size; d++) {
      final diag = <Player>[];
      final start = d < 0 ? -d : 0;
      final end = d < 0 ? size : size - d;
      for (var i = start; i < end; i++) {
        final r = i;
        final c = i + d;
        diag.add(g[r][c]);
      }
      if (diag.length >= 5) {
        lines.add(diag);
      }
    }

    // Anti-diagonal (top-right to bottom-left)
    for (var d = 0; d < 2 * size - 1; d++) {
      final anti = <Player>[];
      for (var x = 0; x < size; x++) {
        final y = d - x;
        if (y >= 0 && y < size) {
          anti.add(g[x][y]);
        }
      }
      if (anti.length >= 5) {
        lines.add(anti);
      }
    }

    return lines;
  }
}