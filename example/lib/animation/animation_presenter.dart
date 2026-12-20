import 'package:hermep/hermep.dart';

import 'animation.dart';
import 'animation_model.dart';

class AnimationPresenter
    extends HermepPresenter<AnimationModel, AnimationView> {
  AnimationPresenter(AnimationView view) : super(view, AnimationModel());

  @override
  void dispose() {
    // The presenter created the trigger, so it disposes it.
    model.isBig.dispose();
  }

  void onToggleTap() {
    model.isBig.value = !model.isBig.value;
  }
}
