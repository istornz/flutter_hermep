<p align="center">
  <img src="https://raw.githubusercontent.com/istornz/flutter_hermep/master/images/hermep.webp?raw=true"/>
</p>
<br />

<div align="center" style="display: flex;align-items: center;justify-content: center;">
  <a href="https://pub.dev/packages/hermep"><img src="https://img.shields.io/pub/points/hermep?style=for-the-badge" style="margin-right: 10px" /></a>
  <a href="https://pub.dev/packages/hermep"><img src="https://img.shields.io/pub/likes/hermep?style=for-the-badge" style="margin-right: 10px" /></a>
  <a href="https://pub.dev/packages/hermep"><img src="https://img.shields.io/pub/v/hermep?style=for-the-badge" style="margin-right: 10px" /></a>
  <a href="https://github.com/istornz/flutter_hermep"><img src="https://img.shields.io/github/stars/istornz/flutter_hermep?style=for-the-badge" /></a>
</div>
<br />

<div align="center">
  <a href="https://radion-app.com" target="_blank" alt="Radion - Ultimate gaming app">
    <img src="https://raw.githubusercontent.com/istornz/flutter_hermep/master/images/radion.webp?raw=true" width="600px" alt="Radion banner - Ultimate gaming app" />
  </a>
</div>
<br />

An **MVP** (Model-View-Presenter) state management library which gives you **full access** to the widget state.

## 🧐 What is it ?

Hermep provides a way to create an **MVP** page structure and gives you **full access** to the widget state. Coding & testing will be easier 😇

- **Model**: a plain data container holding the page state.
- **View**: your page `State`, which renders the model and implements a view interface (navigation, dialogs, snackbars...).
- **Presenter**: the business logic. It updates the model, calls `refreshView()` and talks to the view through its interface.

To summarize it's just a **very simple wrapper** to split your code logic 😎

> Upgrading from 1.x? Follow the [migration guide](https://github.com/istornz/flutter_hermep/blob/master/CHANGELOG.md#200).

## 👻 Getting started

- Create a **model** file `<your_class>_model.dart`

```dart
class YourClassModel with HermepModel {
  int counter = 0;
}
```

- Create the **presenter** file `<your_class>_presenter.dart`.

```dart
class YourClassPresenter extends HermepPresenter<YourClassModel, YourClassView> {
  YourClassPresenter(YourClassView view) : super(view, YourClassModel());

  void onPlusTap() {
    model.counter++;
    refreshView();

    if (model.counter == 10) {
      view.showMessage('Well done!');
    }
  }
}
```

- Create the **page** file `<your_class>.dart`.

```dart
mixin YourClassView {
  void showMessage(String message);
}

class YourClassPage extends StatefulWidget {
  const YourClassPage({super.key});

  @override
  State<YourClassPage> createState() => _YourClassPageState();
}

class _YourClassPageState
    extends HermepPage<YourClassModel, YourClassPresenter, YourClassPage>
    with YourClassView {
  @override
  YourClassPresenter createPresenter() => YourClassPresenter(this);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: presenter.onPlusTap,
      child: Text('${model.counter}'),
    );
  }

  @override
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
```

## 🔄 Lifecycle

| Member | Where | When |
| --- | --- | --- |
| `init()` | presenter | Once, when the page is created (before the first build). |
| `createAnimations()` | page | Once, right after `init()`. |
| `afterViewInit()` | page | Once, after the first frame (skipped if the page was already disposed). |
| `dispose()` | presenter | Once, when the page is disposed. |
| `refreshView([fn])` | both | Runs `fn`, then rebuilds the page if it is mounted. |

`init()` runs during `initState`: read inherited widgets (`Theme.of`, `MediaQuery.of`...) in `afterViewInit()` or `build()` instead. The page is a regular `State`, so you can still override `didUpdateWidget` or `didChangeDependencies` (call `super`) and forward what you need to the presenter.

## 💫 Animations

Yes you can use **animations** with Hermep and it's very easy !

- In your **model**, add a `ValueNotifier<bool>` used to trigger the animation.

```dart
class YourClassModel with HermepModel {
  final ValueNotifier<bool> isBig = ValueNotifier(false);
}
```

- In your **page** (with a `TickerProviderStateMixin`), register the controller in `createAnimations()`. Hermep plays it forward when the trigger becomes `true`, in reverse when it becomes `false`, and disposes it with the page.

```dart
late final Animation<double> size;

@override
void createAnimations() {
  final controller = registerAnimation(
    model.isBig,
    AnimationController(duration: const Duration(seconds: 1), vsync: this),
  );
  size = Tween<double>(begin: 50, end: 300).animate(controller);
}

// In build(), only rebuild what moves:
AnimatedBuilder(
  animation: size,
  builder: (context, child) => SizedBox.square(dimension: size.value, child: child),
  child: const FlutterLogo(),
)
```

- In your **presenter**, just **set the value notifier** 🎉, and dispose it since the presenter owns the model.

```dart
void onToggleTap() => model.isBig.value = !model.isBig.value;

@override
void dispose() => model.isBig.dispose();
```

## ✅ Testing

**Presenter unit tests**: give the presenter a fake view, no widget needed. `refreshView()` still runs its callback, `mounted` is `false` and `context` throws.

```dart
class FakeYourClassView with YourClassView {
  final messages = <String>[];

  @override
  void showMessage(String message) => messages.add(message);
}

test('shows a message at 10', () {
  final view = FakeYourClassView();
  final presenter = YourClassPresenter(view)..init();

  for (var i = 0; i < 10; i++) {
    presenter.onPlusTap();
  }

  expect(presenter.model.counter, 10);
  expect(view.messages, ['Well done!']);
});
```

**Widget tests**: get the **presenter** & **model** instances directly from the page.

```dart
final HermepPage<YourClassModel, YourClassPresenter, StatefulWidget> state =
    tester.state(find.byType(YourClassPage));
final YourClassPresenter presenter = state.presenter;
final YourClassModel model = state.model;
```

Your page state class is private, so read it through `HermepPage`: give your model & presenter types, and `StatefulWidget` as the last type. Everything stays statically typed, no `dynamic` needed.

You can now check all your **model data** & **trigger** some functions from your presenter in your test 🚀.

## 🤖 Use Hermep with AI coding agents

This repository ships a ready-to-use **agent skill** ([`.agents/skills/flutter-lib-hermep`](https://github.com/istornz/flutter_hermep/tree/master/.agents/skills/flutter-lib-hermep/SKILL.md)). It teaches your AI coding agent how Hermep works (page / presenter / model structure, lifecycle, animations, testing, common mistakes) so it generates correct code on the first try.

It follows the open `SKILL.md` format, so it works with **Codex**, **Gemini CLI**, **Claude Code** and any other agent supporting [Agent Skills](https://agentskills.io). For agents without skill support (Cursor, Copilot, Aider...), see [below](#agents-without-skill-support).

### Install the skill

From the root of **your** Flutter project (`flutter pub add hermep` first):

```bash
npx skills add istornz/flutter_hermep
```

This uses the [skills CLI](https://skills.sh) which detects your agents and installs the skill in the right folder for each of them. Run `npx skills update` to get the latest version later. Set `DISABLE_TELEMETRY=1` to opt out of anonymous install telemetry.

<details>
<summary>Manual installation (without Node.js)</summary>

```bash
mkdir -p .agents/skills/flutter-lib-hermep
curl -o .agents/skills/flutter-lib-hermep/SKILL.md \
  https://raw.githubusercontent.com/istornz/flutter_hermep/master/.agents/skills/flutter-lib-hermep/SKILL.md
```

| Agent | Project folder | Notes |
| --- | --- | --- |
| **Codex** | `.agents/skills/` | Covered by the command above. |
| **Gemini CLI** | `.agents/skills/` or `.gemini/skills/` | Covered by the command above. |
| **Claude Code** | `.claude/skills/` | Link it: `mkdir -p .claude/skills && ln -s ../../.agents/skills/flutter-lib-hermep .claude/skills/flutter-lib-hermep` (or copy the folder). |

Each agent also supports a user-level folder (for example `~/.agents/skills/`, `~/.gemini/skills/` or `~/.claude/skills/`) to make the skill available in **all** your projects.

</details>

Commit the installed files so your whole team benefits from them.

### Use it

Just ask your agent in natural language, naming the skill. Most agents also load it automatically when your request is about Hermep, and you can invoke it explicitly (`$flutter-lib-hermep` in Codex, `/flutter-lib-hermep` in Claude Code, `/skills` to list it in Gemini CLI):

```text
Apply Hermep in my project, based on the flutter-lib-hermep skill.
Convert lib/pages/profile_page.dart to the Hermep page / presenter / model structure.
```

```text
Using the flutter-lib-hermep skill, create a new "settings" page with a
presenter, a model and a widget test that checks the model after a tap.
```

```text
Add a fade-in animation to my Hermep login page, following the flutter-lib-hermep skill.
```

### Agents without skill support

The skill is a plain Markdown file. If your tool has no skill system, reference it from its instructions file (`AGENTS.md`, `GEMINI.md`, `CLAUDE.md`, `.cursor/rules`, `.github/copilot-instructions.md`...):

```md
This project uses the Hermep MVP library. Before creating or editing a page,
read and follow `.agents/skills/flutter-lib-hermep/SKILL.md`.
```

Or simply paste the content of `SKILL.md` in your prompt.

## Psst 🤫 !

<p align="center">
  <img src="https://raw.githubusercontent.com/istornz/flutter_hermep/master/images/koby.webp?raw=true" />
</p>

You can use Hermep with [Koby for VSCode](https://marketplace.visualstudio.com/items?itemName=istornz.koby) to generate **all needed files** (presenter, model & page) with 2 clicks 🤩.

## 👥 Contributions

Contributions are welcome. Contribute by creating a PR or create an issue 🎉.
