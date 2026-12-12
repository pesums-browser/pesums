import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const String _pinStorageKey = 'vx_p91';
const int _autoLockSeconds = 60;

class PinLockController {
final ValueNotifier<bool> lockState = ValueNotifier<bool>(false);

  static final PinLockController _instance = PinLockController._internal();
  factory PinLockController() => _instance;
  PinLockController._internal();

  static const _secureStorage = FlutterSecureStorage();

  // Stopwatch-based — immune to device clock manipulation
  // Anyone changes device time to past/future: stopwatch keeps counting real elapsed ms
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _lockTimer;

  // Locked by default on every cold start / force stop
  // Never persisted — app killed = locked. Period.
  bool _isUnlocked = false;

  bool get isUnlocked {
    if (!_isUnlocked) return false;
    // Double-check elapsed even if timer somehow didn't fire
    if (_stopwatch.elapsed.inSeconds >= _autoLockSeconds) {
      _lock();
      return false;
    }
    return true;
  }

  Future<bool> hasPinSet() async {
    final pin = await _secureStorage.read(key: _pinStorageKey);
    return pin != null && pin.isNotEmpty;
  }

  Future<void> setPin(String pin) async {
    await _secureStorage.write(key: _pinStorageKey, value: pin);
  }

  Future<bool> verifyPin(String input) async {
    final stored = await _secureStorage.read(key: _pinStorageKey);
    if (stored == null) return false;
    final correct = stored == input;
    if (correct) _unlock();
    return correct;
  }

void _lock() {
  _isUnlocked = false;
  _stopwatch.stop();
  _stopwatch.reset();
  _lockTimer?.cancel();
  _lockTimer = null;
  lockState.value = true; // notify listeners
}

void _unlock() {
  _isUnlocked = true;
  lockState.value = false;
  _stopwatch.reset();
  _stopwatch.start();
  _lockTimer?.cancel();
  _lockTimer = Timer(const Duration(seconds: _autoLockSeconds), _lock);
}
  // Call on app resume to recheck elapsed
  void checkAutoLock() {
    if (_isUnlocked &&
        _stopwatch.elapsed.inSeconds >= _autoLockSeconds) {
      _lock();
    }
  }

  // Call when user manually locks
  void forceLock() => _lock();

  // Remaining seconds before auto-lock (for UI display if needed)
  int get secondsRemaining {
    if (!_isUnlocked) return 0;
    final elapsed = _stopwatch.elapsed.inSeconds;
    final remaining = _autoLockSeconds - elapsed;
    return remaining < 0 ? 0 : remaining;
  }
}