import '../constants.dart';

enum Player { none, black, white }

class Board {
  final int size;
  late List<List<Player>> cells;

  Board({this.size = boardSize}) {
    cells = List.generate(size, (_) => List.filled(size, Player.none));
  }

  Player getStone(int row, int col) => cells[row][col];

  bool isEmpty(int row, int col) {
    if (row < 0 || row >= size || col < 0 || col >= size) return false;
    return cells[row][col] == Player.none;
  }

  bool place(int row, int col, Player player) {
    if (row < 0 || row >= size || col < 0 || col >= size) return false;
    if (cells[row][col] != Player.none) return false;
    cells[row][col] = player;
    return true;
  }

  void setCell(int row, int col, Player player) {
    if (row < 0 || row >= size || col < 0 || col >= size) return;
    cells[row][col] = player;
  }

  void clear(int row, int col) => setCell(row, col, Player.none);

  void reset() {
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        cells[r][c] = Player.none;
      }
    }
  }

  Board clone() {
    final b = Board(size: size);
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        b.cells[r][c] = cells[r][c];
      }
    }
    return b;
  }
}
