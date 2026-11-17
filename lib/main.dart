import 'dart:async';
import 'package:flutter/material.dart';
import 'core/app_controller.dart';
import 'core/theme.dart';
import 'screens/focus_active_screen.dart';
import 'screens/focus_setup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'widgets/capybara_painter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KapibrewApp());
}

class KapibrewApp extends StatefulWidget {
  final AppController? controller;
  final bool skipSplash;
  const KapibrewApp({super.key, this.controller, this.skipSplash = false});

  @override
  State<KapibrewApp> createState() => _KapibrewAppState();
}

class _KapibrewAppState extends State<KapibrewApp> {
  late final AppController _ctrl;
  late final bool _ownsController;
  late bool _splashDone;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _ctrl = widget.controller ?? AppController();
    _splashDone = widget.skipSplash;
    if (!widget.controllerInitialized) {
      _ctrl.initialize();
    }
    if (!widget.skipSplash) {
      Timer(const Duration(milliseconds: 1800), () {
        if (mounted) setState(() => _splashDone = true);
      });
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
          if (!_ctrl.ready || !_splashDone) {
            return const _KapibrewLoadingSplash();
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
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                child: screen,
              ),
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

class _KapibrewLoadingSplash extends StatefulWidget {
  const _KapibrewLoadingSplash();

  @override
  State<_KapibrewLoadingSplash> createState() => _KapibrewLoadingSplashState();
}

class _KapibrewLoadingSplashState extends State<_KapibrewLoadingSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _prog;

  @override
  void initState() {
    super.initState();
    _prog = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1650),
    )..forward();
  }

  @override
  void dispose() {
    _prog.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KapiColors.creamPaper,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CapybaraCharacter(
                  skinId: 'cocoa',
                  pose: CapybaraPose.brew,
                  size: 160,
                ),
                const SizedBox(height: 18),
                const Text(
                  'KAPIBREW',
                  style: TextStyle(
                    color: KapiColors.inkEspresso,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Brewing your cozy studio...',
                  style: TextStyle(
                    color: KapiColors.inkCocoa,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 26),
                AnimatedBuilder(
                  animation: _prog,
                  builder: (_, __) {
                    return Column(
                      children: [
                        Container(
                          width: 220,
                          height: 16,
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            color: KapiColors.oatSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: KapiColors.inkEspresso,
                              width: 2,
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: _prog.value.clamp(0.08, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: KapiColors.matchaMain,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension on KapibrewApp {
  bool get controllerInitialized => controller?.ready ?? false;
}
