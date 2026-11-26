import 'package:flutter/material.dart';
import 'src/buddy/buddy_state.dart';
import 'src/services/ad_service.dart';
import 'src/services/native_bridge.dart';
import 'src/services/preference_service.dart';
import 'src/ui/dashboard_view.dart';
import 'src/ui/legal_consent_dialog.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Core Services
  await PreferenceService.instance.init();
  NativeBridge.instance.initialize();
  await AdService.instance.initialize(
    isPro: PreferenceService.instance.isProUser,
  );

  runApp(const AutoCleanBuddyApp());
}

class AutoCleanBuddyApp extends StatefulWidget {
  const AutoCleanBuddyApp({Key? key}) : super(key: key);

  @override
  State<AutoCleanBuddyApp> createState() => _AutoCleanBuddyAppState();
}

class _AutoCleanBuddyAppState extends State<AutoCleanBuddyApp> {
  late final BuddyState _buddyState;

  @override
  void initState() {
    super.initState();
    _buddyState = BuddyState();
    _buddyState.addListener(() {
      setState(() {});
    });

    // Check First-Launch Legal Consent
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkFirstRunConsent();
    });
  }

  void _checkFirstRunConsent() {
    if (!PreferenceService.instance.hasAcceptedLegalConsent) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => LegalConsentDialog(
          onAccepted: () async {
            await PreferenceService.instance.setLegalConsent(true);
            if (mounted) Navigator.of(ctx).pop();
          },
        ),
      );
    }
  }

  @override
  void dispose() {
    _buddyState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AutoClean Buddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00897B),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00897B),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
        ),
      ),
      themeMode: ThemeMode.system,
      home: DashboardView(buddyState: _buddyState),
    );
  }
}
