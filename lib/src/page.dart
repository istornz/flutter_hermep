import 'package:flutter/widgets.dart';
import 'presenter.dart';

/// the view interface to call all view logic
@Deprecated(
  'HermepView is not used by Hermep. '
  'Declare your own view mixin instead. Will be removed in 2.0.0.',
)
abstract class HermepView {}

/// create an MVP (Model-View-Presenter) pattern page
abstract class HermepPage<M, P, W extends StatefulWidget> extends State<W> {
  /// contain all animation controllers mapped with
  /// the value notifier associated to launch/stop the animation
  late Map<ValueNotifier<bool>, AnimationController> animationControllers;

  /// presenter which contain all the logical method to present in the view
  late P presenter;

  /// model which contains all data related to your view
  /// (named `viewModel` for historical reasons, it is the MVP model)
  late M viewModel;

  /// create your presenter inside this method
  HermepPresenter createPresenter();

  /// create all your animations here and assign them to ```animationControllers```
  void createAnimations() {}

  /// called after the first frame of the view was rendered,
  /// only if the page is still mounted at that time
  void afterViewInit() {}

  @override
  void dispose() {
    _disposePage();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _initPage(createPresenter());
    createAnimations();
    _initAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        afterViewInit();
      }
    });
  }

  /// page initializer which creates & assigns the model & presenter
  void _initPage(HermepPresenter presenter) {
    presenter.init();
    viewModel = presenter.viewModel;
    this.presenter = presenter as P;
    animationControllers = {};
  }

  /// init all the animation controllers
  void _initAnimations() {
    animationControllers.forEach((notifier, animation) {
      notifier.addListener(() {
        if (notifier.value) {
          animation.forward();
        } else {
          animation.reverse();
        }
      });
    });
  }

  /// called when page has been disposed
  /// all animation controllers was disposed
  void _disposePage() {
    (presenter as HermepPresenter).dispose();
    disposeAnimationController();
  }

  /// dispose all animation controllers and the value notifiers
  /// registered with them in ```animationControllers```
  void disposeAnimationController() {
    animationControllers.forEach((notifier, animation) {
      notifier.dispose();
      animation.stop();
      animation.dispose();
    });
    animationControllers = {};
  }

  /// refresh the page view (calls `setState`) if the widget is mounted.
  ///
  /// The view is never refreshed when the widget is not mounted.
  /// Pass `force: false` to skip the refresh; `force: true` or `null`
  /// (default) both refresh the view.
  /// `fn` is passed to `setState` and runs before the rebuild.
  void refreshView({bool? force, void Function()? fn}) {
    if (!mounted || (force != null && !force)) {
      return;
    }

    setState(fn ?? () {});
  }
}
