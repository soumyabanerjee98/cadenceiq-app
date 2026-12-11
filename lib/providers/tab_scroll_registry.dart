import 'package:flutter/foundation.dart';

/// Scroll-to-top callbacks for root shell tabs (bottom nav order).
class TabScrollRegistry {
  static const int dashboard = 0;
  static const int activities = 1;
  static const int goals = 2;
  static const int settings = 3;

  static const int _tabCount = 4;

  final List<VoidCallback?> _scrollToTop = List<VoidCallback?>.filled(
    _tabCount,
    null,
  );

  void register(int index, VoidCallback callback) {
    assert(index >= 0 && index < _tabCount);
    _scrollToTop[index] = callback;
  }

  void unregister(int index) {
    assert(index >= 0 && index < _tabCount);
    _scrollToTop[index] = null;
  }

  void invoke(int index) {
    assert(index >= 0 && index < _tabCount);
    _scrollToTop[index]?.call();
  }
}