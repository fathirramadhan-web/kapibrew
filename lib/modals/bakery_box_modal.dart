import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/theme.dart';
import '../widgets/capybara_painter.dart';

class BakeryBoxModal extends StatelessWidget {
  final AppController controller;
  const BakeryBoxModal({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final l10n = L10n(controller.state.settings.language);
        final tray = controller.state.tray;
        final totalLeaves = tray.fold<int>(0, (sum, e) => sum + e.leavesValue);
        final totalYuzu = tray.fold<int>(0, (sum, e) => sum + e.yuzuValue);

        return Material(
          color: Colors.black54,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7BD8A),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: KapiColors.inkEspresso, width: 3),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x444A3428),
                          offset: Offset(0, 6),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 6,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                      ),
                      itemBuilder: (_, idx) {
                        final item = idx < tray.length ? tray[idx] : null;
                        return Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFD5A572),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: KapiColors.inkCocoa,
                              width: 1.8,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE9C69D),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0x557D6353),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              if (item != null)
                                CraftItemArt(tierId: item.tierId, size: 54),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipPath(
                        clipper: _ZigzagTopClipper(),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(22, 34, 22, 22),
                          decoration: BoxDecoration(
                            color: KapiColors.creamPaper,
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(28),
                            ),
                            border: Border.all(
                              color: KapiColors.inkEspresso,
                              width: 2.2,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                controller.state.companionName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: KapiColors.inkEspresso,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: KapiColors.oatSurface,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      l10n.t('item'),
                                      style: const TextStyle(
                                        color: KapiColors.inkCocoa,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      l10n.t('price'),
                                      style: const TextStyle(
                                        color: KapiColors.inkCocoa,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              _dashedLine(),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxHeight: 200),
                                child: tray.isEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 42),
                                        child: Text(
                                          l10n.t('empty_tray'),
                                          style: const TextStyle(
                                            color: KapiColors.inkCocoa,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      )
                                    : ListView.separated(
                                        shrinkWrap: true,
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                        itemCount: tray.length,
                                        separatorBuilder: (_, __) =>
                                            const SizedBox(height: 8),
                                        itemBuilder: (_, idx) {
                                          final item = tray[idx];
                                          return Row(
                                            children: [
                                              CraftItemArt(
                                                tierId: item.tierId,
                                                size: 32,
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  item.name,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: KapiColors.inkEspresso,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              const CurrencyLeafIcon(size: 16),
                                              const SizedBox(width: 4),
                                              Text(
                                                item.isBurnt ? '--' : '${item.leavesValue}',
                                                style: const TextStyle(
                                                  color: KapiColors.inkEspresso,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              const CurrencyYuzuIcon(size: 16),
                                              const SizedBox(width: 4),
                                              Text(
                                                item.isBurnt ? '--' : '${item.yuzuValue}',
                                                style: const TextStyle(
                                                  color: KapiColors.inkEspresso,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                              ),
                              _dashedLine(),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: KapiColors.oatSurface,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      '${l10n.t('total')}:',
                                      style: const TextStyle(
                                        color: KapiColors.inkEspresso,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const Spacer(),
                                    const CurrencyLeafIcon(size: 20),
                                    const SizedBox(width: 5),
                                    Text(
                                      '$totalLeaves',
                                      style: const TextStyle(
                                        color: KapiColors.inkEspresso,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    const CurrencyYuzuIcon(size: 20),
                                    const SizedBox(width: 5),
                                    Text(
                                      '$totalYuzu',
                                      style: const TextStyle(
                                        color: KapiColors.inkEspresso,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (tray.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                KapiPillowButton(
                                  width: double.infinity,
                                  label: (totalLeaves + totalYuzu) > 0
                                      ? l10n.t('ship_order')
                                      : l10n.t('clear_tray'),
                                  color: (totalLeaves + totalYuzu) > 0
                                      ? KapiColors.matchaLight
                                      : KapiColors.warmSand,
                                  shadowColor: (totalLeaves + totalYuzu) > 0
                                      ? KapiColors.matchaDeep
                                      : KapiColors.inkCocoa,
                                  onTap: () {
                                    controller.shipTray();
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        right: -4,
                        top: -8,
                        child: KapiCloseButton(
                          onTap: () {
                            controller.playTapFeedback();
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
        );
      },
    );
  }

  Widget _dashedLine() {
    return LayoutBuilder(
      builder: (_, c) {
        final count = (c.maxWidth / 10).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(
              width: 5,
              height: 2,
              color: const Color(0x557D6353),
            ),
          ),
        );
      },
    );
  }
}

class _ZigzagTopClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final p = Path()..moveTo(0, 14);
    const step = 22.0;
    var x = 0.0;
    while (x < size.width) {
      p.lineTo(x + step / 2, 0);
      p.lineTo((x + step).clamp(0, size.width), 14);
      x += step;
    }
    p.lineTo(size.width, size.height);
    p.lineTo(0, size.height);
    p.close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
