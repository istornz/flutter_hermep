import 'package:flutter/widgets.dart';

import 'page.dart';

/// contain the data logic & present it to view
mixin HermepPresenter<M, I> {
  late M viewModel;
  late I viewInterface;

  HermepPage get _hermepViewInterface => (viewInterface as HermepPage);

  /// initialize data
  void init();

  /// dispose the presenter
  void dispose();

  /// get page context
  BuildContext get context => _hermepViewInterface.context;

  /// get page mounted
  bool get mounted => _hermepViewInterface.mounted;

  /// refresh the view, see [HermepPage.refreshView]
  void refreshView({bool? force, void Function()? fn}) {
    _hermepViewInterface.refreshView(
      force: force,
      fn: fn,
    );
  }
}
