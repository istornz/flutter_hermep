part of '../hermep.dart';

/// Holds the logic of a page: updates the [model], refreshes the view and
/// talks to it through its [view] interface.
///
/// `M` is the model type and `V` the view interface (usually a mixin
/// implemented by the page state).
abstract class HermepPresenter<M extends HermepModel, V> {
  /// Creates a presenter for the given [view] and [model].
  HermepPresenter(this.view, this.model);

  /// The view interface, used to ask the page for view-only actions
  /// (navigation, dialogs, snackbars...).
  final V view;

  /// The page state.
  final M model;

  /// The page this presenter is attached to, set by [HermepPage].
  HermepPage<HermepModel, HermepPresenter<HermepModel, Object?>,
      StatefulWidget>? _page;

  /// Called once when the page is created, before its first build.
  void init() {}

  /// Called once when the page is disposed.
  void dispose() {}

  /// Whether the page is attached and mounted.
  bool get mounted => _page?.mounted ?? false;

  /// The page [BuildContext].
  ///
  /// Throws a [StateError] when the presenter is not attached to a page
  /// (for example in a unit test with a mock view, or after dispose).
  BuildContext get context {
    final page = _page;
    if (page == null) {
      throw StateError('$runtimeType is not attached to a HermepPage.');
    }
    return page.context;
  }

  /// Runs [fn] then rebuilds the page if it is mounted.
  ///
  /// See [HermepPage.refreshView].
  void refreshView([VoidCallback? fn]) {
    final page = _page;
    if (page == null) {
      fn?.call();
    } else {
      page.refreshView(fn);
    }
  }
}
