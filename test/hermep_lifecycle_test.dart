import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utils/pages/lifecycle/lifecycle.dart';

void main() {
  late LifecycleRecorder recorder;

  setUp(() => recorder = LifecycleRecorder());

  LifecyclePageState pageState(WidgetTester tester) =>
      tester.state<LifecyclePageState>(find.byType(LifecyclePage));

  group('Hermep page lifecycle', () {
    testWidgets('runs init, createAnimations and afterViewInit once', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(LifecyclePage(recorder: recorder));

      expect(recorder.initCount, 1);
      expect(recorder.createAnimationsCount, 1);
      expect(recorder.afterViewInitCount, 1);

      pageState(tester).refreshView();
      await tester.pump();

      expect(recorder.initCount, 1);
      expect(recorder.createAnimationsCount, 1);
      expect(recorder.afterViewInitCount, 1);
    });

    testWidgets('attaches the presenter to the page', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(LifecyclePage(recorder: recorder));
      final state = pageState(tester);

      expect(state.presenter.mounted, isTrue);
      expect(state.presenter.context, state.context);
    });

    testWidgets('disposes and detaches the presenter with the page', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(LifecyclePage(recorder: recorder));
      final presenter = pageState(tester).presenter;

      await tester.pumpWidget(const SizedBox());

      expect(recorder.presenterDisposeCount, 1);
      expect(presenter.mounted, isFalse);
      expect(() => presenter.context, throwsStateError);
    });

    testWidgets(
      'skips afterViewInit when the page is disposed before its first frame',
      (WidgetTester tester) async {
        // Build the page outside of a frame (like runApp does before the
        // first frame), then remove it before any frame is rendered.
        final focusManager = FocusManager();
        addTearDown(focusManager.dispose);
        final owner = BuildOwner(focusManager: focusManager);
        final container = RenderPositionedBox();

        final root = RenderObjectToWidgetAdapter<RenderBox>(
          container: container,
          child: LifecyclePage(recorder: recorder),
        ).attachToRenderTree(owner);
        expect(recorder.initCount, 1);

        RenderObjectToWidgetAdapter<RenderBox>(
          container: container,
        ).attachToRenderTree(owner, root);
        owner.buildScope(root);
        owner.finalizeTree();
        expect(recorder.presenterDisposeCount, 1);

        // `pump` only renders a frame if one is scheduled.
        tester.binding.scheduleFrame();
        await tester.pump();

        expect(recorder.afterViewInitCount, 0);
      },
    );
  });

  group('refreshView', () {
    testWidgets('runs fn then rebuilds the page', (WidgetTester tester) async {
      await tester.pumpWidget(LifecyclePage(recorder: recorder));
      final presenter = pageState(tester).presenter;
      final buildsBefore = recorder.buildCount;

      presenter.refreshView(() => presenter.model.label = 'updated');
      await tester.pump();

      expect(recorder.buildCount, buildsBefore + 1);
      expect(find.text('updated'), findsOneWidget);
    });

    testWidgets('only runs fn once the page is unmounted', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(LifecyclePage(recorder: recorder));
      final state = pageState(tester);
      await tester.pumpWidget(const SizedBox());
      var calls = 0;

      state.refreshView(() => calls++);
      state.presenter.refreshView(() => calls++);

      expect(calls, 2);
    });
  });
}
