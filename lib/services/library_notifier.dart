import 'package:flutter/foundation.dart';

/// Global notifier — increment untuk trigger rebuild Library & Profile
final libraryNotifier = ValueNotifier<int>(0);

void notifyLibraryChanged() {
  libraryNotifier.value++;
}