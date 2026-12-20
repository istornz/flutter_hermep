import 'package:flutter/foundation.dart';
import 'package:hermep/hermep.dart';

class AnimationModel with HermepModel {
  int counter = 0;
  final ValueNotifier<bool> isBig = ValueNotifier(false);
}
