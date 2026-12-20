part of '../hermep.dart';

/// The view of a page: the [State] of your [StatefulWidget].
///
/// `M` is the model type, `P` the presenter type and `W` the widget type.
abstract class HermepPage<
    M extends HermepModel,
    P extends HermepPresenter<M, Object?>,
    W extends StatefulWidget> extends State<W> {
  /// The presenter, created by [createPresenter].
  late final P presenter;

  /// The page state, owned by the [presenter].
  M get model => presenter.model;

  /// Creates the presenter of this page, usually passing `this` as its view.
  P createPresenter();

  /// Called after the first frame of the page was rendered, only if the page
  /// is still mounted at that time.
  void afterViewInit() {}

  @override
  @mustCallSuper
  void initState() {
    super.initState();
    presenter = createPresenter().._page = this;
    presenter.init();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        afterViewInit();
      }
    });
  }

  @override
  @mustCallSuper
  void dispose() {
    presenter
      ..dispose()
      .._page = null;
    super.dispose();
  }

  /// Runs [fn] then rebuilds the page, like [setState].
  ///
  /// When the page is not mounted, [fn] still runs but nothing is rebuilt.
  void refreshView([VoidCallback? fn]) {
    if (mounted) {
      setState(fn ?? _noop);
    } else {
      fn?.call();
    }
  }

  static void _noop() {}
}
