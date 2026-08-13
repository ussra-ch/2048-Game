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

  test('newGame starts with three or four numbered tiles', () {
    final board = BoardState.newGame();

    final filledTiles = board.tiles
        .expand((row) => row)
        .where((value) => value != 0)
        .toList();

    expect(filledTiles.length, inInclusiveRange(3, 4));
    expect(filledTiles.every((value) => value == 2 || value == 4), isTrue);
  });

  test(
    'newGame can start with an exact tile count for deterministic setup',
    () {
      final board = BoardState.newGame(startingTileCount: 4);

      final filledTiles = board.tiles
          .expand((row) => row)
          .where((value) => value != 0)
          .toList();

      expect(filledTiles, hasLength(4));
      expect(filledTiles.every((value) => value == 2 || value == 4), isTrue);
    },
  );

  test('move left slides tiles into empty spaces', () {
    final board = BoardState.fromTiles([
      [2, 0, 0, 0],
      [0, 2, 0, 0],
      [0, 0, 4, 0],
      [0, 0, 0, 8],
    ]);

    final movedBoard = board.move(MoveDirection.left, addTile: false);

    expect(movedBoard.tiles, [
      [2, 0, 0, 0],
      [2, 0, 0, 0],
      [4, 0, 0, 0],
      [8, 0, 0, 0],
    ]);
    expect(movedBoard.score, 0);
  });

  test('move left merges equal tiles once per move', () {
    final board = BoardState.fromTiles([
      [2, 0, 2, 4],
      [2, 2, 2, 2],
      [4, 4, 4, 0],
      [8, 8, 16, 16],
    ]);

    final movedBoard = board.move(MoveDirection.left, addTile: false);

    expect(movedBoard.tiles, [
      [4, 4, 0, 0],
      [4, 4, 0, 0],
      [8, 4, 0, 0],
      [16, 32, 0, 0],
    ]);
    expect(movedBoard.score, 68);
  });

  test('move adds a new tile after a successful move', () {
    final board = BoardState.fromTiles([
      [0, 2, 0, 0],
      [0, 0, 0, 0],
      [0, 0, 0, 0],
      [0, 0, 0, 0],
    ]);

    final movedBoard = board.move(MoveDirection.left);
    final filledTiles = movedBoard.tiles
        .expand((row) => row)
        .where((value) => value != 0)
        .toList();

    expect(movedBoard.tileAt(0, 0), 2);
    expect(filledTiles, hasLength(2));
    expect(filledTiles.every((value) => value == 2 || value == 4), isTrue);
  });

  test('move right mirrors left movement', () {
    final board = BoardState.fromTiles([
      [2, 0, 2, 4],
      [2, 2, 2, 2],
      [0, 4, 4, 4],
      [8, 8, 16, 16],
    ]);

    final movedBoard = board.move(MoveDirection.right, addTile: false);

    expect(movedBoard.tiles, [
      [0, 0, 4, 4],
      [0, 0, 4, 4],
      [0, 0, 4, 8],
      [0, 0, 16, 32],
    ]);
    expect(movedBoard.score, 68);
  });

  test('move up and down operate on columns', () {
    final board = BoardState.fromTiles([
      [2, 0, 2, 4],
      [2, 2, 2, 4],
      [4, 2, 0, 8],
      [4, 0, 0, 8],
    ]);

    final movedUp = board.move(MoveDirection.up, addTile: false);
    final movedDown = board.move(MoveDirection.down, addTile: false);

    expect(movedUp.tiles, [
      [4, 4, 4, 8],
      [8, 0, 0, 16],
      [0, 0, 0, 0],
      [0, 0, 0, 0],
    ]);
    expect(movedUp.score, 44);
    expect(movedDown.tiles, [
      [0, 0, 0, 0],
      [0, 0, 0, 0],
      [4, 0, 0, 8],
      [8, 4, 4, 16],
    ]);
    expect(movedDown.score, 44);
  });

  test('move returns the same board when nothing changes', () {
    final board = BoardState.fromTiles([
      [2, 4, 8, 16],
      [32, 64, 128, 256],
      [512, 1024, 2048, 4096],
      [8192, 16384, 32768, 65536],
    ]);

    final movedBoard = board.move(MoveDirection.left, addTile: false);

    expect(identical(movedBoard, board), isTrue);
  });

  test('hasWon is true after reaching the winning tile', () {
    final board = BoardState.fromTiles([
      [2, 4, 8, 16],
      [32, 64, 128, 256],
      [512, 1024, 2048, 4],
      [8, 16, 32, 64],
    ]);

    expect(board.hasWon, isTrue);
    expect(BoardState.empty().hasWon, isFalse);
  });

  test('canMove is true when a full board has a possible merge', () {
    final board = BoardState.fromTiles([
      [2, 4, 8, 16],
      [32, 64, 128, 256],
      [512, 1024, 1024, 4],
      [8, 16, 32, 64],
    ]);

    expect(board.canMove, isTrue);
    expect(board.isGameOver, isFalse);
  });

  test('isGameOver is true when the board is full with no possible merge', () {
    final board = BoardState.fromTiles([
      [2, 4, 2, 4],
      [4, 2, 4, 2],
      [2, 4, 2, 4],
      [4, 2, 4, 2],
    ]);

    expect(board.canMove, isFalse);
    expect(board.isGameOver, isTrue);
  });
}
