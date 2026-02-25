import 'package:flutter/foundation.dart';

class SharedInputProvider extends ChangeNotifier {
  String _sharedText = '';
  bool _wasLimitExceeded = false;

  String get sharedText => _sharedText;
  bool get wasLimitExceeded => _wasLimitExceeded;

  static const int maxCharacters = 2000;

  void setSharedText(String text) {
    _wasLimitExceeded = false;

    if (text.length > maxCharacters) {
      _sharedText = text.substring(0, maxCharacters);
      _wasLimitExceeded = true;
    } else {
      _sharedText = text;
    }

    notifyListeners();
  }

  void clearSharedText() {
    _sharedText = '';
    _wasLimitExceeded = false;
    notifyListeners();
  }
}
