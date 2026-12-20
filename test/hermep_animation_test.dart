import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hermep/hermep.dart';

import 'utils/pages/animation/animation.dart';
import 'utils/pages/animation/animation_model.dart';
import 'utils/pages/animation/animation_presenter.dart';
import 'utils/pages/lifecycle/lifecycle.dart';

void main() {
  group('Animation page', () {
    Size logoSize(WidgetTester tester) =>
        tester.getSize(find.byType(FlutterLogo));

    testWidgets('trigger plays the animation forward and in reverse', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AnimationPage()));
      expect(logoSize(tester), const Size.square(50));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(logoSize(tester), const Size.square(300));
      expect(find.text('1'), findsOneWidget);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(logoSize(tester), const Size.square(50));
    });

    testWidgets('presenter disposes the trigger it owns', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AnimationPage()));
      final HermepPage<AnimationModel, AnimationPresenter, StatefulWidget>
          state = tester.state(find.byType(AnimationPage));
      final trigger = state.model.isBig;

      await tester.pumpWidget(const SizedBox());

      expect(
        () => ChangeNotifier.debugAssertNotDisposed(trigger),
        throwsFlutterError,
      );
    });
  });

  group('registerAnimation', () {
    late LifecyclePageState state;
    late ValueNotifier<bool> trigger;

    Future<void> pumpPage(WidgetTester tester) async {
      await tester.pumpWidget(LifecyclePage(recorder: LifecycleRecorder()));
      state = tester.state(find.byType(LifecyclePage));
    }

    AnimationController newController() => AnimationController(
          duration: const Duration(milliseconds: 100),
          vsync: const TestVSync(),
        );

    setUp(() => trigger = ValueNotifier(false));
    tearDown(() => trigger.dispose());

    testWidgets('can be called after initState and follows the trigger', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester);
      final controller = state.registerAnimation(trigger, newController());
      expect(controller.value, 0);

      trigger.value = true;
      await tester.pumpAndSettle();
      expect(controller.status, AnimationStatus.completed);

      trigger.value = false;
      await tester.pumpAndSettle();
      expect(controller.status, AnimationStatus.dismissed);
    });

    testWidgets('starts completed when the trigger is already true', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester);
      trigger.value = true;

      final controller = state.registerAnimation(trigger, newController());

      expect(controller.status, AnimationStatus.completed);
    });

    testWidgets('disposes the controller but not the trigger with the page', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester);
      final controller = state.registerAnimation(trigger, newController());

      await tester.pumpWidget(const SizedBox());

      expect(() => controller.forward(), throwsAssertionError);
      expect(ChangeNotifier.debugAssertNotDisposed(trigger), isTrue);
      // The page listener was removed: changing the trigger is harmless.
      expect(() => trigger.value = true, returnsNormally);
    });
  });
}
