---
name: flutter-lib-hermep
description: "Use the Hermep MVP (Model-View-Presenter) state management library for Flutter. Use when: creating pages with MVP pattern, splitting view/presenter/model, animating pages with flutter_animate, writing widget or presenter unit tests, structuring Flutter pages with HermepPage/HermepPresenter/HermepModel, migrating Hermep 1.x code to 2.0."
---

# Hermep — Flutter MVP State Management Library

Hermep is a lightweight MVP (Model-View-Presenter) state management library for Flutter that enforces a clean separation between **View** (page/widget), **Presenter** (business logic), and **Model** (data/state). It does not manage animations (use `flutter_animate`) and keeps pages fully testable: presenters can be unit tested with a fake view, and pages expose their presenter and model to widget tests.

- **Package**: `hermep` (pub.dev), version **2.x** (this skill documents 2.x; see "Migrating from 1.x" for older code)
- **Dart SDK**: `>=3.0.3 <4.0.0`
- **Flutter**: `>=3.10.0`
- **Import**: `import 'package:hermep/hermep.dart';`

## Architecture Overview

Hermep implements an MVP pattern with three core components. The presenter talks to the view through a view interface (a mixin implemented by the page) and refreshes it imperatively with `refreshView()`; there is no data binding.

```
┌──────────────────────────────────────────────────┐
│          HermepPage<M, P, W> (the View)          │
│  StatefulWidget State + view interface mixin     │
│                                                  │
│  - Implements build() and createPresenter()      │
│  - Reads model and calls presenter methods       │
│  - Implements view-only actions (navigation...)  │
└────────────────┬─────────────────────────────────┘
                 │ creates & attaches
┌────────────────▼─────────────────────────────────┐
│      HermepPresenter<M, V> (the Presenter)       │
│  abstract class, extended by your presenter      │
│                                                  │
│  - Holds final `view` (V) and `model` (M)        │
│  - Optional init() and dispose()                 │
│  - Updates the model, calls refreshView()        │
│  - Calls view methods for view-only actions      │
│  - Has access to context and mounted             │
└────────────────┬─────────────────────────────────┘
                 │ owns
┌────────────────▼─────────────────────────────────┐
│            HermepModel (the Model)               │
│                                                  │
│  - Class mixing in HermepModel                   │
│  - Holds all state fields (with initial values)  │
│  - Pure data container — no logic                │
└──────────────────────────────────────────────────┘
```

## Procedure — Creating a New Hermep Page

Every Hermep page needs a **model**, a **presenter**, and a **page** that also declares the **view mixin**.

### Step 1: Create the Model (`<name>_model.dart`)

The model is a pure data container using the `HermepModel` mixin. Give fields initial values (or `late` when they can only be set in the presenter's `init()`).

```dart
import 'package:hermep/hermep.dart';

class ExampleModel with HermepModel {
  int counter = 0;
  String title = 'Example';
}
```

### Step 2: Create the View Mixin (in the page file)

The view mixin is the contract between the presenter and the page. It declares the view-only actions the presenter can ask for.

```dart
mixin ExampleView {
  void showMessage(String message);
}
```

The page passes itself as the view (`ExamplePresenter(this)`). In unit tests, pass a fake implementing the mixin instead.

### Step 3: Create the Presenter (`<name>_presenter.dart`)

The presenter **extends** `HermepPresenter<M, V>`, where `M` is the model type and `V` the view mixin type.

**Critical rules:**

- The constructor passes the view and a new model to `super(view, Model())`.
- Override `init()` only for setup that cannot be a field initializer (loading data, listeners...). Override `dispose()` only to release what the presenter created.
- Call `refreshView()` after modifying the model to update the UI.
- Call `view.<method>()` for view-only actions (snackbar, navigation, dialog, focus...).
- Business logic and model mutations live in the presenter, not in the page.

```dart
import 'package:hermep/hermep.dart';
import 'example.dart';
import 'example_model.dart';

class ExamplePresenter extends HermepPresenter<ExampleModel, ExampleView> {
  ExamplePresenter(ExampleView view) : super(view, ExampleModel());

  void onIncrementTap() {
    model.counter++;
    refreshView();

    if (model.counter == 10) {
      view.showMessage('Well done!');
    }
  }
}
```

### Step 4: Create the Page (`<name>.dart`)

The page is a `StatefulWidget` whose `State` extends `HermepPage<M, P, W>`:

- `M` — the Model type
- `P` — the Presenter type
- `W` — the StatefulWidget type (the page widget itself)

The state class also mixes in the view mixin.

**Critical rules:**

- Override `createPresenter()` returning **your presenter type**, passing `this` as the view.
- Read state via `model.<field>`, call logic via `presenter.<method>()`.
- Override `afterViewInit()` for post-first-frame logic.
- If you override `initState()` or `dispose()`, call `super` (they are `@mustCallSuper`).

```dart
import 'package:flutter/material.dart';
import 'package:hermep/hermep.dart';
import 'example_model.dart';
import 'example_presenter.dart';

mixin ExampleView {
  void showMessage(String message);
}

class ExamplePage extends StatefulWidget {
  const ExamplePage({super.key});

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState
    extends HermepPage<ExampleModel, ExamplePresenter, ExamplePage>
    with ExampleView {
  @override
  ExamplePresenter createPresenter() => ExamplePresenter(this);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(model.title)),
      body: Center(child: Text('${model.counter}')),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('Increment_Button'),
        onPressed: presenter.onIncrementTap,
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
```

## File Naming Convention

For a feature called `profile`:

- `profile_model.dart` — Model
- `profile_presenter.dart` — Presenter
- `profile.dart` — Page + View mixin

## Lifecycle

`HermepPage.initState()`:

1. `createPresenter()` — instantiates the presenter (and its model), then attaches it to the page
2. `presenter.init()` — optional setup
3. `afterViewInit()` — after the first frame, only if the page is still mounted

`HermepPage.dispose()`:

1. `presenter.dispose()` — optional cleanup
2. The presenter is detached (`mounted` becomes `false`)

`init()` runs during `initState`: do not read inherited widgets there (`Theme.of`, `MediaQuery.of`, providers...). Use `afterViewInit()` or `build()`. To react to new widget arguments, override `didUpdateWidget` in the page (call `super`) and forward to the presenter.

## Refreshing the UI

`refreshView([fn])` exists on the presenter and the page. It runs `fn` (if given), then rebuilds the page if it is mounted, like `setState`.

```dart
model.counter++;
refreshView();

// Or mutate inside the callback:
refreshView(() => model.counter++);
```

When the page is not mounted (disposed, or presenter unit test without a page), `fn` still runs and nothing is rebuilt. It never throws.

## Animations

Hermep does not manage animations. Use [flutter_animate](https://pub.dev/packages/flutter_animate), the recommended package: no `AnimationController`, no `TickerProviderStateMixin`, nothing to dispose. Add it to the app (`flutter pub add flutter_animate`).

### Step 1: Keep a plain flag in the model

```dart
class AnimatedModel with HermepModel {
  bool isBig = false;
}
```

### Step 2: Change it from the presenter, then refresh

```dart
void onToggleTap() {
  model.isBig = !model.isBig;
  refreshView();
}
```

### Step 3: Bind the animation `target` to the flag in the page

`target: 1` plays the effects forward, `target: 0` plays them in reverse. Only the animated widget repaints on each frame.

```dart
import 'package:flutter_animate/flutter_animate.dart';

const FlutterLogo(size: 50)
    .animate(target: model.isBig ? 1 : 0)
    .scaleXY(end: 6, duration: 1.seconds, curve: Curves.easeInOut)
```

For an entrance animation played once when the widget appears, use `.animate()` without `target` (e.g. `.animate().fadeIn(duration: 300.ms)`).

## Testing

### Presenter unit tests (no widget)

Give the presenter a fake view implementing the mixin. Without a page, `refreshView(fn)` runs `fn` only, `mounted` is `false` and `context` throws a `StateError`. Call `init()` yourself if the presenter overrides it.

```dart
class FakeExampleView with ExampleView {
  final messages = <String>[];

  @override
  void showMessage(String message) => messages.add(message);
}

test('shows a message at 10', () {
  final view = FakeExampleView();
  final presenter = ExamplePresenter(view)..init();

  for (var i = 0; i < 10; i++) {
    presenter.onIncrementTap();
  }

  expect(presenter.model.counter, 10);
  expect(view.messages, ['Well done!']);
});
```

### Widget tests

Pump the page, then read presenter and model from its state:

```dart
late ExamplePresenter presenter;
late ExampleModel model;

Future<void> setup(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: ExamplePage()));
  await tester.pumpAndSettle();

  final HermepPage<ExampleModel, ExamplePresenter, StatefulWidget> state =
      tester.state(find.byType(ExamplePage));
  presenter = state.presenter;
  model = state.model;
}

testWidgets('should increment counter', (WidgetTester tester) async {
  await setup(tester);
  expect(model.counter, 0);

  // Via UI interaction
  await tester.tap(find.byKey(const ValueKey('Increment_Button')));
  await tester.pump();
  expect(model.counter, 1);

  // Via presenter directly
  presenter.onIncrementTap();
  await tester.pump();
  expect(model.counter, 2);
});
```

**Key pattern**: the page state class is private, so read it as `HermepPage<YourModel, YourPresenter, StatefulWidget>`; `StatefulWidget` as the last type argument works for any page. Do not use `dynamic`: it loses type checking.

## API Reference

### `HermepModel` (mixin)

Marker mixin for model classes. Required by the `M` type bounds.

### `HermepPresenter<M extends HermepModel, V>` (abstract class)

| Member                         | Type           | Description                                             |
| ------------------------------ | -------------- | ------------------------------------------------------- |
| `HermepPresenter(view, model)` | constructor    | Call it with `super(view, Model())`                     |
| `view`                         | `V` (final)    | The view interface                                      |
| `model`                        | `M` (final)    | The model                                               |
| `init()`                       | `void`         | Optional — setup, called once by the page               |
| `dispose()`                    | `void`         | Optional — cleanup, called once by the page             |
| `refreshView([fn])`            | `void`         | Runs `fn`, rebuilds the page if mounted                 |
| `mounted`                      | `bool`         | Whether attached to a mounted page                      |
| `context`                      | `BuildContext` | The page context; throws `StateError` when not attached |

### `HermepPage<M extends HermepModel, P extends HermepPresenter<M, Object?>, W extends StatefulWidget>` (abstract class extending `State<W>`)

| Member              | Type             | Description                                                 |
| ------------------- | ---------------- | ----------------------------------------------------------- |
| `presenter`         | `P` (late final) | The presenter                                               |
| `model`             | `M` (getter)     | Shortcut for `presenter.model`                              |
| `createPresenter()` | `P`              | Abstract — create the presenter, passing `this` as the view |
| `afterViewInit()`   | `void`           | Optional — after the first frame, if still mounted          |
| `refreshView([fn])` | `void`           | Runs `fn`, rebuilds the page if mounted                     |

## Migrating from 1.x

| 1.x | 2.0 |
| --- | --- |
| `class P with HermepPresenter<M, V>` | `class P extends HermepPresenter<M, V>` |
| Constructor setting `this.viewModel = ...; this.viewInterface = ...;` | `P(V view) : super(view, M());` |
| `viewModel` (page & presenter) | `model` |
| `viewInterface` | `view` |
| Required empty `init()` / `dispose()` overrides | Optional: delete the empty ones |
| `HermepPresenter createPresenter()` | `P createPresenter()` (your presenter type) |
| `refreshView(force: false)` | Remove the call |
| `refreshView(fn: f)` | `refreshView(f)` |
| `ValueNotifier<bool>` animation trigger in the model | A `bool`, set by the presenter followed by `refreshView()` |
| `createAnimations()` + `animationControllers = {notifier: controller}` | `widget.animate(target: model.flag ? 1 : 0).fade()...` (flutter_animate) |
| Controllers passed down to child widgets | Pass the model flag and animate in the child with flutter_animate |
| `disposeAnimationController()`, `TickerProviderStateMixin` | Remove them (keep the mixin if the page still owns other `AnimationController`s) |
| `HermepView` | Removed: declare your own view mixin |
| `final dynamic state = tester.state(...)` | `final HermepPage<M, P, StatefulWidget> state = tester.state(...)` |

### Presenters that already extend a class

`class P extends Base with HermepPresenter<M, V>` no longer compiles: `HermepPresenter` is a class. If `Base` has no constructor, turn it into a mixin and swap the two:

```dart
mixin Base {
  // ...
}

class P extends HermepPresenter<M, V> with Base {
  P(V view) : super(view, M());
}
```

Otherwise make `Base` extend `HermepPresenter<M, V>` (with `M` and `V` as its own type parameters) and forward the view and model to its constructor.

### Renaming `viewModel` / `viewInterface` safely

Never do a blind find & replace: `model` and `view` are common names, and a local variable, parameter or field with that name silently hides the Hermep member. The code still compiles but does something else:

```dart
// 1.x
final model = await loader.load();
viewModel.items = model.items;

// Blind find & replace: assigns the items to themselves, the page model never changes
final model = await loader.load();
model.items = model.items;
```

Migrate in this order:

1. In pages and presenters, rename your own fields, local variables and parameters named `model` or `view` (e.g. `loaded`, `selectedView`).
2. Rename `viewModel` → `model` and `viewInterface` → `view` only where they refer to Hermep members (fix the analyzer's undefined-name errors). A widget with its own `viewModel` field is unrelated: leave it.
3. Search for `dynamic` accesses (`(state as dynamic).viewModel`, `final dynamic state = ...; state.viewModel`), mostly in integration tests: the analyzer cannot catch them and they fail at runtime.

## Common Mistakes to Avoid

1. **Forgetting to call `refreshView()`** after modifying the model — the UI will not update.
2. **Using `with HermepPresenter`** — since 2.0 the presenter is a class: `extends HermepPresenter<M, V>`.
3. **Putting business logic in the page** — logic belongs in the presenter; the page renders and implements view-only actions.
4. **Not passing `this` to the presenter constructor** in `createPresenter()`.
5. **Reading inherited widgets in `init()`** — it runs during `initState`; use `afterViewInit()` or `build()`.
6. **Looking for Hermep animation APIs** (`createAnimations`, `registerAnimation`, `animationControllers`) — they do not exist in 2.x: use flutter_animate with `target` bound to a model flag.
7. **Calling `refreshView()` on every animation frame** — let flutter_animate run the animation; only refresh when the model flag changes.
8. **Overriding `initState()`/`dispose()` without calling `super`**.
9. **Forgetting the third type parameter `W`** — `HermepPage<M, P, W>` requires the StatefulWidget type.
