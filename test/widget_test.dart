import 'package:flutter_test/flutter_test.dart';
import 'package:game/main.dart';

void main() {
  testWidgets('renders the 2048 board', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('2048'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('New Game'), findsOneWidget);
    expect(find.byType(TileView), findsNWidgets(16));
    expect(find.byType(BoardBackgroundCell), findsNWidgets(16));
  });
}
