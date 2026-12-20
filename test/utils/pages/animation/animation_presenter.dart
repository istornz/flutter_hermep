import 'package:hermep/hermep.dart';

import 'animation.dart';
import 'animation_model.dart';

class AnimationPresenter
    extends HermepPresenter<AnimationModel, AnimationView> {
  AnimationPresenter(AnimationView view) : super(view, AnimationModel());

  @override
  void dispose() {
    model.isBig.dispose();
  }

  void onPlusTap() {
    model.counter++;
    model.isBig.value = !model.isBig.value;
    refreshView();
  }
}
