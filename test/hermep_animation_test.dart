import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hermep/hermep.dart';

import 'utils/pages/animation/animation.dart';
import 'utils/pages/animation/animation_model.dart';
import 'utils/pages/animation/animation_presenter.dart';

void main() {
  // The page state is private: read it through `HermepPage`.
  HermepPage<AnimationModel, AnimationPresenter, StatefulWidget> pageState(
    WidgetTester tester,
  ) =>
      tester.state(find.byType(AnimationPage));

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: AnimationPage()));
    await tester.pumpAndSettle();
  }

  group('Hermep animations', () {
    testWidgets('value notifier drives the controller forward and reverse', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester);
      final state = pageState(tester);
      final model = state.viewModel;
      final controller = state.animationControllers.values.single;

      expect(model.animation.value, 50);
      expect(controller.status, AnimationStatus.dismissed);

      model.triggerAnimation1.value = true;
      await tester.pump();
      expect(controller.status, AnimationStatus.forward);

      await tester.pumpAndSettle();
      expect(controller.status, AnimationStatus.completed);
      expect(model.animation.value, 300);

      model.triggerAnimation1.value = false;
      await tester.pump();
      expect(controller.status, AnimationStatus.reverse);

      await tester.pumpAndSettle();
      expect(controller.status, AnimationStatus.dismissed);
      expect(model.animation.value, 50);
    });

    testWidgets('presenter toggles the animation on tap', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester);
      final state = pageState(tester);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(state.viewModel.counter, 1);
      expect(state.viewModel.triggerAnimation1.value, isTrue);
      expect(state.viewModel.animation.value, 300);
    });

    testWidgets('disposes controllers and notifiers with the page', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester);
      final state = pageState(tester);
      final notifier = state.viewModel.triggerAnimation1;

      await tester.pumpWidget(const SizedBox());

      expect(state.animationControllers, isEmpty);
      expect(
        () => ChangeNotifier.debugAssertNotDisposed(notifier),
        throwsFlutterError,
      );
    });
  });
}
