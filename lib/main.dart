import 'package:flutter/material.dart';
import 'core/app_controller.dart';
import 'core/theme.dart';
import 'screens/focus_active_screen.dart';
import 'screens/focus_setup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KapibrewApp());
}

class KapibrewApp extends StatefulWidget {
  final AppController? controller;
  const KapibrewApp({super.key, this.controller});

  @override
  State<KapibrewApp> createState() => _KapibrewAppState();
}

class _KapibrewAppState extends State<KapibrewApp> {
  late final AppController _ctrl;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _ctrl = widget.controller ?? AppController();
    if (!widget.controllerInitialized) {
      _ctrl.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kapibrew',
      debugShowCheckedModeBanner: false,
      theme: KapiTheme.build(),
      home: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          if (!_ctrl.ready) {
            return const Scaffold(
              backgroundColor: KapiColors.creamPaper,
              body: Center(
                child: CircularProgressIndicator(color: KapiColors.matchaDeep),
              ),
            );
          }

          Widget screen;
          if (!_ctrl.state.onboarded) {
            screen = OnboardingScreen(controller: _ctrl);
          } else {
            screen = switch (_ctrl.phase) {
              ActivePhase.focus => FocusActiveScreen(controller: _ctrl),
              ActivePhase.focusResult => FocusResultScreen(controller: _ctrl),
              ActivePhase.breakSetup => BreakSetupView(controller: _ctrl),
              _ => HomeScreen(controller: _ctrl),
            };
          }

          return Stack(
            children: [
              screen,
              if (_ctrl.toastMessage != null)
                Positioned(
                  top: 52,
                  left: 20,
                  right: 20,
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: KapiColors.inkEspresso,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        _ctrl.toastMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: KapiColors.creamPaper,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

extension on KapibrewApp {
  bool get controllerInitialized => controller?.ready ?? false;
}
