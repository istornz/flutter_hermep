## 2.0.0-beta.1

Hermep 2.0 keeps the same page / presenter / model structure with less boilerplate, static types everywhere and presenters testable without a widget.

### Breaking changes

- `HermepPresenter` is now an abstract class: `extends` it and pass the view & model to its constructor. `view` and `model` are `final`.
- `viewModel` is renamed `model`, `viewInterface` is renamed `view`.
- `createPresenter()` returns your presenter type (no more casts).
- `HermepPage<M, P, W>` type parameters are bounded (`M extends HermepModel`, `P extends HermepPresenter<M, Object?>`).
- `refreshView([fn])`: the `force` parameter is removed and `fn` is now positional. `fn` always runs; the page rebuilds only if mounted.
- Animation support is removed: `createAnimations()`, `animationControllers` and `disposeAnimationController()` are gone. Use [flutter_animate](https://pub.dev/packages/flutter_animate), the recommended package (see the migration below).
- `HermepView` is removed.

### Features

- Presenters can be unit tested with a fake view: without a page, `refreshView()` runs its callback, `mounted` is `false` and `context` throws a `StateError`.
- `init()` and `dispose()` are optional in presenters.
- `initState()` and `dispose()` are `@mustCallSuper`.

### Migration from 1.x

| 1.x | 2.0 |
| --- | --- |
| `class P with HermepPresenter<M, V>` | `class P extends HermepPresenter<M, V>` |
| Constructor setting `this.viewModel` & `this.viewInterface` | `P(V view) : super(view, M());` |
| `viewModel` | `model` |
| `viewInterface` | `view` |
| Empty `init()` / `dispose()` overrides | Delete them |
| `HermepPresenter createPresenter()` | `P createPresenter()` |
| `refreshView(force: false)` | Remove the call |
| `refreshView(fn: f)` | `refreshView(f)` |
| `ValueNotifier<bool>` animation trigger in the model | A `bool` set by the presenter, followed by `refreshView()` |
| `createAnimations()` + `animationControllers = {notifier: controller}` | `widget.animate(target: model.flag ? 1 : 0).fade()...` with flutter_animate |
| `disposeAnimationController()`, `TickerProviderStateMixin` | Remove them (keep the mixin if the page still owns other `AnimationController`s) |
| `HermepView` | Declare your own view mixin |

#### Animations

Hermep no longer drives animations. Add [flutter_animate](https://pub.dev/packages/flutter_animate) to your app, keep a plain `bool` in the model and bind the animation `target` to it:

```dart
// Model
bool isCoverVisible = false;

// Presenter
model.isCoverVisible = true;
refreshView();

// Page: plays forward when target goes to 1, in reverse when it goes back to 0
cover
    .animate(target: model.isCoverVisible ? 1 : 0)
    .slide(begin: const Offset(0.4, 0), duration: 800.ms, curve: Curves.ease)
    .fade(duration: 800.ms)
```

The page no longer needs a `TickerProviderStateMixin` for these animations, and there are no controllers or notifiers to dispose.

#### Presenters that already extend a class

`HermepPresenter` is no longer a mixin, so `class P extends Base with HermepPresenter<M, V>` does not compile anymore. If `Base` has no constructor, turn it into a mixin and swap the two:

```dart
mixin Base {
  // ...
}

class P extends HermepPresenter<M, V> with Base {
  P(V view) : super(view, M());
}
```

Otherwise, make `Base` extend `HermepPresenter<M, V>` (with `M` and `V` as type parameters of `Base`) and forward the view and model to its constructor.

#### Renaming `viewModel` and `viewInterface` safely

`model` and `view` are common names. A blind find & replace still compiles, but it changes what the code does where a page or presenter already declares something with that name:

```dart
// 1.x
final model = await loader.load();
viewModel.items = model.items;

// After find & replace: the local variable hides the presenter's model,
// so the items are assigned to themselves and the page model never changes.
final model = await loader.load();
model.items = model.items;
```

1. First rename your own fields, local variables and parameters named `model` or `view` in pages and presenters (e.g. `loaded`).
2. Then rename `viewModel` to `model` and `viewInterface` to `view`, only where they refer to Hermep members: a widget with its own `viewModel` field is not concerned.
3. Look for `dynamic` accesses, such as `(state as dynamic).viewModel` in integration tests: the analyzer cannot catch them, they fail at runtime.

## 1.2.8

- Fix `afterViewInit()` being called on a page disposed before its first frame.
- Clarify `refreshView()` documentation (`force: false` skips the refresh).
- Deprecate unused `HermepView` (will be removed in 2.0.0).
- Enable `flutter_lints` and fix all lints in the package, tests and example.
- Add tests for the page lifecycle, `refreshView()`, animations and disposal.
- Add a GitHub Actions CI (format, analyze, test, publish dry-run).
- Exclude repository-only files from the published package (`.pubignore`).
- Align the Flutter SDK constraint with Dart 3 (`>=3.10.0`), add topics & issue tracker, point to the `flutter_hermep` repository.
- Docs: describe Hermep as MVP (Model-View-Presenter) instead of MVVM / MVC, and explain that `viewModel` holds the MVP model.
- Example: open the animation page from the home page, use `colorSchemeSeed`, add tests.

## 1.2.7+1

- Fix static analysis lint (missing type annotation in `HermepPresenter`).

## 1.2.7

- Add `flutter-lib-hermep` AI agent skill (Claude Code, Codex, Gemini CLI...), installable with `npx skills add istornz/hermep`.
- Document the skill usage in README & fix `HermepPage` generics in the README example.
- Upgrade dependencies.

## 1.2.6
- Upgrade dependencies.

## 1.2.5

- Fix comments.
- Do not expose anymore `disposePage()` method.
- Upgrade dependencies.

## 1.2.4

- Convert images to webp.
- Upgrade dependencies.

## 1.2.3

- Upgrade dependencies.

## 1.2.2

- Be able to get mounted value from presenter.
- Upgrade dependencies.

## 1.2.1

- Upgrade dependencies.
- Update README.md links.

## 1.2.0

- Be able to not define `createAnimations()` & `afterViewInit()` methods.
- Change abstract class to mixin.
- Upgrade example Dart sdk to 3.

## 1.1.1

- Add dispose animation method.
- Dependencies upgrade.

## 1.1.0

- Upgrade Dart sdk to 3.

## 1.0.0+1

- Add screenshot logo in pubspec.yaml

## 1.0.0
- Update logo for Hermep & Koby.
- Update README.md.
- Dependencies upgrade.

## 0.1.9
- Add context in presenter

## 0.1.8
- Support Flutter 3
- Dependencies upgrade

## 0.1.7+1
- Expose force & fn callback in refresh view

## 0.1.7
- Automatically refresh the view if widget is mounted
- Can force refresh
- Add a way to pass a callback to set state

## 0.1.6

- Add a way to test Hermep page
- Reorganize test folder
- Improve README.md

## 0.1.5

- Add missing super key

## 0.1.4

- Add after view init method

## 0.1.3

- Support page arguments

## 0.1.2

- Upgrade README.md

## 0.1.1

- Upgrade README.md

## 0.1.0

- Initial release
