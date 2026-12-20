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
      home: HomePage(),
    );
  }
}

/* MODEL */
class HomeModel with HermepModel {
  late int counter;
}

/* PRESENTER */
class HomePresenter with HermepPresenter<HomeModel, HomeView> {
  HomePresenter(
    HomeView viewInterface,
  ) {
    viewModel = HomeModel();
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

  void onAnimationTap() {
    viewInterface.openAnimationPage();
  }
}

/* PAGE VIEW */
mixin HomeView {
  void incrementCounter();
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
  HermepPresenter createPresenter() => HomePresenter(this);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hermep'),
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
        child: Icon(Icons.add),
      ),
    );
  }

  @override
  void incrementCounter() {
    viewModel.counter++;
  }

  @override
  void openAnimationPage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AnimationPage()),
    );
  }
}
