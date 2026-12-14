// Public / F-Droid build: no Google Play billing. Same API as the Play build,
// so the rest of the app compiles unchanged. The Support button stays hidden.
import 'package:flutter/foundation.dart';

class SupportService {
  SupportService._();
  static final SupportService instance = SupportService._();

  static const String productId = 'support_pesums';
  static const Duration thanksFor = Duration(days: 101);

  final ValueNotifier<bool> isSupporter = ValueNotifier(false);
  final ValueNotifier<bool> canShowButton = ValueNotifier(false);
  String get priceText => '';

  Future<void> init() async {}
  Future<void> buy() async {}
}
