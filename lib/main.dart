import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart'; // uncomment when ready

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Initialise AdMob SDK (prepared — ads not shown yet) ─────────────────
  // MobileAds.instance.initialize();

  runApp(
    // Riverpod scope wraps the entire widget tree.
    const ProviderScope(child: QuickQRApp()),
  );
}
