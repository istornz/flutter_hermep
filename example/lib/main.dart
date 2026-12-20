import 'package:material_ui/material_ui.dart';
import 'package:hermep/hermep.dart';

import 'animation/animation.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hermep Demo',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: const HomePage(),
    );
  }
}

/* MODEL */
class HomeModel with HermepModel {
  int counter = 0;
}

/* PRESENTER */
class HomePresenter extends HermepPresenter<HomeModel, HomeView> {
  HomePresenter(HomeView view) : super(view, HomeModel());

  void onPlusTap() {
    model.counter++;
    refreshView();
  }

  void onAnimationTap() => view.openAnimationPage();
}

/* VIEW INTERFACE */
mixin HomeView {
  void openAnimationPage();
}

/* PAGE */
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends HermepPage<HomeModel, HomePresenter, HomePage>
    with HomeView {
  @override
  HomePresenter createPresenter() => HomePresenter(this);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hermep')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '${model.counter}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              key: const ValueKey('Animation_Button'),
              onPressed: presenter.onAnimationTap,
              child: const Text('Open animation example'),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: presenter.onPlusTap,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void openAnimationPage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AnimationPage()),
    );
  }
}
