## 2.0.0

Hermep 2.0 keeps the same page / presenter / model structure with less boilerplate, static types everywhere and presenters testable without a widget.

### Breaking changes

- `HermepPresenter` is now an abstract class: `extends` it and pass the view & model to its constructor. `view` and `model` are `final`.
- `viewModel` is renamed `model`, `viewInterface` is renamed `view`.
- `createPresenter()` returns your presenter type (no more casts).
- `HermepPage<M, P, W>` type parameters are bounded (`M extends HermepModel`, `P extends HermepPresenter<M, Object?>`).
- `refreshView([fn])`: the `force` parameter is removed and `fn` is now positional. `fn` always runs; the page rebuilds only if mounted.
- Animations: `animationControllers` and `disposeAnimationController()` are replaced by `registerAnimation(trigger, controller)`. Hermep disposes the controllers but no longer the triggers: dispose them in the presenter.
- `HermepView` is removed.

### Features

- Presenters can be unit tested with a fake view: without a page, `refreshView()` runs its callback, `mounted` is `false` and `context` throws a `StateError`.
- `init()` and `dispose()` are optional in presenters.
- `registerAnimation()` can be called at any time, accepts any `ValueListenable<bool>` and starts completed if the trigger is already `true`.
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
| `animationControllers = {notifier: controller}` | `registerAnimation(notifier, controller)` |
| `..addListener(() => refreshView())` on animations | `AnimatedBuilder` in `build()` |
| Animation `ValueNotifier`s disposed by Hermep | Dispose them in the presenter's `dispose()` |
| `disposeAnimationController()` | Remove the call |
| `HermepView` | Declare your own view mixin |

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
