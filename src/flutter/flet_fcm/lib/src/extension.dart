import 'package:flet/flet.dart';
import 'package:flutter/widgets.dart';

import 'flet_fcm.dart';

class Extension extends FletExtension {
  @override
  FletService? createService(Control control) {
    switch (control.type) {
      case "FletFCM":
        return FletFCMService(control: control);
      default:
        return null;
    }
  }
}
