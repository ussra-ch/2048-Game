import 'dart:math';

enum MoveDirection { up, down, left, right }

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

  factory BoardState.fromTiles(List<List<int>> tiles, {int score = 0}) {
    if (tiles.isEmpty || tiles.any((row) => row.length != tiles.length)) {
      throw ArgumentError.value(tiles, 'tiles', 'Tiles must be a square grid.');
    }

    return BoardState._(tiles: tiles, score: score);
  }

  factory BoardState.newGame({
    int size = defaultSize,
    Random? random,
    int? startingTileCount,
  }) {
    final generator = random ?? Random();
    final tileCount = startingTileCount ?? generator.nextInt(2) + 3;
    var board = BoardState.empty(size: size);

    for (var index = 0; index < tileCount; index++) {
      board = board.addRandomTile(random: generator);
    }

    return board;
  }

  static const int defaultSize = 4;
  static const int winningTile = 2048;

  final List<List<int>> tiles;
  final int score;

  int get size => tiles.length;

  bool get hasEmptyCell {
    return tiles.any((row) => row.any((value) => value == 0));
  }

  bool get hasWon {
    return tiles.any((row) => row.any((value) => value >= winningTile));
  }

  bool get canMove {
    if (hasEmptyCell) {
      return true;
    }

    for (var row = 0; row < size; row++) {
      for (var column = 0; column < size; column++) {
        final value = tiles[row][column];
        final hasMatchingRight =
            column + 1 < size && value == tiles[row][column + 1];
        final hasMatchingBelow =
            row + 1 < size && value == tiles[row + 1][column];

        if (hasMatchingRight || hasMatchingBelow) {
          return true;
        }
      }
    }

    return false;
  }

  bool get isGameOver => !canMove;

  int tileAt(int row, int column) => tiles[row][column];

  BoardState move(
    MoveDirection direction, {
    Random? random,
    bool addTile = true,
  }) {
    final nextTiles = _mutableTiles();
    var gainedScore = 0;

    for (var index = 0; index < size; index++) {
      final line = switch (direction) {
        MoveDirection.left => _row(index),
        MoveDirection.right => _row(index).reversed.toList(),
        MoveDirection.up => _column(index),
        MoveDirection.down => _column(index).reversed.toList(),
      };

      final (:mergedLine, :score) = _mergeLine(line);
      gainedScore += score;

      final movedLine = switch (direction) {
        MoveDirection.left || MoveDirection.up => mergedLine,
        MoveDirection.right ||
        MoveDirection.down => mergedLine.reversed.toList(),
      };

      for (var offset = 0; offset < size; offset++) {
        switch (direction) {
          case MoveDirection.left:
          case MoveDirection.right:
            nextTiles[index][offset] = movedLine[offset];
          case MoveDirection.up:
          case MoveDirection.down:
            nextTiles[offset][index] = movedLine[offset];
        }
      }
    }

    if (_sameTiles(tiles, nextTiles)) {
      return this;
    }

    final movedBoard = BoardState._(
      tiles: nextTiles,
      score: score + gainedScore,
    );

    if (!addTile) {
      return movedBoard;
    }

    return movedBoard.addRandomTile(random: random);
  }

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

  List<int> _row(int row) => tiles[row].toList();

  List<int> _column(int column) {
    return [for (var row = 0; row < size; row++) tiles[row][column]];
  }

  ({List<int> mergedLine, int score}) _mergeLine(List<int> line) {
    final values = line.where((value) => value != 0).toList();
    final merged = <int>[];
    var score = 0;

    for (var index = 0; index < values.length; index++) {
      final value = values[index];
      final canMerge = index + 1 < values.length && value == values[index + 1];

      if (canMerge) {
        final mergedValue = value * 2;
        merged.add(mergedValue);
        score += mergedValue;
        index++;
      } else {
        merged.add(value);
      }
    }

    while (merged.length < size) {
      merged.add(0);
    }

    return (mergedLine: merged, score: score);
  }

  bool _sameTiles(List<List<int>> first, List<List<int>> second) {
    for (var row = 0; row < first.length; row++) {
      for (var column = 0; column < first[row].length; column++) {
        if (first[row][column] != second[row][column]) {
          return false;
        }
      }
    }

    return true;
  }
}
