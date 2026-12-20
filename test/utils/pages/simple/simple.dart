import 'package:material_ui/material_ui.dart';
import 'package:hermep/hermep.dart';

import 'simple_model.dart';
import 'simple_presenter.dart';

mixin SimpleView {
  void showMessage(String message);
}

class SimplePage extends StatefulWidget {
  const SimplePage({super.key});

  @override
  State<SimplePage> createState() => _SimplePageState();
}

class _SimplePageState
    extends HermepPage<SimpleModel, SimplePresenter, SimplePage>
    with SimpleView {
  @override
  SimplePresenter createPresenter() => SimplePresenter(this);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simple')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '${model.counter}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('Increment_Button'),
        onPressed: presenter.onPlusTap,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
