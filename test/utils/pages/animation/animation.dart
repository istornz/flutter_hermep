import 'package:material_ui/material_ui.dart';
import 'package:hermep/hermep.dart';

import 'animation_model.dart';
import 'animation_presenter.dart';

mixin AnimationView {}

class AnimationPage extends StatefulWidget {
  const AnimationPage({super.key});

  @override
  State<AnimationPage> createState() => _AnimationPageState();
}

class _AnimationPageState
    extends HermepPage<AnimationModel, AnimationPresenter, AnimationPage>
    with AnimationView, SingleTickerProviderStateMixin {
  late final Animation<double> _size;

  @override
  AnimationPresenter createPresenter() => AnimationPresenter(this);

  @override
  void createAnimations() {
    final controller = registerAnimation(
      model.isBig,
      AnimationController(duration: const Duration(seconds: 2), vsync: this),
    );
    _size = Tween<double>(begin: 50, end: 300).animate(controller);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Animation')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            AnimatedBuilder(
              animation: _size,
              builder: (context, child) => SizedBox.square(
                dimension: _size.value,
                child: child,
              ),
              child: const FlutterLogo(),
            ),
            Text('${model.counter}'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: presenter.onPlusTap,
        child: const Icon(Icons.add),
      ),
    );
  }
}
