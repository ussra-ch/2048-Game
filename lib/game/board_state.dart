import 'dart:math';

class BoardState {
  BoardState._({required List<List<int>> tiles, required this.score})
    : tiles = List.unmodifiable(
        tiles.map((row) => List<int>.unmodifiable(row)),
      );

  factory BoardState.empty({int size = defaultSize}) {
    return BoardState._(
      tiles: List.generate(size, (_) => List.filled(size, 0)),
      score: 0,
    );
  }

  factory BoardState.newGame({int size = defaultSize, Random? random}) {
    final board = BoardState.empty(size: size);
    return board.addRandomTile(random: random).addRandomTile(random: random);
  }

  static const int defaultSize = 4;

  final List<List<int>> tiles;
  final int score;

  int get size => tiles.length;

  bool get hasEmptyCell {
    return tiles.any((row) => row.any((value) => value == 0));
  }

  int tileAt(int row, int column) => tiles[row][column];

  BoardState setTile(int row, int column, int value) {
    final nextTiles = _mutableTiles();
    nextTiles[row][column] = value;
    return BoardState._(tiles: nextTiles, score: score);
  }

  BoardState addRandomTile({Random? random}) {
    final emptyCells = <({int row, int column})>[];

    for (var row = 0; row < size; row++) {
      for (var column = 0; column < size; column++) {
        if (tiles[row][column] == 0) {
          emptyCells.add((row: row, column: column));
        }
      }
    }

    if (emptyCells.isEmpty) {
      return this;
    }

    final generator = random ?? Random();
    final cell = emptyCells[generator.nextInt(emptyCells.length)];
    final value = generator.nextDouble() < 0.9 ? 2 : 4;

    return setTile(cell.row, cell.column, value);
  }

  List<List<int>> _mutableTiles() {
    return tiles.map((row) => row.toList()).toList();
  }
}
