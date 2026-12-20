import 'package:flutter/widgets.dart';
import 'package:hermep/hermep.dart';

/// Records how many times each lifecycle hook ran, for the tests.
class LifecycleRecorder {
  int initCount = 0;
  int afterViewInitCount = 0;
  int buildCount = 0;
  int presenterDisposeCount = 0;
}

class LifecycleModel with HermepModel {
  late String label;
}

mixin LifecycleView {}

class LifecyclePresenter with HermepPresenter<LifecycleModel, LifecycleView> {
  LifecyclePresenter(LifecycleView viewInterface, this.recorder) {
    viewModel = LifecycleModel();
    this.viewInterface = viewInterface;
  }

  final LifecycleRecorder recorder;

  @override
  void init() {
    recorder.initCount++;
    viewModel.label = 'initial';
  }

  @override
  void dispose() {
    recorder.presenterDisposeCount++;
  }
}

/// A page without any Material dependency, so it can be built
/// outside of a `MaterialApp` (and outside of a frame).
class LifecyclePage extends StatefulWidget {
  const LifecyclePage({super.key, required this.recorder});

  final LifecycleRecorder recorder;

  @override
  State<LifecyclePage> createState() => LifecyclePageState();
}

class LifecyclePageState
    extends HermepPage<LifecycleModel, LifecyclePresenter, LifecyclePage>
    with LifecycleView {
  @override
  HermepPresenter createPresenter() =>
      LifecyclePresenter(this, widget.recorder);

  @override
  void afterViewInit() {
    widget.recorder.afterViewInitCount++;
  }

  @override
  Widget build(BuildContext context) {
    widget.recorder.buildCount++;
    return Text(viewModel.label, textDirection: TextDirection.ltr);
  }
}
