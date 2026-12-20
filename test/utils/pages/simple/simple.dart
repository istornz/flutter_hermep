/* PAGE VIEW */
import 'package:material_ui/material_ui.dart';
import 'package:hermep/hermep.dart';

import 'simple_model.dart';
import 'simple_presenter.dart';

mixin SimpleView {
  void incrementCounter();
}

/* PAGE */
class SimplePage extends StatefulWidget {
  const SimplePage({super.key});

  @override
  State<SimplePage> createState() => _SimplePageState();
}

class _SimplePageState
    extends HermepPage<SimpleModel, SimplePresenter, SimplePage>
    with SimpleView {
  @override
  void createAnimations() {}

  @override
  void afterViewInit() {}

  @override
  HermepPresenter createPresenter() => SimplePresenter(this);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Simple'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'You have pushed the button this many times:',
            ),
            Text(
              viewModel.counter.toString(),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        key: ValueKey('Increment_Button'),
        onPressed: presenter.onPlusTap,
        tooltip: 'Increment',
        child: Icon(Icons.add),
      ),
    );
  }

  @override
  void incrementCounter() {
    viewModel.counter++;
    refreshView();
  }
}
