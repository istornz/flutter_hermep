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

  final List<VoidCallback> _animationDisposers = [];

  /// Creates the presenter of this page, usually passing `this` as its view.
  P createPresenter();

  /// Called once after the presenter is initialized: register your
  /// animations here with [registerAnimation].
  void createAnimations() {}

  /// Called after the first frame of the page was rendered, only if the page
  /// is still mounted at that time.
  void afterViewInit() {}

  @override
  @mustCallSuper
  void initState() {
    super.initState();
    presenter = createPresenter().._page = this;
    presenter.init();
    createAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        afterViewInit();
      }
    });
  }

  @override
  @mustCallSuper
  void dispose() {
    for (final disposeAnimation in _animationDisposers) {
      disposeAnimation();
    }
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

  /// Plays [controller] forward when [trigger] becomes `true` and in reverse
  /// when it becomes `false`, then returns [controller].
  ///
  /// The controller starts completed if [trigger] is already `true`.
  /// Hermep disposes the controller with the page; the trigger belongs to
  /// whoever created it (usually the presenter, which disposes it).
  AnimationController registerAnimation(
    ValueListenable<bool> trigger,
    AnimationController controller,
  ) {
    void onTriggerChanged() {
      if (trigger.value) {
        controller.forward();
      } else {
        controller.reverse();
      }
    }

    if (trigger.value) {
      controller.value = controller.upperBound;
    }
    trigger.addListener(onTriggerChanged);
    _animationDisposers.add(() {
      trigger.removeListener(onTriggerChanged);
      controller.dispose();
    });
    return controller;
  }

  static void _noop() {}
}
