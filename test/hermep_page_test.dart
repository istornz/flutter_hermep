import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hermep/hermep.dart';

import 'utils/pages/simple/simple.dart';
import 'utils/pages/simple/simple_model.dart';
import 'utils/pages/simple/simple_presenter.dart';

void main() {
  late SimplePresenter presenter;
  late SimpleModel model;

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SimplePage()));
    await tester.pumpAndSettle();

    final HermepPage<SimpleModel, SimplePresenter, StatefulWidget> state =
        tester.state(find.byType(SimplePage));
    presenter = state.presenter;
    model = state.model;
  }

  group('Hermep page', () {
    testWidgets('displays the model', (WidgetTester tester) async {
      await pumpPage(tester);

      expect(find.text('Simple'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.byKey(const ValueKey('Increment_Button')), findsOneWidget);
    });

    testWidgets('updates the model from the UI and the presenter', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester);
      final incrementButton = find.byKey(const ValueKey('Increment_Button'));

      await tester.tap(incrementButton);
      await tester.pump();
      expect(model.counter, 1);
      expect(find.text('1'), findsOneWidget);

      presenter.onPlusTap();
      await tester.pump();
      expect(model.counter, 2);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('presenter calls the view interface', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester);

      for (var i = 0; i < 3; i++) {
        presenter.onPlusTap();
      }
      await tester.pump();

      expect(find.text('Three!'), findsOneWidget);
    });

    testWidgets('accepts a presenter using a model subtype', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const _BasePage());

      expect(tester.takeException(), isNull);
      final _BasePageState state = tester.state(find.byType(_BasePage));
      expect(state.presenter.mounted, isTrue);
    });
  });
}

class _BaseModel with HermepModel {}

class _SubModel extends _BaseModel {}

class _SubPresenter extends HermepPresenter<_SubModel, Object?> {
  _SubPresenter() : super(null, _SubModel());
}

class _BasePage extends StatefulWidget {
  const _BasePage();

  @override
  State<_BasePage> createState() => _BasePageState();
}

class _BasePageState extends HermepPage<_BaseModel, _SubPresenter, _BasePage> {
  @override
  _SubPresenter createPresenter() => _SubPresenter();

  @override
  Widget build(BuildContext context) => const SizedBox();
}
