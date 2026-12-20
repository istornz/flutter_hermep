import 'package:hermep/hermep.dart';

import 'animation.dart';
import 'animation_model.dart';

class AnimationPresenter
    extends HermepPresenter<AnimationModel, AnimationView> {
  AnimationPresenter(AnimationView view) : super(view, AnimationModel());

  void onToggleTap() {
    model.isBig = !model.isBig;
    refreshView();
  }
}
