import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/theme.dart';
import '../widgets/capybara_painter.dart';
import '../widgets/room_diorama.dart';

class OnboardingScreen extends StatefulWidget {
  final AppController controller;
  const OnboardingScreen({super.key, required this.controller});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  int _comicReveal = 1;
  Timer? _comicTimer;
  String _name = 'Kapi';
  int _miniCountdown = 3;
  Timer? _miniTimer;
  int _roomSlide = 0;

  @override
  void initState() {
    super.initState();
    _comicTimer = Timer.periodic(const Duration(milliseconds: 700), (t) {
      if (!mounted || _step != 0) {
        t.cancel();
        return;
      }
      if (_comicReveal < 5) {
        setState(() => _comicReveal++);
      } else {
        t.cancel();
      }
    });
  }

  @override
  void dispose() {
    _comicTimer?.cancel();
    _miniTimer?.cancel();
    super.dispose();
  }

  void _startMiniFocus() {
    widget.controller.playTapFeedback();
    setState(() {
      _step = 7;
      _miniCountdown = 3;
    });
    _miniTimer?.cancel();
    _miniTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_miniCountdown <= 1) {
        t.cancel();
        setState(() => _step = 8);
      } else {
        setState(() => _miniCountdown--);
      }
    });
  }

  Future<void> _askNickname() async {
    widget.controller.playTapFeedback();
    final tc = TextEditingController(text: _name);
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF282B4B),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: KapiColors.matchaLight, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Give your companion a name',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: tc,
                maxLength: 20,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  prefixText: 'Name   ',
                  prefixStyle: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                  ),
                  filled: true,
                  fillColor: Colors.black54,
                  counterStyle: const TextStyle(color: Colors.white54),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              KapiPillowButton(
                width: 170,
                label: 'Confirm',
                color: KapiColors.yuzuGold,
                shadowColor: KapiColors.yuzuDeep,
                onTap: () {
                  final val = tc.text.trim();
                  if (val.isNotEmpty) {
                    setState(() => _name = val);
                  }
                  Navigator.pop(ctx);
                  setState(() => _step = 4);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: switch (_step) {
        0 => _comicIntro(),
        1 => _welcomeSplash(),
        2 => _dialogueWelcome(),
        3 => _dialogueNickname(),
        4 => _profileReveal(),
        5 => _focusPactIntro(),
        6 => _pactStep1(),
        7 => _pactStep2Countdown(),
        8 => _pactStep2Reward(),
        9 => _pactStep3Tray(),
        10 => _pactStep3Rooms(),
        _ => _finalReady(),
      },
    );
  }

  Widget _comicIntro() {
    final dialogueVisible = _comicReveal >= 5;
    return GestureDetector(
      onTap: () {
        widget.controller.playTapFeedback();
        if (_comicReveal < 5) {
          setState(() => _comicReveal = 5);
        } else {
          setState(() => _step = 1);
        }
      },
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF282A49),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Expanded(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 450),
                    opacity: dialogueVisible ? 0.36 : 1.0,
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      children: [
                        _animatedComicPanel(
                          visible: _comicReveal >= 1,
                          bg: const Color(0xFF393E6F),
                          icon: Icons.laptop_mac_rounded,
                          caption: 'Scrolling late...',
                        ),
                        _animatedComicPanel(
                          visible: _comicReveal >= 2,
                          bg: const Color(0xFF474D82),
                          icon: Icons.notifications_active_rounded,
                          caption: 'Endless noise...',
                        ),
                        _animatedComicPanel(
                          visible: _comicReveal >= 3,
                          bg: const Color(0xFF7FA858),
                          icon: Icons.window_rounded,
                          caption: 'A quiet window?',
                        ),
                        _animatedComicPanel(
                          visible: _comicReveal >= 4,
                          bg: const Color(0xFFE7C79E),
                          icon: Icons.local_cafe_rounded,
                          caption: 'Warm matcha scent!',
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  transitionBuilder: (child, anim) => SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.35),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: anim,
                      curve: Curves.easeOutBack,
                    )),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: dialogueVisible
                      ? Stack(
                          key: const ValueKey('comic_dialogue'),
                          clipBehavior: Clip.none,
                          children: [
                            const Positioned(
                              left: 14,
                              top: -98,
                              child: CapybaraCharacter(
                                skinId: 'cocoa',
                                pose: CapybaraPose.wave,
                                size: 112,
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
                              decoration: BoxDecoration(
                                color: KapiColors.creamPaper,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: KapiColors.inkEspresso,
                                  width: 2.2,
                                ),
                              ),
                              child: const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'OH? What is that?\nA cozy studio opening?',
                                    style: TextStyle(
                                      color: KapiColors.inkEspresso,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      'Tap to continue ▾',
                                      style: TextStyle(
                                        color: KapiColors.yuzuDeep,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              left: 16,
                              top: -16,
                              child: _nameTag('Mysterious Capybara'),
                            ),
                          ],
                        )
                      : const SizedBox(
                          key: ValueKey('comic_wait'),
                          height: 132,
                          child: Center(
                            child: Text(
                              'Tap to reveal...',
                              style: TextStyle(
                                color: Color(0xAAEAE4D6),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _animatedComicPanel({
    required bool visible,
    required Color bg,
    required IconData icon,
    required String caption,
  }) {
    return AnimatedScale(
      scale: visible ? 1.0 : 0.72,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 280),
        child: _comicPanel(bg, icon, caption),
      ),
    );
  }

  Widget _comicPanel(Color bg, IconData icon, String caption) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KapiColors.inkEspresso, width: 2.4),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 42),
          const SizedBox(height: 10),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _welcomeSplash() {
    return SkyBackdrop(
      phase: DayPhase.day,
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                ClipRRect(
                  borderRadius: BorderRadius.circular(34),
                  child: Image.asset(
                    'assets/icon/kapibrew_icon.png',
                    width: 170,
                    height: 170,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'KAPIBREW',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: KapiColors.inkEspresso,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Reclaim your attention. Brew your quiet life.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: KapiColors.inkEspresso,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(flex: 2),
                KapiPillowButton(
                  width: 260,
                  height: 60,
                  label: 'Start New Chapter',
                  onTap: () {
                    widget.controller.playTapFeedback();
                    setState(() => _step = 2);
                  },
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dialogueWelcome() {
    return _dialogueTemplate(
      speaker: 'Mysterious Capybara',
      pose: CapybaraPose.idle,
      text: 'Oh, hey there!\nWelcome to your new quiet corner for work and study.',
      buttonLabel: 'Let’s go!',
      onNext: () => setState(() => _step = 3),
    );
  }

  Widget _dialogueNickname() {
    return _dialogueTemplate(
      speaker: 'Mysterious Capybara',
      pose: CapybaraPose.wave,
      text: 'I will be your focus partner from now on.\nWanna give me a nickname?',
      buttonLabel: 'Choose name...',
      onNext: _askNickname,
    );
  }

  Widget _profileReveal() {
    return Container(
      color: const Color(0xFF282B4B),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.rotate(
                angle: -0.04,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: KapiColors.creamPaper,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: KapiColors.inkEspresso, width: 2.4),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD5EAB6),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: KapiColors.inkEspresso,
                            width: 1.8,
                          ),
                        ),
                        child: const CapybaraCharacter(
                          skinId: 'cocoa',
                          pose: CapybaraPose.idle,
                          size: 86,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Profile',
                              style: TextStyle(
                                color: KapiColors.matchaDeep,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              _name,
                              style: const TextStyle(
                                color: KapiColors.inkEspresso,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Total focus time: 0 min\nFirst met: ${widget.controller.todayIso()}',
                              style: const TextStyle(
                                color: KapiColors.inkCocoa,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 26),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: KapiColors.creamPaper,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  '$_name?\nHehe, you have cozy taste! I love it!',
                  style: const TextStyle(
                    color: KapiColors.inkEspresso,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              KapiPillowButton(
                width: 200,
                label: 'Obviously',
                onTap: () {
                  widget.controller.playTapFeedback();
                  setState(() => _step = 5);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _focusPactIntro() {
    return _dialogueTemplate(
      speaker: _name,
      pose: CapybaraPose.celebrate,
      text: 'Alright, I am your $_name, and we are study partners. Here is our Focus Pact!',
      buttonLabel: 'Show me!',
      onNext: () => setState(() => _step = 6),
    );
  }

  Widget _pactStep1() {
    return Container(
      color: KapiColors.sageFocusBg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Text(
                'Step 1',
                style: TextStyle(
                  color: KapiColors.inkEspresso,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Set a timer and keep noise out. Turn on Deep Focus Mode so I can help block distracting apps.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: KapiColors.inkEspresso,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: KapiColors.creamPaper,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: KapiColors.inkEspresso, width: 2.2),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: KapiColors.oatSurface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Center(
                              child: Text(
                                'Count Up',
                                style: TextStyle(
                                  color: KapiColors.inkCocoa,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: KapiColors.matchaLight,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'Count Down ▾',
                                style: TextStyle(
                                  color: KapiColors.inkEspresso,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      '00:03',
                      style: TextStyle(
                        color: KapiColors.inkEspresso,
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: KapiColors.yuzuGold,
                          width: 2,
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Deep Focus Mode',
                            style: TextStyle(
                              color: KapiColors.inkEspresso,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'READY',
                            style: TextStyle(
                              color: KapiColors.matchaDeep,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              KapiPillowButton(
                width: 190,
                label: 'Try 3s Demo',
                onTap: _startMiniFocus,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pactStep2Countdown() {
    return Container(
      color: KapiColors.sageFocusBg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Text(
                'Step 2',
                style: TextStyle(
                  color: KapiColors.inkEspresso,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'When you focus, I focus on whisking matcha & baking treats right beside you.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: KapiColors.inkEspresso,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              const CapybaraCharacter(
                skinId: 'cocoa',
                pose: CapybaraPose.brew,
                size: 190,
              ),
              const SizedBox(height: 18),
              Text(
                '00:0$_miniCountdown',
                style: const TextStyle(
                  color: KapiColors.inkEspresso,
                  fontSize: 56,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pactStep2Reward() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: KapiColors.sageFocusBg,
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 28),
                const Text(
                  'Look! We made one.\n1 focus session = 1 fresh pastry.\nEnjoy your cozy break!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: KapiColors.inkEspresso,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                const CraftItemArt(tierId: 'matcha_puff', size: 84),
                const SizedBox(height: 6),
                const CapybaraCharacter(
                  skinId: 'cocoa',
                  pose: CapybaraPose.celebrate,
                  size: 165,
                ),
                const Spacer(),
                KapiPillowButton(
                  width: 190,
                  label: 'For me?',
                  onTap: () {
                    widget.controller.playTapFeedback();
                    setState(() => _step = 9);
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pactStep3Tray() {
    return SkyBackdrop(
      phase: DayPhase.day,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  CraftItemArt(tierId: 'iced_matcha', size: 54),
                  CraftItemArt(tierId: 'matcha_puff', size: 54),
                  CraftItemArt(tierId: 'boba_latte', size: 54),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  CraftItemArt(tierId: 'yuzu_tart', size: 54),
                  CraftItemArt(tierId: 'golden_souffle', size: 54),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CurrencyLeafIcon(size: 38),
                  SizedBox(width: 14),
                  Text('+', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                  SizedBox(width: 14),
                  CurrencyYuzuIcon(size: 38),
                ],
              ),
              const SizedBox(height: 22),
              _dialogueBox(
                _name,
                'The longer you stay focused, the fancier treats we bake! Ship your 6-slot Bakery Box to earn Bamboo Leaves and Golden Yuzu.',
              ),
              const SizedBox(height: 24),
              KapiPillowButton(
                width: 190,
                label: 'Awesome!',
                onTap: () {
                  widget.controller.playTapFeedback();
                  setState(() => _step = 10);
                },
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pactStep3Rooms() {
    final presets = [
      const {
        1: 'slot1_oat',
        5: 'slot5_oat',
        4: 'slot4_oat',
        6: 'slot6_oat',
        12: 'slot12_oat',
        13: 'slot13_oat',
      },
      const {
        1: 'slot1_matcha',
        2: 'slot2_matcha',
        3: 'slot3_matcha',
        4: 'slot4_matcha',
        5: 'slot5_matcha',
        6: 'slot6_matcha',
        7: 'slot7_matcha',
        8: 'slot8_matcha',
        12: 'slot12_matcha',
        13: 'slot13_matcha',
      },
      const {
        1: 'slot1_yuzu',
        2: 'slot2_yuzu',
        3: 'slot3_yuzu',
        4: 'slot4_yuzu',
        5: 'slot5_yuzu',
        6: 'slot6_yuzu',
        7: 'slot7_yuzu',
        8: 'slot8_yuzu',
        9: 'slot9_yuzu',
        10: 'slot10_yuzu',
        11: 'slot11_yuzu',
        12: 'slot12_yuzu',
        13: 'slot13_yuzu',
      },
      const {
        1: 'slot1_espresso',
        2: 'slot2_espresso',
        3: 'slot3_espresso',
        4: 'slot4_espresso',
        5: 'slot5_espresso',
        6: 'slot6_espresso',
        7: 'slot7_espresso',
        8: 'slot8_espresso',
        9: 'slot9_espresso',
        10: 'slot10_espresso',
        11: 'slot11_espresso',
        12: 'slot12_espresso',
        13: 'slot13_espresso',
      },
    ];
    final idx = _roomSlide % presets.length;
    return SkyBackdrop(
      phase: idx == 3 ? DayPhase.sunset : DayPhase.day,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: RoomDiorama(
                  phase: idx == 3 ? DayPhase.sunset : DayPhase.day,
                  caseId: idx == 2 ? 'matcha_moss' : 'natural_bamboo',
                  skinId: 'cocoa',
                  equippedDecor: presets[idx],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  presets.length,
                  (i) => GestureDetector(
                    onTap: () => setState(() => _roomSlide = i),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: i == idx ? 20 : 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: i == idx
                            ? KapiColors.creamPaper
                            : Colors.white54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _dialogueBox(
                _name,
                'Spend Leaves & Golden Yuzu to decorate all 13 room slots and unlock cozy Capybara outfits—100% free by focusing!',
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  KapiPillowButton(
                    width: 130,
                    label: 'Next Theme',
                    color: KapiColors.yuzuGold,
                    shadowColor: KapiColors.yuzuDeep,
                    fontSize: 14,
                    onTap: () => setState(() => _roomSlide++),
                  ),
                  const SizedBox(width: 12),
                  KapiPillowButton(
                    width: 150,
                    label: 'Continue',
                    onTap: () {
                      widget.controller.playTapFeedback();
                      setState(() => _step = 11);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _finalReady() {
    return SkyBackdrop(
      phase: DayPhase.sunset,
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CapybaraCharacter(
                  skinId: 'cocoa',
                  pose: CapybaraPose.celebrate,
                  size: 190,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: KapiColors.creamPaper,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: KapiColors.inkEspresso,
                      width: 2,
                    ),
                  ),
                  child: const Text(
                    'What do you say?',
                    style: TextStyle(
                      color: KapiColors.inkEspresso,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 36),
                KapiPillowButton(
                  width: 220,
                  height: 60,
                  label: 'Let’s start',
                  onTap: () => widget.controller.completeOnboarding(_name),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dialogueTemplate({
    required String speaker,
    required CapybaraPose pose,
    required String text,
    required String buttonLabel,
    required VoidCallback onNext,
  }) {
    return SkyBackdrop(
      phase: DayPhase.day,
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(flex: 2),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 14,
                      top: -102,
                      child: CapybaraCharacter(
                        skinId: 'cocoa',
                        pose: pose,
                        size: 112,
                      ),
                    ),
                    _dialogueBox(speaker, text),
                  ],
                ),
                const Spacer(),
                KapiPillowButton(
                  width: 210,
                  label: buttonLabel,
                  onTap: () {
                    widget.controller.playTapFeedback();
                    onNext();
                  },
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dialogueBox(String speaker, String text) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
          decoration: BoxDecoration(
            color: KapiColors.creamPaper,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: KapiColors.inkEspresso, width: 2),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: KapiColors.inkEspresso,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ),
        Positioned(left: 18, top: -15, child: _nameTag(speaker)),
      ],
    );
  }

  Widget _nameTag(String speaker) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: KapiColors.matchaLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KapiColors.inkEspresso, width: 1.8),
      ),
      child: Text(
        speaker,
        style: const TextStyle(
          color: KapiColors.inkEspresso,
          fontSize: 13.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
