import 'package:flutter_test/flutter_test.dart';

import 'utils/pages/simple/simple.dart';
import 'utils/pages/simple/simple_presenter.dart';

class FakeSimpleView with SimpleView {
  final List<String> messages = [];

  @override
  void showMessage(String message) => messages.add(message);
}

void main() {
  late FakeSimpleView view;
  late SimplePresenter presenter;

  setUp(() {
    view = FakeSimpleView();
    presenter = SimplePresenter(view)..init();
  });

  group('Hermep presenter without a page', () {
    test('creates its model', () {
      expect(presenter.model.counter, 0);
    });

    test('runs logic calling refreshView and talks to the view', () {
      presenter
        ..onPlusTap()
        ..onPlusTap()
        ..onPlusTap();

      expect(presenter.model.counter, 3);
      expect(view.messages, ['Three!']);
    });

    test('refreshView still runs fn', () {
      var fnCalled = false;

      presenter.refreshView(() => fnCalled = true);

      expect(fnCalled, isTrue);
    });

    test('is not mounted and has no context', () {
      expect(presenter.mounted, isFalse);
      expect(() => presenter.context, throwsStateError);
    });
  });
}
