import 'package:material_ui/material_ui.dart';
import 'package:hermep/hermep.dart';

import 'animation.dart';
import 'animation_model.dart';

class AnimationPresenter with HermepPresenter<AnimationModel, AnimationView> {
  AnimationPresenter(
    AnimationView viewInterface,
  ) {
    viewModel = AnimationModel();
    this.viewInterface = viewInterface;
  }

  @override
  void dispose() {}

  @override
  void init() {
    viewModel.triggerAnimation1 = ValueNotifier(false);
    viewModel.counter = 0;
  }

  void onPlusTap() {
    viewInterface.incrementCounter();
    refreshView();
    viewModel.triggerAnimation1.value = !viewModel.triggerAnimation1.value;
  }
}
