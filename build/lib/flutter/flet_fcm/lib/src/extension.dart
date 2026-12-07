import 'package:flet/flet.dart';
import 'package:flutter/widgets.dart';

import 'flet_fcm.dart';

class Extension extends FletExtension {
  @override
  Widget? createWidget(Key? key, Control control) {
    switch (control.type) {
      case "FletFcm":
        return FletFcmControl(control: control);
      default:
        return null;
    }
  }
}
