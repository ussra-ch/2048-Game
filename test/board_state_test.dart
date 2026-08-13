import 'package:flutter_test/flutter_test.dart';
import 'package:game/game/board_state.dart';

void main() {
  test('empty board starts with a 4x4 grid of zeroes', () {
    final board = BoardState.empty();

    expect(board.size, 4);
    expect(board.score, 0);
    expect(board.hasEmptyCell, isTrue);
    expect(board.tiles, [
      [0, 0, 0, 0],
      [0, 0, 0, 0],
      [0, 0, 0, 0],
      [0, 0, 0, 0],
    ]);
  });

  test(
    'setTile returns a changed copy without mutating the original board',
    () {
      final board = BoardState.empty();
      final changedBoard = board.setTile(1, 2, 8);

      expect(board.tileAt(1, 2), 0);
      expect(changedBoard.tileAt(1, 2), 8);
    },
  );

  test('newGame starts with two numbered tiles', () {
    final board = BoardState.newGame();

    final filledTiles = board.tiles
        .expand((row) => row)
        .where((value) => value != 0)
        .toList();

    expect(filledTiles, hasLength(2));
    expect(filledTiles.every((value) => value == 2 || value == 4), isTrue);
  });
}
