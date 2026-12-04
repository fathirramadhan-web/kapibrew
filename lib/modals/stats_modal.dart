import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/capybara_painter.dart';

class StatsModal extends StatefulWidget {
  final AppController controller;
  final VoidCallback onStartFocus;

  const StatsModal({
    super.key,
    required this.controller,
    required this.onStartFocus,
  });

  @override
  State<StatsModal> createState() => _StatsModalState();
}

class _StatsModalState extends State<StatsModal> {
  int _tab = 0;
  DateTime _anchor = DateTime.now();

  String _fmtDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}';
  }

  String _fmtFullMonth(DateTime d) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[d.month - 1]} ${d.year}';
  }

  String _fmtWeekRange(DateTime d) {
    final mon = d.subtract(Duration(days: d.weekday - 1));
    final sun = mon.add(const Duration(days: 6));
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${mon.day.toString().padLeft(2, '0')} ${months[mon.month - 1]} - '
        '${sun.day.toString().padLeft(2, '0')} ${months[sun.month - 1]} ${sun.year}';
  }

  void _stepDate(int delta) {
    widget.controller.playTapFeedback();
    setState(() {
      switch (_tab) {
        case 1:
          _anchor = _anchor.add(Duration(days: delta));
          break;
        case 2:
          _anchor = _anchor.add(Duration(days: delta * 7));
          break;
        case 3:
          _anchor = DateTime(_anchor.year, _anchor.month + delta, 1);
          break;
        case 4:
          _anchor = DateTime(_anchor.year + delta, _anchor.month, 1);
          break;
        default:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final l10n = L10n(ctrl.state.settings.language);
        final ymd = ctrl.todayIso(_anchor);
        final report = ctrl.getStats(
          periodCode: _tab,
          anchorYmd: ymd,
          year: _anchor.year,
          month: _anchor.month,
        );
        final streakSource = _tab == 0
            ? report
            : ctrl.getStats(
                periodCode: 0,
                anchorYmd: ctrl.todayIso(),
                year: DateTime.now().year,
                month: DateTime.now().month,
              );

        return Material(
          color: Colors.black54,
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 34),
              constraints: const BoxConstraints(maxWidth: 440, maxHeight: 740),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 30, 16, 18),
                    decoration: BoxDecoration(
                      color: KapiColors.creamPaper,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: KapiColors.inkEspresso, width: 2.4),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: KapiColors.oatSurface,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Row(
                            children: [
                              _tabChip(0, l10n.t('summary')),
                              _tabChip(1, l10n.t('day')),
                              _tabChip(2, l10n.t('week')),
                              _tabChip(3, l10n.t('month')),
                              _tabChip(4, l10n.t('year')),
                            ],
                          ),
                        ),
                        if (_tab != 0) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: KapiColors.oatSurface,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GestureDetector(
                                  onTap: () => _stepDate(-1),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.chevron_left_rounded,
                                      color: KapiColors.inkEspresso,
                                    ),
                                  ),
                                ),
                                Text(
                                  switch (_tab) {
                                    1 => _fmtDate(_anchor),
                                    2 => _fmtWeekRange(_anchor),
                                    3 => _fmtFullMonth(_anchor),
                                    _ => '${_anchor.year}',
                                  },
                                  style: const TextStyle(
                                    color: KapiColors.inkEspresso,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _stepDate(1),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.chevron_right_rounded,
                                      color: KapiColors.inkEspresso,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Expanded(
                          child: report.completedSessions == 0 &&
                                  report.failedSessions == 0
                              ? _emptyView(l10n, ctrl)
                              : _populatedView(report, streakSource, ctrl),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: -18,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: KapiColors.matchaLight,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: KapiColors.inkEspresso,
                            width: 2.2,
                          ),
                        ),
                        child: Text(
                          l10n.t('stats'),
                          style: const TextStyle(
                            color: KapiColors.inkEspresso,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -6,
                    top: -10,
                    child: KapiCloseButton(
                      onTap: () {
                        ctrl.playTapFeedback();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tabChip(int idx, String label) {
    final active = _tab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          widget.controller.playTapFeedback();
          setState(() => _tab = idx);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? KapiColors.inkCocoa : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: active ? Colors.white : KapiColors.inkEspresso,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyView(L10n l10n, AppController ctrl) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KapiColors.oatSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CapybaraCharacter(
                skinId: ctrl.state.activeSkin,
                pose: CapybaraPose.idle,
                size: 96,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.t('new_data'),
                style: const TextStyle(
                  color: KapiColors.inkEspresso,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.t('new_data_desc'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: KapiColors.inkCocoa,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              KapiPillowButton(
                width: 170,
                label: l10n.t('start'),
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onStartFocus();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _populatedView(
    StatsReport report,
    StatsReport streakSource,
    AppController ctrl,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _kpiTile(
                  'Focus Time',
                  '${report.totalMinutes} min',
                  KapiColors.matchaLight,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _kpiTile(
                  'Sessions',
                  '${report.completedSessions}',
                  KapiColors.oatSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _kpiTile(
                  'Completion',
                  '${report.completionRatePct}%',
                  const Color(0xFFFFECC2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _kpiTile(
                  'Current Streak',
                  '${streakSource.currentStreakDays}d',
                  KapiColors.oatSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _kpiTile(
                  'Best Streak',
                  '${streakSource.bestStreakDays}d',
                  KapiColors.oatSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_tab == 3)
            _monthHeatmap(report)
          else
            _barChartCard(report),
          if (report.craftBreakdown.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: KapiColors.oatSurface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Crafted Menu Tally',
                    style: TextStyle(
                      color: KapiColors.inkEspresso,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: report.craftBreakdown
                        .map(
                          (c) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: KapiColors.creamPaper,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: KapiColors.warmSand,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CraftItemArt(tierId: c.tierId, size: 22),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    '${c.name} x${c.count}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: KapiColors.inkEspresso,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
          if (report.recentSessions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: KapiColors.oatSurface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recent Sessions',
                    style: TextStyle(
                      color: KapiColors.inkEspresso,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final s in report.recentSessions.take(8))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          CraftItemArt(tierId: s.craftTierId, size: 26),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${s.dateKey}  ${s.hour.toString().padLeft(2, '0')}:00  •  '
                              '${(s.actualSec / 60).floor()}m ${s.actualSec % 60}s',
                              style: const TextStyle(
                                color: KapiColors.inkEspresso,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: s.completed
                                  ? KapiColors.matchaLight
                                  : const Color(0xFFE7D7EE),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              s.completed ? 'Done' : 'Burnt',
                              style: const TextStyle(
                                color: KapiColors.inkEspresso,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _kpiTile(String label, String val, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: KapiColors.inkCocoa,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              val,
              maxLines: 1,
              style: const TextStyle(
                color: KapiColors.inkEspresso,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barChartCard(StatsReport report) {
    final List<StatsBucket> displayBuckets;
    if (_tab == 1 && report.buckets.length == 24) {
      displayBuckets = [
        for (int i = 0; i < 24; i += 2)
          StatsBucket(
            label: report.buckets[i].label,
            minutes: report.buckets[i].minutes + report.buckets[i + 1].minutes,
            sessions:
                report.buckets[i].sessions + report.buckets[i + 1].sessions,
          ),
      ];
    } else {
      displayBuckets = report.buckets;
    }
    final maxMin = math.max(
      1,
      displayBuckets.fold<int>(0, (m, b) => math.max(m, b.minutes)),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KapiColors.oatSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Focus Distribution (Minutes)',
            style: TextStyle(
              color: KapiColors.inkEspresso,
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: displayBuckets.map((b) {
                final frac = b.minutes / maxMin;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (b.minutes > 0)
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${b.minutes}',
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: KapiColors.inkCocoa,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        const SizedBox(height: 2),
                        Container(
                          height: (78 * frac).clamp(4.0, 78.0),
                          decoration: BoxDecoration(
                            color: b.minutes > 0
                                ? KapiColors.matchaMain
                                : KapiColors.warmSand,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            b.label,
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: KapiColors.inkCocoa,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _monthHeatmap(StatsReport report) {
    final first = DateTime(_anchor.year, _anchor.month, 1);
    final pad = first.weekday - 1;
    final maxMin = math.max(
      1,
      report.buckets.fold<int>(0, (m, b) => math.max(m, b.minutes)),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KapiColors.oatSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Focus Calendar',
            style: TextStyle(
              color: KapiColors.inkEspresso,
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: TextStyle(
                          color: KapiColors.inkCocoa,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pad + report.buckets.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 5,
              crossAxisSpacing: 5,
            ),
            itemBuilder: (_, idx) {
              if (idx < pad) return const SizedBox.shrink();
              final b = report.buckets[idx - pad];
              final ratio = b.minutes / maxMin;
              final cellColor = b.minutes == 0
                  ? KapiColors.creamPaper
                  : Color.lerp(
                      KapiColors.matchaLight,
                      KapiColors.matchaDeep,
                      ratio,
                    )!;
              return Container(
                decoration: BoxDecoration(
                  color: cellColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  b.label,
                  style: TextStyle(
                    color: ratio > 0.55 ? Colors.white : KapiColors.inkEspresso,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
