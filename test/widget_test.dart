import 'package:flutter_test/flutter_test.dart';
import 'package:game/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('renders the 2048 board', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());

    expect(find.text('2048'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('BEST'), findsOneWidget);
    expect(find.text('New Game'), findsOneWidget);
    expect(find.byType(TileView), findsNWidgets(16));
    expect(
      find.byType(BoardBackgroundCell),
      anyOf(findsNWidgets(12), findsNWidgets(13)),
    );
  });
}
