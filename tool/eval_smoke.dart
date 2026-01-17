import '../lib/logic/evaluator.dart';
import '../lib/models/board.dart';

void main() {
  final eval = Evaluator();

  // Test 1: AI five in a row (black)
  var b1 = Board(size: 10);
  for (var c = 0; c < 5; c++) b1.setCell(0, c, Player.black);
  var s1 = eval.evaluate(b1, Player.black, Player.white);
  print('Test 1 (AI five) score: $s1');

  // Test 2: Opponent five in a row (white)
  var b2 = Board(size: 10);
  for (var c = 0; c < 5; c++) b2.setCell(1, c, Player.white);
  var s2 = eval.evaluate(b2, Player.black, Player.white);
  print('Test 2 (Opp five) score: $s2');

  // Test 3: AI open four (011110) on row 2 at cols 0..5 with black at 1..4
  var b3 = Board(size: 10);
  b3.setCell(2, 1, Player.black);
  b3.setCell(2, 2, Player.black);
  b3.setCell(2, 3, Player.black);
  b3.setCell(2, 4, Player.black);
  var s3 = eval.evaluate(b3, Player.black, Player.white);
  print('Test 3 (AI open four) score: $s3');

  // Test 4: No stones
  var b4 = Board(size: 10);
  var s4 = eval.evaluate(b4, Player.black, Player.white);
  print('Test 4 (empty board) score: $s4');
}

