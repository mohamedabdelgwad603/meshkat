import 'package:flutter/widgets.dart';

// Closes the keyboard by removing focus from the focused text field, used when the user taps outside it.
void dismissKeyboard([PointerDownEvent? _]) => FocusManager.instance.primaryFocus?.unfocus();
