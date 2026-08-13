import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game/board_state.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '2048',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff776e65)),
        scaffoldBackgroundColor: const Color(0xfffaf8ef),
        useMaterial3: true,
      ),
      home: const GamePage(),
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  static const String _bestScoreKey = 'bestScore';

  final FocusNode _focusNode = FocusNode();
  BoardState _board = BoardState.newGame();
  int _bestScore = 0;

  @override
  void initState() {
    super.initState();
    _loadBestScore();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadBestScore() async {
    final preferences = await SharedPreferences.getInstance();

    if (!mounted) {
      return;
    }

    setState(() {
      _bestScore = preferences.getInt(_bestScoreKey) ?? 0;
    });
  }

  Future<void> _saveBestScore(int score) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_bestScoreKey, score);
  }

  void _startNewGame() {
    setState(() {
      _board = BoardState.newGame();
    });
  }

  void _move(MoveDirection direction) {
    if (_board.isGameOver) {
      return;
    }

    setState(() {
      final nextBoard = _board.move(direction);
      _board = nextBoard;

      if (nextBoard.score > _bestScore) {
        _bestScore = nextBoard.score;
        _saveBestScore(nextBoard.score);
      }
    });
  }

  void _handlePanEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;

    if (velocity.dx.abs() > velocity.dy.abs()) {
      _move(velocity.dx > 0 ? MoveDirection.right : MoveDirection.left);
    } else {
      _move(velocity.dy > 0 ? MoveDirection.down : MoveDirection.up);
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) {
      return;
    }

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        _move(MoveDirection.left);
      case LogicalKeyboardKey.arrowRight:
        _move(MoveDirection.right);
      case LogicalKeyboardKey.arrowUp:
        _move(MoveDirection.up);
      case LogicalKeyboardKey.arrowDown:
        _move(MoveDirection.down);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      autofocus: true,
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '2048',
                          style: Theme.of(context).textTheme.displayLarge
                              ?.copyWith(
                                color: const Color(0xff776e65),
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                _ScoreBox(label: 'SCORE', score: _board.score),
                                const SizedBox(width: 8),
                                _ScoreBox(label: 'BEST', score: _bestScore),
                              ],
                            ),
                            const SizedBox(height: 10),
                            FilledButton(
                              onPressed: _startNewGame,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xff8f7a66),
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('New Game'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Flexible(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: GestureDetector(
                          onPanEnd: _handlePanEnd,
                          child: BoardView(
                            board: _board,
                            onNewGame: _startNewGame,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreBox extends StatelessWidget {
  const _ScoreBox({required this.label, required this.score});

  final String label;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xffbbada0),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: const Color(0xffeee4da),
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '$score',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class BoardView extends StatelessWidget {
  const BoardView({super.key, required this.board, required this.onNewGame});

  final BoardState board;
  final VoidCallback onNewGame;

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shortestSide = constraints.biggest.shortestSide;
        final boardSide = shortestSide.isFinite ? shortestSide : 360.0;

        return SizedBox.square(
          dimension: boardSide,
          child: Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(_gap),
                decoration: BoxDecoration(
                  color: const Color(0xffbbada0),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    for (var row = 0; row < board.size; row++) ...[
                      if (row > 0) const SizedBox(height: _gap),
                      Expanded(
                        child: Row(
                          children: [
                            for (
                              var column = 0;
                              column < board.size;
                              column++
                            ) ...[
                              if (column > 0) const SizedBox(width: _gap),
                              Expanded(
                                child: TileView(
                                  value: board.tileAt(row, column),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (board.hasWon)
                GameStatusOverlay(
                  title: 'You win!',
                  buttonLabel: 'Play Again',
                  backgroundColor: const Color(0xd9edc22e),
                  onPressed: onNewGame,
                )
              else if (board.isGameOver)
                GameStatusOverlay(
                  title: 'Game Over',
                  buttonLabel: 'Try Again',
                  backgroundColor: const Color(0xd9eee4da),
                  onPressed: onNewGame,
                ),
            ],
          ),
        );
      },
    );
  }
}

class GameStatusOverlay extends StatelessWidget {
  const GameStatusOverlay({
    super.key,
    required this.title,
    required this.buttonLabel,
    required this.backgroundColor,
    required this.onPressed,
  });

  final String title;
  final String buttonLabel;
  final Color backgroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: const Color(0xff776e65),
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xff8f7a66),
                  foregroundColor: Colors.white,
                ),
                child: Text(buttonLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BoardBackgroundCell extends StatelessWidget {
  const BoardBackgroundCell({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xffcdc1b4),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

class TileView extends StatelessWidget {
  const TileView({super.key, required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 140),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return ScaleTransition(scale: animation, child: child);
      },
      child: value == 0
          ? const BoardBackgroundCell(key: ValueKey('empty'))
          : Container(
              key: ValueKey(value),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _tileColor(value),
                borderRadius: BorderRadius.circular(6),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    '$value',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: value <= 4
                          ? const Color(0xff776e65)
                          : const Color(0xfff9f6f2),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Color _tileColor(int value) {
    return switch (value) {
      0 => const Color(0xffcdc1b4),
      2 => const Color(0xffeee4da),
      4 => const Color(0xffede0c8),
      8 => const Color(0xfff2b179),
      16 => const Color(0xfff59563),
      32 => const Color(0xfff67c5f),
      64 => const Color(0xfff65e3b),
      128 => const Color(0xffedcf72),
      256 => const Color(0xffedcc61),
      512 => const Color(0xffedc850),
      1024 => const Color(0xffedc53f),
      2048 => const Color(0xffedc22e),
      _ => const Color(0xff3c3a32),
    };
  }
}
