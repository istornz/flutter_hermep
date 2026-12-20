import 'package:flutter_animate/flutter_animate.dart';
import 'package:hermep/hermep.dart';
import 'package:material_ui/material_ui.dart';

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
    with AnimationView {
  @override
  AnimationPresenter createPresenter() => AnimationPresenter(this);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Animation')),
      body: Center(
        // flutter_animate plays the effect forward when `target` goes to 1
        // and in reverse when it goes back to 0.
        child: const FlutterLogo(size: 50)
            .animate(target: model.isBig ? 1 : 0)
            .scaleXY(end: 6, duration: 1.seconds, curve: Curves.easeInOut),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: presenter.onToggleTap,
        tooltip: 'Toggle size',
        child: const Icon(Icons.swap_vert),
      ),
    );
  }
}
