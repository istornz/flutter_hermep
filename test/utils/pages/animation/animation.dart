import 'package:material_ui/material_ui.dart';
import 'package:hermep/hermep.dart';

import 'animation_presenter.dart';
import 'animation_model.dart';

mixin AnimationView {
  void incrementCounter();
}

class AnimationPage extends StatefulWidget {
  const AnimationPage({super.key});

  @override
  State<AnimationPage> createState() => _AnimationPageState();
}

class _AnimationPageState
    extends HermepPage<AnimationModel, AnimationPresenter, AnimationPage>
    with AnimationView, TickerProviderStateMixin {
  @override
  HermepPresenter createPresenter() => AnimationPresenter(this);

  @override
  void afterViewInit() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Test'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'You have pushed the button this many times:',
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 10),
              height: viewModel.animation.value,
              width: viewModel.animation.value,
              child: FlutterLogo(),
            ),
            Text(
              viewModel.counter.toString(),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: presenter.onPlusTap,
        tooltip: 'Increment',
        child: Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }

  @override
  void incrementCounter() {
    viewModel.counter++;
  }

  @override
  void createAnimations() {
    animationControllers = {
      viewModel.triggerAnimation1: AnimationController(
        duration: const Duration(seconds: 2),
        vsync: this,
      )
    };

    viewModel.animation = Tween<double>(
      begin: 50,
      end: 300,
    ).animate(animationControllers.values.first)
      ..addListener(() => refreshView());
  }
}
