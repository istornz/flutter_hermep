import 'package:hermep/hermep.dart';

import 'simple.dart';
import 'simple_model.dart';

class SimplePresenter with HermepPresenter<SimpleModel, SimpleView> {
  SimplePresenter(
    SimpleView viewInterface,
  ) {
    viewModel = SimpleModel();
    this.viewInterface = viewInterface;
  }

  @override
  void dispose() {}

  @override
  void init() {
    viewModel.counter = 0;
  }

  void onPlusTap() {
    viewInterface.incrementCounter();
    refreshView();
  }
}
