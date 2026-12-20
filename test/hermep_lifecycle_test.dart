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
    testWidgets('calls init once and afterViewInit after the first frame', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(LifecyclePage(recorder: recorder));

      expect(recorder.initCount, 1);
      expect(recorder.afterViewInitCount, 1);

      pageState(tester).refreshView();
      await tester.pump();

      expect(recorder.initCount, 1);
      expect(recorder.afterViewInitCount, 1);
    });

    testWidgets('disposes the presenter when the page is removed', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(LifecyclePage(recorder: recorder));
      await tester.pumpWidget(const SizedBox());

      expect(recorder.presenterDisposeCount, 1);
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
    testWidgets('rebuilds the page and runs fn before the rebuild', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(LifecyclePage(recorder: recorder));
      final presenter = pageState(tester).presenter;
      final buildsBefore = recorder.buildCount;

      presenter.refreshView(fn: () => presenter.viewModel.label = 'updated');
      await tester.pump();

      expect(recorder.buildCount, buildsBefore + 1);
      expect(find.text('updated'), findsOneWidget);
    });

    testWidgets('force: true rebuilds like the default', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(LifecyclePage(recorder: recorder));
      final buildsBefore = recorder.buildCount;

      pageState(tester).presenter.refreshView(force: true);
      await tester.pump();

      expect(recorder.buildCount, buildsBefore + 1);
    });

    testWidgets('force: false skips the rebuild and fn', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(LifecyclePage(recorder: recorder));
      final presenter = pageState(tester).presenter;
      final buildsBefore = recorder.buildCount;
      var fnCalled = false;

      presenter.refreshView(force: false, fn: () => fnCalled = true);
      await tester.pump();

      expect(recorder.buildCount, buildsBefore);
      expect(fnCalled, isFalse);
    });

    testWidgets('is a no-op once the page is unmounted', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(LifecyclePage(recorder: recorder));
      final presenter = pageState(tester).presenter;
      await tester.pumpWidget(const SizedBox());

      expect(presenter.mounted, isFalse);
      expect(() => presenter.refreshView(), returnsNormally);
      expect(() => presenter.refreshView(force: true), returnsNormally);
    });
  });
}
