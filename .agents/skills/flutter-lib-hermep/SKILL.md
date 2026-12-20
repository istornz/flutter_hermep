---
name: flutter-lib-hermep
description: "Use the Hermep MVP (Model-View-Presenter) state management library for Flutter. Use when: creating pages with MVP pattern, splitting view/presenter/model, managing animations with ValueNotifier, writing widget tests with presenter/model access, structuring Flutter pages with HermepPage/HermepPresenter/HermepModel."
---

# Hermep — Flutter MVP State Management Library

Hermep is a lightweight MVP (Model-View-Presenter) state management library for Flutter that enforces a clean separation between **View** (page/widget), **Presenter** (business logic), and **Model** (data/state). It provides built-in animation management and full testability by exposing presenter and model instances.

- **Package**: `hermep` (pub.dev)
- **Dart SDK**: `>=3.0.3 <4.0.0`
- **Flutter**: `>=3.10.0`
- **Import**: `import 'package:hermep/hermep.dart';`

## Architecture Overview

Hermep implements an MVP pattern with three core components. The presenter holds a reference to the view (through the view mixin) and refreshes it imperatively with `refreshView()`; there is no data binding.

> **Naming note**: the model is exposed as a field named `viewModel` (on both the page and the presenter) for historical reasons. It is the MVP **Model**, a pure data container, not an MVVM ViewModel: keep all logic in the presenter.

```
┌──────────────────────────────────────────────────┐
│                   HermepPage                     │
│  (StatefulWidget State — the View layer)         │
│                                                  │
│  - Extends HermepPage<M, P, W>                   │
│  - Mixes in the View interface (mixin)           │
│  - Implements build(), createPresenter()         │
│  - Accesses this.viewModel and this.presenter    │
│  - Manages animations via createAnimations()     │
│  - Calls refreshView() to trigger setState       │
└────────────────┬─────────────────────────────────┘
                 │ owns
┌────────────────▼─────────────────────────────────┐
│               HermepPresenter<M, I>              │
│  (Business logic layer)                          │
│                                                  │
│  - Mixin with HermepPresenter<Model, ViewMixin>  │
│  - Holds viewModel (M) and viewInterface (I)     │
│  - Implements init() and dispose()               │
│  - Calls refreshView() to update UI              │
│  - Calls viewInterface methods for view actions  │
│  - Has access to context and mounted             │
└────────────────┬─────────────────────────────────┘
                 │ owns
┌────────────────▼─────────────────────────────────┐
│                 HermepModel                      │
│  (Data/State layer)                              │
│                                                  │
│  - Mixin with HermepModel                        │
│  - Holds all state fields (late properties)      │
│  - Pure data container — no logic                │
└──────────────────────────────────────────────────┘
```

## Procedure — Creating a New Hermep Page

Every Hermep page requires exactly **3 files** plus a **view mixin**:

### Step 1: Create the Model (`<name>_model.dart`)

The model is a pure data container using the `HermepModel` mixin. Declare all state fields with `late`.

```dart
import 'package:hermep/hermep.dart';

class ExampleModel with HermepModel {
  late int counter;
  late String title;
}
```

### Step 2: Create the View Mixin (`<name>.dart` or in the page file)

The view mixin defines the contract between the presenter and the page. It declares methods the presenter can call on the view.

```dart
mixin ExampleView {
  void showMessage(String message);
}
```

The presenter receives the **page state itself** as its view interface (`ExamplePresenter(this)`). Hermep casts `viewInterface` to `HermepPage` internally, so never pass anything else in production code.

### Step 3: Create the Presenter (`<name>_presenter.dart`)

The presenter holds business logic using the `HermepPresenter<M, I>` mixin, where `M` is the model type and `I` is the view mixin type.

**Critical rules:**

- The constructor must set `this.viewModel` and `this.viewInterface`.
- Override `init()` to initialize all model fields.
- Override `dispose()` for cleanup.
- Call `this.refreshView()` after modifying the model to update the UI.
- Call `this.viewInterface.<method>()` to delegate view-specific actions (snackbar, navigation, dialog, focus...) to the page.
- Business logic and model mutations live in the presenter, not in the page.

```dart
import 'package:hermep/hermep.dart';
import 'example.dart';
import 'example_model.dart';

class ExamplePresenter with HermepPresenter<ExampleModel, ExampleView> {
  ExamplePresenter(ExampleView viewInterface) {
    this.viewModel = ExampleModel();
    this.viewInterface = viewInterface;
  }

  @override
  void dispose() {}

  @override
  void init() {
    this.viewModel.counter = 0;
    this.viewModel.title = 'Example';
  }

  void onIncrementTap() {
    this.viewModel.counter++;
    this.refreshView();

    if (this.viewModel.counter == 10) {
      this.viewInterface.showMessage('Well done!');
    }
  }
}
```

### Step 4: Create the Page (`<name>.dart`)

The page is a `StatefulWidget` whose `State` extends `HermepPage<M, P, W>` with three type parameters:

- `M` — the Model type
- `P` — the Presenter type
- `W` — the StatefulWidget type (the page widget itself)

The state class also mixes in the view mixin.

**Critical rules:**

- Override `createPresenter()` to instantiate the presenter, passing `this` as the view interface.
- Access state via `this.viewModel.<field>`.
- Call presenter methods via `this.presenter.<method>()`.
- Override `afterViewInit()` for post-render initialization (called after first frame via `addPostFrameCallback`, skipped if the page was disposed before that frame).
- Override `createAnimations()` for animation setup.

```dart
import 'package:flutter/material.dart';
import 'package:hermep/hermep.dart';
import 'example_model.dart';
import 'example_presenter.dart';

mixin ExampleView {
  void showMessage(String message);
}

class ExamplePage extends StatefulWidget {
  ExamplePage({Key? key}) : super(key: key);

  @override
  _ExamplePageState createState() => _ExamplePageState();
}

class _ExamplePageState
    extends HermepPage<ExampleModel, ExamplePresenter, ExamplePage>
    with ExampleView {
  @override
  HermepPresenter createPresenter() => ExamplePresenter(this);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(this.viewModel.title)),
      body: Center(
        child: Text(this.viewModel.counter.toString()),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: this.presenter.onIncrementTap,
        child: Icon(Icons.add),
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

The `HermepPage` manages the full lifecycle automatically in `initState()`:

1. `createPresenter()` — instantiates the presenter
2. `presenter.init()` — initializes model data
3. `viewModel` and `presenter` are assigned to the state
4. `createAnimations()` — sets up animation controllers
5. Animation listeners are initialized (`_initAnimations()`)
6. `afterViewInit()` — called after the first frame is rendered (post-frame callback), only if the page is still mounted

On `dispose()`:

1. `presenter.dispose()` — custom cleanup
2. All animation controllers and value notifiers are disposed

## Refreshing the UI

Use `refreshView()` to trigger a `setState()`. This method is available on both the presenter and the page state.

```dart
// From the presenter:
this.refreshView();

// With a callback:
this.refreshView(fn: () {
  // custom setState logic
});

// Skip the refresh entirely:
this.refreshView(force: false);
```

`refreshView()` is a no-op if the widget is not mounted, or if `force` is explicitly `false`. `force: true` behaves like the default (there is no way to refresh an unmounted widget).

## Animations

Hermep provides built-in animation support using `ValueNotifier<bool>` as triggers.

### Step 1: Declare animation fields in the model

`hermep.dart` does not re-export Flutter, so import `package:flutter/widgets.dart` (or `material.dart`) wherever you use `ValueNotifier` / `Animation` (model, presenter, page).

```dart
import 'package:flutter/widgets.dart';
import 'package:hermep/hermep.dart';

class AnimatedModel with HermepModel {
  late ValueNotifier<bool> triggerAnimation;
  late Animation<double> sizeAnimation;
}
```

### Step 2: Initialize the ValueNotifier in the presenter's `init()`

```dart
@override
void init() {
  this.viewModel.triggerAnimation = ValueNotifier(false);
}
```

### Step 3: Set up animations in the page's `createAnimations()`

The page must mix in `TickerProviderStateMixin` for `vsync`.

Map each `ValueNotifier<bool>` to an `AnimationController` in `this.animationControllers`.

```dart
class _AnimatedPageState
    extends HermepPage<AnimatedModel, AnimatedPresenter, AnimatedPage>
    with AnimatedView, TickerProviderStateMixin {

  @override
  void createAnimations() {
    this.animationControllers = {
      this.viewModel.triggerAnimation: AnimationController(
        duration: const Duration(seconds: 2),
        vsync: this,
      ),
    };

    this.viewModel.sizeAnimation = Tween<double>(
      begin: 50,
      end: 300,
    ).animate(this.animationControllers.values.first)
      ..addListener(() => this.refreshView());
  }
}
```

### Step 4: Trigger animations from the presenter

```dart
// Start animation (forward)
this.viewModel.triggerAnimation.value = true;

// Reverse animation
this.viewModel.triggerAnimation.value = false;

// Toggle animation
this.viewModel.triggerAnimation.value = !this.viewModel.triggerAnimation.value;
```

Hermep automatically listens to the `ValueNotifier` and calls `animation.forward()` or `animation.reverse()` accordingly. The listener only fires when the value **changes**: setting `true` while it is already `true` does nothing.

The `ValueNotifier` must be created in the presenter's `init()` (which runs before `createAnimations()`). Notifiers registered in `animationControllers` are disposed together with their controller by Hermep: never dispose them yourself.

### Step 5: Use animation values in `build()`

```dart
Container(
  height: this.viewModel.sizeAnimation.value,
  width: this.viewModel.sizeAnimation.value,
  child: FlutterLogo(),
)
```

## Testing

Hermep pages are fully testable. Access the presenter and model directly from tests.

### Unit Testing (presenter only, no widget)

Create a mock view class implementing the view mixin, then test the presenter directly.

**Limitation**: `refreshView()`, `context` and `mounted` cast `viewInterface` to `HermepPage`, so they throw with a mock view. Unit tests with a mock can cover `init()` and logic that does not refresh the view or read the context; anything calling `refreshView()` must be tested as a widget test.

```dart
class MockExampleView with ExampleView {
  @override
  void showMessage(String message) {}
}

test('should init model', () {
  ExampleView mockView = MockExampleView();
  ExamplePresenter presenter = ExamplePresenter(mockView);
  presenter.init();
  expect(presenter.viewModel.counter, 0);
});
```

### Widget Testing (full integration)

Pump the page, then extract presenter and model from the state:

```dart
late ExamplePresenter presenter;
late ExampleModel model;

Future<void> setup(WidgetTester tester) async {
  await tester.pumpWidget(MaterialApp(home: ExamplePage()));
  await tester.pumpAndSettle();

  final HermepPage<ExampleModel, ExamplePresenter, StatefulWidget> state =
      tester.state(find.byType(ExamplePage));
  presenter = state.presenter;
  model = state.viewModel;
}

testWidgets('should increment counter', (WidgetTester tester) async {
  await setup(tester);
  expect(model.counter, 0);

  // Via UI interaction
  await tester.tap(find.byKey(ValueKey('Increment_Button')));
  await tester.pumpAndSettle();
  expect(model.counter, 1);

  // Via presenter directly
  presenter.onIncrementTap();
  await tester.pump();
  expect(model.counter, 2);
});
```

**Key pattern**: Use `tester.state(find.byType(YourPage))` typed as `HermepPage<YourModel, YourPresenter, StatefulWidget>` to access `.presenter` and `.viewModel`. The page state class is private, so it cannot be named in tests; `StatefulWidget` as the last type argument works for any page. Do not use `dynamic`: it loses type checking.

## API Reference

### `HermepModel` (mixin)

Empty mixin used as a marker for model classes. Declare all state fields with `late`.

### `HermepPresenter<M, I>` (mixin)

| Member                                            | Type           | Description                                    |
| ------------------------------------------------- | -------------- | ---------------------------------------------- |
| `viewModel`                                       | `M`            | The model instance (set in constructor)        |
| `viewInterface`                                   | `I`            | The view mixin instance (set in constructor)   |
| `context`                                         | `BuildContext` | The page's BuildContext (getter)               |
| `mounted`                                         | `bool`         | Whether the page is currently mounted (getter) |
| `init()`                                          | `void`         | Abstract — initialize model data               |
| `dispose()`                                       | `void`         | Abstract — cleanup resources                   |
| `refreshView({bool? force, void Function()? fn})` | `void`         | Triggers setState on the page                  |

### `HermepPage<M, P, W>` (abstract class extending `State<W>`)

| Member                                            | Type                                            | Description                                    |
| ------------------------------------------------- | ----------------------------------------------- | ---------------------------------------------- |
| `viewModel`                                       | `M`                                             | The model instance                             |
| `presenter`                                       | `P`                                             | The presenter instance                         |
| `animationControllers`                            | `Map<ValueNotifier<bool>, AnimationController>` | Animation controllers mapped to triggers       |
| `createPresenter()`                               | `HermepPresenter`                               | Abstract — instantiate the presenter           |
| `createAnimations()`                              | `void`                                          | Override to set up animations (optional)       |
| `afterViewInit()`                                 | `void`                                          | Override for post-first-frame logic (optional) |
| `refreshView({bool? force, void Function()? fn})` | `void`                                          | Triggers setState if mounted                   |
| `disposeAnimationController()`                    | `void`                                          | Manually dispose all animation controllers     |

## Common Mistakes to Avoid

1. **Forgetting to call `refreshView()`** after modifying model state — the UI will not update.
2. **Not initializing model fields in `init()`** — `late` fields will throw if accessed before assignment.
3. **Missing `TickerProviderStateMixin`** when using animations — `vsync: this` requires it.
4. **Putting business logic in the page** — logic belongs in the presenter; the page only handles UI rendering and view interface implementations.
5. **Not passing `this` to the presenter constructor** — the presenter needs the view reference to call view methods.
6. **Passing a mock view to a presenter that calls `refreshView()`/`context`/`mounted`** — these cast the view to `HermepPage` and throw outside a real page.
7. **Disposing a `ValueNotifier` registered in `animationControllers`** — Hermep already disposes it.
8. **Forgetting the third type parameter `W`** — `HermepPage<M, P, W>` requires the StatefulWidget type as the third generic parameter.