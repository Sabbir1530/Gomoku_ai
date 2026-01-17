import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../logic/game_controller.dart';
import '../constants.dart';
import '../models/board.dart';
import '../logic/ai_engine.dart';

class GameScreen extends StatefulWidget {
  final GameMode mode;
  const GameScreen({super.key, required this.mode});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController game;
  Timer? _aiTimer;
  List<Map<String, int>> _plannedMoves = [];
  int _plannedIndex = 0;
  bool _aiThinking = false;

  int? _lastRow;
  int? _lastCol;

  @override
  void initState() {
    super.initState();
    game = GameController(mode: widget.mode);
  }

  @override
  void dispose() {
    _aiTimer?.cancel();
    super.dispose();
  }

  void _cancelPlannedAI() {
    _aiTimer?.cancel();
    _aiTimer = null;
    _plannedMoves = [];
    _plannedIndex = 0;
    _aiThinking = false;
  }

  Future<void> _planAI() async {
    setState(() {
      _aiThinking = true;
    });

    final serialized = game.serializeBoard();
    final args = {
      'cells': serialized,
      'ai': 2,
      'human': 1,
      'n': 1,
      'maxDepth': 8,
      'timeLimit': 2.0,
    };

    try {
      final planned = await compute<Map<String, dynamic>, List<Map<String, int>>>(
          computePlannedMovesSerialized,
          args
      );

      if (!mounted) return;

      setState(() {
        _plannedMoves = planned;
        _plannedIndex = 0;
        _aiThinking = false;
      });

      if (_plannedMoves.isNotEmpty) {
        _aiTimer?.cancel();
        _aiTimer = Timer(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          if (_plannedIndex >= _plannedMoves.length) return;

          final move = _plannedMoves[_plannedIndex];
          final won = game.applyAIMove(move['row']!, move['col']!);
          _lastRow = move['row'];
          _lastCol = move['col'];

          setState(() {});
          _plannedIndex++;

          if (won) {
            _showGameOverDialog('AI (White) wins!');
          }
          _cancelPlannedAI();
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _plannedMoves = [];
        _plannedIndex = 0;
        _aiThinking = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('AI error: $e'))
      );
    }
  }

  void _showGameOverDialog(String message) {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('Game Over'),
          content: Text(message, style: const TextStyle(fontSize: 18)),
          actions: [
            TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    game.board.reset();
                    game.currentPlayer = Player.black;
                    _cancelPlannedAI();
                    _lastRow = null;
                    _lastCol = null;
                  });
                },
                child: const Text('New Game')
            ),
            TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('Back to Menu')
            ),
          ],
        )
    );
  }

  void _onHumanTap(int row, int col) async {
    if (_aiThinking) return;

    if (widget.mode == GameMode.humanVsAi && game.currentPlayer != Player.black) return;

    if (!game.board.isEmpty(row, col)) return;

    final win = game.makeMove(row, col);
    _lastRow = row;
    _lastCol = col;
    setState(() {});

    if (win) {
      _showGameOverDialog('${_playerName(game.currentPlayer)} wins!');
      return;
    }

    if (widget.mode == GameMode.humanVsAi) {
      _cancelPlannedAI();
      await _planAI();
    }
  }

  String _playerName(Player p) {
    switch (p) {
      case Player.black:
        return 'Black';
      case Player.white:
        return 'White';
      default:
        return 'None';
    }
  }

  int _countPlayer(Player p) {
    int count = 0;
    for (var r = 0; r < game.board.size; r++) {
      for (var c = 0; c < game.board.size; c++) {
        if (game.board.cells[r][c] == p) count++;
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double boardSide = screenWidth.clamp(300.0, 600.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B1F3B),
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          widget.mode == GameMode.humanVsAi ? 'Human vs AI' : 'Human vs Human',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                game.board.reset();
                game.currentPlayer = Player.black;
                _cancelPlannedAI();
                _lastRow = null;
                _lastCol = null;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        'Black (You): ${_countPlayer(Player.black)}',
                        style: const TextStyle(fontWeight: FontWeight.bold)
                    ),
                    const SizedBox(height: 4),
                    Text(
                        'White (AI): ${_countPlayer(Player.white)}',
                        style: const TextStyle(fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _aiThinking ? Colors.orange.shade700 : Colors.black87,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      if (_aiThinking)
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      else
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: game.currentPlayer == Player.black ? blackStone : whiteStone,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Text(
                          _aiThinking
                              ? 'AI thinking...'
                              : (game.currentPlayer == Player.black ? 'Your Turn' : 'AI Turn'),
                          style: const TextStyle(color: Colors.white)
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Container(
                  width: boardSide + 24,
                  height: boardSide + 24,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFdeb887), Color(0xFFc49a6c)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SizedBox(
                    width: boardSide,
                    height: boardSide,
                    child: GestureDetector(
                      onTapDown: (details) {
                        if (_aiThinking) return;

                        final local = details.localPosition;
                        final cell = (boardSide / boardSize);
                        final col = (local.dx / cell).floor();
                        final row = (local.dy / cell).floor();

                        if (row < 0 || row >= boardSize || col < 0 || col >= boardSize) return;
                        _onHumanTap(row, col);
                      },
                      child: CustomPaint(
                        size: Size(boardSide, boardSide),
                        painter: BoardPainter(
                            game.board,
                            lastRow: _lastRow,
                            lastCol: _lastCol
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class BoardPainter extends CustomPainter {
  final Board board;
  final int? lastRow;
  final int? lastCol;

  BoardPainter(this.board, {this.lastRow, this.lastCol});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = boardColor
      ..style = PaintingStyle.fill;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
    canvas.drawRRect(rrect, bgPaint);

    final cellSize = size.width / boardSize;

    final paintGrid = Paint()
      ..color = Colors.black54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var i = 0; i < boardSize; i++) {
      final offset = i * cellSize + cellSize / 2;
      canvas.drawLine(
          Offset(cellSize / 2, offset),
          Offset(size.width - cellSize / 2, offset),
          paintGrid
      );
      canvas.drawLine(
          Offset(offset, cellSize / 2),
          Offset(offset, size.height - cellSize / 2),
          paintGrid
      );
    }

    final starPoints = [3, 7, 11];
    final starPaint = Paint()..color = Colors.black87;
    for (final r in starPoints) {
      for (final c in starPoints) {
        final cx = c * cellSize + cellSize / 2;
        final cy = r * cellSize + cellSize / 2;
        canvas.drawCircle(Offset(cx, cy), cellSize * 0.06, starPaint);
      }
    }

    for (var r = 0; r < board.size; r++) {
      for (var c = 0; c < board.size; c++) {
        final val = board.cells[r][c];
        if (val == Player.none) continue;

        final center = Offset(
            c * cellSize + cellSize / 2,
            r * cellSize + cellSize / 2
        );
        final stoneRadius = cellSize * 0.42;

        final shadowPaint = Paint()
          ..color = Colors.black.withAlpha((0.35 * 255).round())
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
        canvas.drawCircle(center.translate(2, 2), stoneRadius * 0.98, shadowPaint);

        final stoneRect = Rect.fromCircle(center: center, radius: stoneRadius);
        final Gradient grad = (val == Player.black)
            ? const RadialGradient(
            colors: [Color(0xFF222222), Color(0xFF000000)]
        )
            : const RadialGradient(
            colors: [Color(0xFFFFFFFF), Color(0xFFE6E6E6)]
        );
        final paintStone = Paint()..shader = grad.createShader(stoneRect);
        canvas.drawCircle(center, stoneRadius, paintStone);

        if (val == Player.white) {
          final outline = Paint()
            ..color = Colors.black54
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2;
          canvas.drawCircle(center, stoneRadius, outline);
        }
      }
    }

    if (lastRow != null && lastCol != null) {
      final cx = lastCol! * cellSize + cellSize / 2;
      final cy = lastRow! * cellSize + cellSize / 2;
      final highlight = Paint()
        ..color = Colors.redAccent.withAlpha((0.9 * 255).round())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2;
      canvas.drawCircle(Offset(cx, cy), cellSize * 0.22, highlight);
    }
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => true;
}