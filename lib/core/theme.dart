import 'package:flutter/material.dart';

enum DayPhase { day, sunset, night }

class KapiColors {
  static const creamPaper = Color(0xFFFBF7EE);
  static const oatSurface = Color(0xFFF3EBD8);
  static const warmSand = Color(0xFFE9DEC5);
  static const inkEspresso = Color(0xFF4A3428);
  static const inkCocoa = Color(0xFF7D6353);
  static const matchaLight = Color(0xFFBBD778);
  static const matchaMain = Color(0xFF8DB55C);
  static const matchaDeep = Color(0xFF5F833B);
  static const yuzuGold = Color(0xFFF4BA54);
  static const yuzuDeep = Color(0xFFC98727);
  static const coralMain = Color(0xFFEB7D5F);
  static const coralDeep = Color(0xFFC0563B);
  static const berryPurple = Color(0xFF8C6FB0);
  static const skyDayTop = Color(0xFFAAD8E6);
  static const skyDayBottom = Color(0xFFD5EFE2);
  static const skySunsetTop = Color(0xFF8F83C2);
  static const skySunsetMid = Color(0xFFEB9BA1);
  static const skySunsetBottom = Color(0xFFFBD89D);
  static const skyNightTop = Color(0xFF232650);
  static const skyNightBottom = Color(0xFF3E477B);
  static const sageFocusBg = Color(0xFFC7CF86);
  static const sageFocusDark = Color(0xFF8B9356);
}

DayPhase phaseForHour(int hour) {
  if (hour >= 6 && hour < 17) return DayPhase.day;
  if (hour >= 17 && hour < 20) return DayPhase.sunset;
  return DayPhase.night;
}

class KapiTheme {
  static ThemeData build() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: KapiColors.creamPaper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: KapiColors.matchaMain,
        surface: KapiColors.creamPaper,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: KapiColors.inkEspresso,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          color: KapiColors.inkEspresso,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: KapiColors.inkEspresso,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: TextStyle(
          color: KapiColors.inkCocoa,
          fontWeight: FontWeight.w600,
        ),
        bodySmall: TextStyle(
          color: KapiColors.inkCocoa,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class KapiPillowButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Color shadowColor;
  final Color textColor;
  final double height;
  final double? width;
  final double borderRadius;
  final Widget? leading;
  final double fontSize;

  const KapiPillowButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = KapiColors.matchaLight,
    this.shadowColor = KapiColors.matchaDeep,
    this.textColor = KapiColors.inkEspresso,
    this.height = 54,
    this.width,
    this.borderRadius = 28,
    this.leading,
    this.fontSize = 18,
  });

  @override
  State<KapiPillowButton> createState() => _KapiPillowButtonState();
}

class _KapiPillowButtonState extends State<KapiPillowButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final offset = _pressed ? 3.5 : 0.0;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.55,
        child: SizedBox(
          width: widget.width,
          height: widget.height + 5,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 5,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: widget.shadowColor,
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(color: KapiColors.inkEspresso, width: 2),
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 70),
                left: 0,
                right: 0,
                top: offset,
                bottom: 5 - offset,
                child: Container(
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(color: KapiColors.inkEspresso, width: 2),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.leading != null) ...[
                        widget.leading!,
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: widget.textColor,
                            fontSize: widget.fontSize,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KapiCloseButton extends StatelessWidget {
  final VoidCallback onTap;
  final double size;

  const KapiCloseButton({super.key, required this.onTap, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: KapiColors.coralMain,
          shape: BoxShape.circle,
          border: Border.all(color: KapiColors.inkEspresso, width: 2.2),
          boxShadow: const [
            BoxShadow(
              color: KapiColors.coralDeep,
              offset: Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
      ),
    );
  }
}

class L10n {
  final String lang;
  const L10n(this.lang);

  bool get isId => lang == 'id';

  String t(String key) {
    final map = isId ? _id : _en;
    return map[key] ?? _en[key] ?? key;
  }

  static const Map<String, String> _en = {
    'app_name': 'Kapibrew',
    'tagline': 'Reclaim your attention. Brew your quiet life.',
    'start_chapter': 'Start New Chapter',
    'give_name': 'Give your companion a name',
    'confirm': 'Confirm',
    'profile': 'Profile',
    'name': 'Name',
    'total_focus_time': 'Total focus time',
    'completed_sessions': 'Completed sessions',
    'current_streak': 'Current streak',
    'first_met': 'First met',
    'decor': 'Decor',
    'focus': 'Focus',
    'stats': 'Stats',
    'end_break': 'End Break',
    'settings': 'Settings',
    'sfx': 'SFX',
    'music': 'Music',
    'haptic': 'Haptic',
    'play_bg_music': 'Play Music When App Is Closed',
    'screen_always_on': 'Screen Always On',
    'deep_focus_mode': 'Deep Focus Mode',
    'manage_allowed_apps': 'Manage Allowed Apps',
    'daily_reminder': 'Daily Reminder',
    'language': 'Language',
    'backup_restore': 'Backup & Restore',
    'import_file': 'Import File',
    'export_file': 'Export File',
    'send_feedback': 'Send Feedback',
    'privacy_policy': 'Privacy Policy',
    'about_us': 'About Us',
    'faq': 'FAQ',
    'count_up': 'Count Up',
    'count_down': 'Count Down',
    'start': 'Start',
    'back': 'Back',
    'ambient': 'Ambient',
    'done': 'Done',
    'hold_cancel': 'Hold To Cancel',
    'hold_stop': 'Hold To Stop Focus',
    'stop_confirm_title': 'Wait, friend, are you sure?',
    'stop_confirm_body': 'is whisking matcha for you. Stopping early will burn this batch.',
    'stop_focus': 'Stop Focus',
    'keep_focus': 'Keep Focus',
    'start_break_q': 'Start a break?',
    'bakery_box': 'Bakery Box',
    'item': 'Item',
    'price': 'Price',
    'total': 'Total',
    'ship_order': 'Ship Order',
    'clear_tray': 'Clear Burnt Batch',
    'empty_tray': 'Ready for your next brew',
    'decoration': 'Decoration',
    'case': 'Case',
    'companions': 'Companions',
    'preview': 'Preview',
    'buy': 'Buy',
    'equip': 'Equip',
    'equipped': 'Equipped',
    'close_preview': 'Close Preview',
    'summary': 'Summary',
    'day': 'Day',
    'week': 'Week',
    'month': 'Month',
    'year': 'Year',
    'new_data': 'Fresh Notebook',
    'new_data_desc': 'Complete a focus session so Kapi can chart your cozy study habit.',
    'home': 'Home',
    'on': 'ON',
    'off': 'OFF',
    'rain': 'Rain',
    'keyboard': 'Keyboard',
    'forest': 'Forest',
    'brown_noise': 'Brown Noise',
    'cafe_whisk': 'Matcha Whisk',
  };

  static const Map<String, String> _id = {
    'app_name': 'Kapibrew',
    'tagline': 'Rebut fokusmu kembali. Seduh hidup tenangmu.',
    'start_chapter': 'Mulai Babak Baru',
    'give_name': 'Beri nama teman fokusmu',
    'confirm': 'Konfirmasi',
    'profile': 'Profil',
    'name': 'Nama',
    'total_focus_time': 'Total waktu fokus',
    'completed_sessions': 'Sesi selesai',
    'current_streak': 'Streak saat ini',
    'first_met': 'Pertama bertemu',
    'decor': 'Dekor',
    'focus': 'Fokus',
    'stats': 'Statistik',
    'end_break': 'Akhiri Istirahat',
    'settings': 'Pengaturan',
    'sfx': 'Efek Suara',
    'music': 'Musik',
    'haptic': 'Getaran',
    'play_bg_music': 'Putar Musik Saat Aplikasi Ditutup',
    'screen_always_on': 'Layar Selalu Menyala',
    'deep_focus_mode': 'Mode Fokus Mendalam',
    'manage_allowed_apps': 'Atur Aplikasi Diizinkan',
    'daily_reminder': 'Pengingat Harian',
    'language': 'Bahasa',
    'backup_restore': 'Cadangkan & Pulihkan',
    'import_file': 'Impor File',
    'export_file': 'Ekspor File',
    'send_feedback': 'Kirim Masukan',
    'privacy_policy': 'Kebijakan Privasi',
    'about_us': 'Tentang Kami',
    'faq': 'Tanya Jawab',
    'count_up': 'Hitung Maju',
    'count_down': 'Hitung Mundur',
    'start': 'Mulai',
    'back': 'Kembali',
    'ambient': 'Ambien',
    'done': 'Selesai',
    'hold_cancel': 'Tahan Untuk Batal',
    'hold_stop': 'Tahan Untuk Hentikan',
    'stop_confirm_title': 'Tunggu sebentar, yakin berhenti?',
    'stop_confirm_body': 'sedang mengaduk matcha untukmu. Berhenti lebih awal akan membuat adonan gosong.',
    'stop_focus': 'Hentikan Fokus',
    'keep_focus': 'Lanjut Fokus',
    'start_break_q': 'Mulai waktu istirahat?',
    'bakery_box': 'Kotak Kue',
    'item': 'Menu',
    'price': 'Nilai',
    'total': 'Total',
    'ship_order': 'Kirim Pesanan',
    'clear_tray': 'Bersihkan Baki Gosong',
    'empty_tray': 'Siap untuk seduhan berikutnya',
    'decoration': 'Dekorasi',
    'case': 'Bingkai',
    'companions': 'Karakter',
    'preview': 'Pratinjau',
    'buy': 'Beli',
    'equip': 'Pasang',
    'equipped': 'Terpasang',
    'close_preview': 'Tutup Pratinjau',
    'summary': 'Ringkasan',
    'day': 'Hari',
    'week': 'Minggu',
    'month': 'Bulan',
    'year': 'Tahun',
    'new_data': 'Catatan Baru',
    'new_data_desc': 'Mulai sesi fokus pertamamu agar catatan perkembangan mulai terekam.',
    'home': 'Beranda',
    'on': 'ON',
    'off': 'OFF',
    'rain': 'Hujan',
    'keyboard': 'Ketikan',
    'forest': 'Hutan',
    'brown_noise': 'Derau Coklat',
    'cafe_whisk': 'Adukan Matcha',
  };
}
