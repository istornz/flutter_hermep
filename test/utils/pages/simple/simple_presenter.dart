import 'package:hermep/hermep.dart';

import 'simple.dart';
import 'simple_model.dart';

class SimplePresenter extends HermepPresenter<SimpleModel, SimpleView> {
  SimplePresenter(SimpleView view) : super(view, SimpleModel());

  void onPlusTap() {
    model.counter++;
    refreshView();

    if (model.counter == 3) {
      view.showMessage('Three!');
    }
  }
}
