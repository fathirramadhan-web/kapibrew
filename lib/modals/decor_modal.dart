import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/capybara_painter.dart';
import '../widgets/room_diorama.dart';

class DecorStudioModal extends StatefulWidget {
  final AppController controller;
  const DecorStudioModal({super.key, required this.controller});

  @override
  State<DecorStudioModal> createState() => _DecorStudioModalState();
}

class _DecorStudioModalState extends State<DecorStudioModal> {
  int _tabIndex = 0;
  int _selectedSlot = 1;
  String? _selectedDecorId;
  String? _selectedCaseId;
  String? _selectedSkinId;

  @override
  void initState() {
    super.initState();
    _syncSelectedForSlot(_selectedSlot);
    _selectedCaseId = widget.controller.state.activeCase;
    _selectedSkinId = widget.controller.state.activeSkin;
  }

  void _syncSelectedForSlot(int slot) {
    final eq = widget.controller.state.equippedDecor[slot];
    if (eq != null) {
      _selectedDecorId = eq;
      return;
    }
    final list = widget.controller.catalog.decorItems
        .where((e) => e.slot == slot)
        .toList();
    _selectedDecorId = list.isNotEmpty ? list.first.id : null;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final state = ctrl.state;
        final l10n = L10n(state.settings.language);
        final phase = phaseForHour(DateTime.now().hour);

        final effectiveDecor = Map<int, String>.from(state.equippedDecor);
        if (ctrl.isInPreview && ctrl.previewSlot != null && ctrl.previewItemId != null) {
          effectiveDecor[ctrl.previewSlot!] = ctrl.previewItemId!;
        }
        final effectiveCase = ctrl.previewCaseId ?? state.activeCase;
        final effectiveSkin = ctrl.previewSkinId ?? state.activeSkin;

        if (ctrl.isInPreview) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: SkyBackdrop(
              phase: phase,
              child: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _currencyBadge(
                            const CurrencyLeafIcon(size: 20),
                            state.leaves,
                          ),
                          const SizedBox(width: 8),
                          _currencyBadge(
                            const CurrencyYuzuIcon(size: 20),
                            state.yuzu,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                      decoration: BoxDecoration(
                        color: KapiColors.creamPaper,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: KapiColors.inkEspresso, width: 2),
                      ),
                      child: const Text(
                        'Lovely!',
                        style: TextStyle(
                          color: KapiColors.inkEspresso,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: RoomDiorama(
                          phase: phase,
                          caseId: effectiveCase,
                          skinId: effectiveSkin,
                          equippedDecor: effectiveDecor,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 36),
                      child: KapiPillowButton(
                        width: 220,
                        label: l10n.t('close_preview'),
                        color: KapiColors.coralMain,
                        shadowColor: KapiColors.coralDeep,
                        textColor: Colors.white,
                        onTap: ctrl.closeDecorPreview,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SkyBackdrop(
            phase: phase,
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _currencyBadge(const CurrencyLeafIcon(size: 20), state.leaves),
                        const SizedBox(width: 8),
                        _currencyBadge(const CurrencyYuzuIcon(size: 20), state.yuzu),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: RoomDiorama(
                        phase: phase,
                        caseId: effectiveCase,
                        skinId: effectiveSkin,
                        equippedDecor: effectiveDecor,
                        showPins: _tabIndex == 0,
                        selectedSlot: _selectedSlot,
                        zoomOnCompanion: _tabIndex == 2,
                        onSelectSlot: (slot) {
                          ctrl.playTapFeedback();
                          setState(() {
                            _tabIndex = 0;
                            _selectedSlot = slot;
                            _syncSelectedForSlot(slot);
                          });
                        },
                      ),
                    ),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                        decoration: const BoxDecoration(
                          color: KapiColors.creamPaper,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                          border: Border(
                            top: BorderSide(color: KapiColors.inkEspresso, width: 2.5),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: KapiColors.oatSurface,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Row(
                                children: [
                                  _tabPill(0, l10n.t('decoration')),
                                  _tabPill(1, l10n.t('case')),
                                  _tabPill(2, l10n.t('companions')),
                                ],
                              ),
                            ),
                            if (_tabIndex == 0) ...[
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 36,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: 13,
                                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                                  itemBuilder: (_, idx) {
                                    final slot = idx + 1;
                                    final active = slot == _selectedSlot;
                                    return GestureDetector(
                                      onTap: () {
                                        ctrl.playTapFeedback();
                                        setState(() {
                                          _selectedSlot = slot;
                                          _syncSelectedForSlot(slot);
                                        });
                                      },
                                      child: Container(
                                        width: 36,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: active
                                              ? KapiColors.matchaLight
                                              : KapiColors.oatSurface,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: active
                                                ? KapiColors.inkEspresso
                                                : Colors.transparent,
                                            width: 1.8,
                                          ),
                                        ),
                                        child: Text(
                                          '$slot',
                                          style: TextStyle(
                                            color: KapiColors.inkEspresso,
                                            fontWeight: active
                                                ? FontWeight.w900
                                                : FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 150,
                              child: _buildItemCarousel(ctrl, state),
                            ),
                            const SizedBox(height: 12),
                            _buildActionRow(ctrl, state, l10n),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 16,
                        top: -18,
                        child: KapiCloseButton(
                          onTap: () {
                            ctrl.playTapFeedback();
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
        );
      },
    );
  }

  Widget _currencyBadge(Widget icon, int amount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: KapiColors.creamPaper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: KapiColors.inkEspresso, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 6),
          Text(
            '$amount',
            style: const TextStyle(
              color: KapiColors.inkEspresso,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabPill(int index, String label) {
    final active = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          widget.controller.playTapFeedback();
          setState(() => _tabIndex = index);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? KapiColors.inkCocoa : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : KapiColors.inkEspresso,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemCarousel(AppController ctrl, AppState state) {
    if (_tabIndex == 0) {
      final items = ctrl.catalog.decorItems
          .where((e) => e.slot == _selectedSlot)
          .toList();
      return ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, idx) {
          final item = items[idx];
          final owned = state.unlockedDecor.contains(item.id);
          final equipped = state.equippedDecor[_selectedSlot] == item.id;
          final selected = _selectedDecorId == item.id;
          return _itemCard(
            title: item.name,
            owned: owned,
            equipped: equipped,
            selected: selected,
            currency: item.currency,
            price: item.price,
            previewIcon: _decorSwatch(item.themeKey),
            onTap: () {
              ctrl.playTapFeedback();
              setState(() => _selectedDecorId = item.id);
            },
          );
        },
      );
    }

    if (_tabIndex == 1) {
      final cases = ctrl.catalog.caseStyles;
      return ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cases.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, idx) {
          final item = cases[idx];
          final owned = state.unlockedCases.contains(item.id);
          final equipped = state.activeCase == item.id;
          final selected = _selectedCaseId == item.id;
          return _itemCard(
            title: item.name,
            owned: owned,
            equipped: equipped,
            selected: selected,
            currency: item.currency,
            price: item.price,
            previewIcon: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: _swatchColor(item.themeKey),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: KapiColors.inkEspresso, width: 2.2),
              ),
              child: Center(
                child: Container(
                  width: 34,
                  height: 36,
                  color: KapiColors.creamPaper,
                ),
              ),
            ),
            onTap: () {
              ctrl.playTapFeedback();
              setState(() => _selectedCaseId = item.id);
            },
          );
        },
      );
    }

    final skins = ctrl.catalog.companionSkins;
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: skins.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, idx) {
        final skin = skins[idx];
        final owned = state.unlockedSkins.contains(skin.id);
        final equipped = state.activeSkin == skin.id;
        final selected = _selectedSkinId == skin.id;
        return _itemCard(
          title: skin.name,
          owned: owned,
          equipped: equipped,
          selected: selected,
          currency: skin.currency,
          price: skin.price,
          previewIcon: CapybaraCharacter(
            skinId: skin.id,
            pose: CapybaraPose.idle,
            size: 62,
            animate: false,
          ),
          onTap: () {
            ctrl.playTapFeedback();
            setState(() => _selectedSkinId = skin.id);
          },
        );
      },
    );
  }

  Widget _decorSwatch(String themeKey) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: _swatchColor(themeKey),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KapiColors.inkEspresso, width: 2),
      ),
      child: Icon(
        Icons.chair_rounded,
        color: KapiColors.inkEspresso,
        size: 28,
      ),
    );
  }

  Color _swatchColor(String key) {
    return switch (key) {
      'matcha' => KapiColors.matchaLight,
      'blueberry' => const Color(0xFF9DB8E6),
      'yuzu' => KapiColors.yuzuGold,
      'sakura' => const Color(0xFFF2C2C7),
      'espresso' => const Color(0xFF997969),
      _ => const Color(0xFFEFD9B6),
    };
  }

  Widget _itemCard({
    required String title,
    required bool owned,
    required bool equipped,
    required bool selected,
    required CurrencyKind currency,
    required int price,
    required Widget previewIcon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 122,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEDF4D6) : KapiColors.oatSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? KapiColors.matchaDeep : Colors.transparent,
            width: 2.2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            previewIcon,
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: KapiColors.inkEspresso,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            if (equipped)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.check_circle, color: KapiColors.matchaDeep, size: 15),
                  SizedBox(width: 4),
                  Text(
                    'Equipped',
                    style: TextStyle(
                      color: KapiColors.matchaDeep,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              )
            else if (owned)
              const Text(
                'Owned',
                style: TextStyle(
                  color: KapiColors.inkCocoa,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  currency == CurrencyKind.yuzu
                      ? const CurrencyYuzuIcon(size: 15)
                      : const CurrencyLeafIcon(size: 15),
                  const SizedBox(width: 4),
                  Text(
                    '$price',
                    style: const TextStyle(
                      color: KapiColors.inkEspresso,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionRow(AppController ctrl, AppState state, L10n l10n) {
    if (_tabIndex == 0 && _selectedDecorId != null) {
      final itemId = _selectedDecorId!;
      final owned = state.unlockedDecor.contains(itemId);
      final equipped = state.equippedDecor[_selectedSlot] == itemId;
      if (equipped) {
        if (_selectedSlot == 12 || _selectedSlot == 13) {
          return const SizedBox(height: 54);
        }
        return KapiPillowButton(
          width: double.infinity,
          label: 'Remove from Slot $_selectedSlot',
          color: KapiColors.oatSurface,
          shadowColor: KapiColors.inkCocoa,
          onTap: () => ctrl.unequipDecorSlot(_selectedSlot),
        );
      }
      return Row(
        children: [
          Expanded(
            child: KapiPillowButton(
              label: l10n.t('preview'),
              color: KapiColors.yuzuGold,
              shadowColor: KapiColors.yuzuDeep,
              onTap: () => ctrl.startDecorPreview(
                slot: _selectedSlot,
                itemId: itemId,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: KapiPillowButton(
              label: owned ? l10n.t('equip') : l10n.t('buy'),
              color: KapiColors.matchaLight,
              shadowColor: KapiColors.matchaDeep,
              onTap: () => ctrl.buyOrEquipDecor(itemId),
            ),
          ),
        ],
      );
    }

    if (_tabIndex == 1 && _selectedCaseId != null) {
      final cid = _selectedCaseId!;
      final owned = state.unlockedCases.contains(cid);
      final equipped = state.activeCase == cid;
      if (equipped) return const SizedBox(height: 54);
      return Row(
        children: [
          Expanded(
            child: KapiPillowButton(
              label: l10n.t('preview'),
              color: KapiColors.yuzuGold,
              shadowColor: KapiColors.yuzuDeep,
              onTap: () => ctrl.startDecorPreview(caseId: cid),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: KapiPillowButton(
              label: owned ? l10n.t('equip') : l10n.t('buy'),
              color: KapiColors.matchaLight,
              shadowColor: KapiColors.matchaDeep,
              onTap: () => ctrl.buyOrEquipCase(cid),
            ),
          ),
        ],
      );
    }

    if (_tabIndex == 2 && _selectedSkinId != null) {
      final sid = _selectedSkinId!;
      final owned = state.unlockedSkins.contains(sid);
      final equipped = state.activeSkin == sid;
      if (equipped) return const SizedBox(height: 54);
      return Row(
        children: [
          Expanded(
            child: KapiPillowButton(
              label: l10n.t('preview'),
              color: KapiColors.yuzuGold,
              shadowColor: KapiColors.yuzuDeep,
              onTap: () => ctrl.startDecorPreview(skinId: sid),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: KapiPillowButton(
              label: owned ? l10n.t('equip') : l10n.t('buy'),
              color: KapiColors.matchaLight,
              shadowColor: KapiColors.matchaDeep,
              onTap: () => ctrl.buyOrEquipSkin(sid),
            ),
          ),
        ],
      );
    }

    return const SizedBox(height: 54);
  }
}
