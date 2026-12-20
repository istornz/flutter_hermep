import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('counter increments on tap', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('animation page grows then shrinks the logo on tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const ValueKey('Animation_Button')));
    await tester.pumpAndSettle();

    expect(find.text('Animation'), findsOneWidget);
    expect(tester.getRect(find.byType(FlutterLogo)).size, const Size(50, 50));

    await tester.tap(find.byIcon(Icons.swap_vert));
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byType(FlutterLogo)).size, const Size(300, 300));

    await tester.tap(find.byIcon(Icons.swap_vert));
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byType(FlutterLogo)).size, const Size(50, 50));
  });
}
