# Hermep example

Example app for the [hermep](https://pub.dev/packages/hermep) package.

- `lib/main.dart`: a counter page split into a model, a presenter and a view, with navigation delegated to the view interface.
- `lib/animation/`: a page whose animation is driven by a `ValueNotifier<bool>` toggled from the presenter.

Run it with `flutter run` from this folder.
