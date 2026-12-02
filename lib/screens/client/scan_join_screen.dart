import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import 'establishment_screen.dart';

/// Client scans the QR code displayed at an establishment's entrance to open
/// its line directly. MVP: the camera is simulated (no camera plugin yet).
class ScanJoinScreen extends StatefulWidget {
  const ScanJoinScreen({super.key});

  /// Establishment codes look like DALTI-0001 (shown on a poster at the venue).
  static String codeOf(String estId) =>
      'DALTI-${estId.substring(1).padLeft(4, '0')}';

  @override
  State<ScanJoinScreen> createState() => _ScanJoinScreenState();
}

class _ScanJoinScreenState extends State<ScanJoinScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2400))
    ..repeat(reverse: true);
  final _code = TextEditingController();
  bool _flash = false;
  bool _manual = false;
  String? _error;

  @override
  void dispose() {
    _anim.dispose();
    _code.dispose();
    super.dispose();
  }

  void _open(String estId) {
    Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => EstablishmentScreen(estId: estId)));
  }

  void _submitCode(AppState s) {
    final code = _code.text.trim().toUpperCase();
    for (final e in s.establishments) {
      if (ScanJoinScreen.codeOf(e.id) == code) return _open(e.id);
    }
    setState(() => _error = s.t('unknown_code'));
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // rebuild when light/dark mode changes
    final s = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            PageHeader(
                eyebrow: s.t('quick_access'),
                title: s.t('scan_entry_title'),
                showBack: true),
            Text(s.t('scan_intro'),
                style: TextStyle(
                    fontSize: 13, height: 1.5, color: AppColors.muted)),
            const SizedBox(height: 18),
            // Simulated camera viewport
            GestureDetector(
              onTap: () => _open(s.establishments.first.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 340,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.25),
                    radius: 0.9,
                    colors: _flash
                        ? const [Color(0xFF55657E), Color(0xFF2A3A52), Color(0xFF16233A)]
                        : const [Color(0xFF35445A), Color(0xFF192638), Color(0xFF0B1220)],
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(Icons.qr_code_2_rounded,
                              size: 90,
                              color: Colors.white.withValues(alpha: 0.28)),
                          ..._corners(),
                          AnimatedBuilder(
                            animation: _anim,
                            builder: (_, __) => Transform.translate(
                              offset: Offset(0, -84 + 168 * _anim.value),
                              child: Container(
                                width: 194,
                                height: 2,
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius: BorderRadius.circular(2),
                                  boxShadow: [
                                    BoxShadow(
                                        color: AppColors.accent, blurRadius: 12)
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 18,
                      child: GestureDetector(
                        onTap: () => setState(() => _flash = !_flash),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 9),
                          decoration: BoxDecoration(
                            color: _flash
                                ? Colors.white
                                : const Color(0x940B1220),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.flashlight_on_outlined,
                                  size: 17,
                                  color: _flash
                                      ? AppColors.brand
                                      : Colors.white),
                              const SizedBox(width: 6),
                              Text(
                                  _flash
                                      ? s.t('flash_on')
                                      : s.t('flash_off'),
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: _flash
                                          ? AppColors.brand
                                          : Colors.white)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.accentSoft,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                children: [
                  IconBox(Icons.qr_code_rounded,
                      size: 34, background: AppColors.surface),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.t('where_qr'),
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Text(s.t('where_qr_desc'),
                            style: TextStyle(
                                fontSize: 11, color: AppColors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (_manual)
              AppCard(
                shadow: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t('establishment_code'),
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 7),
                    TextField(
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      decoration: inputDeco('Ex. DALTI-0001')
                          .copyWith(errorText: _error),
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                        label: s.t('continue'),
                        onPressed: () => _submitCode(s)),
                  ],
                ),
              )
            else
              SecondaryButton(
                  label: s.t('enter_code_manually'),
                  onPressed: () => setState(() => _manual = true)),
            const SizedBox(height: 10),
            Center(
              child: Text(s.t('tap_to_simulate'),
                  style:
                      TextStyle(fontSize: 11, color: AppColors.muted)),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _corners() =>
      [const Positioned.fill(child: CustomPaint(painter: _CornersPainter()))];
}

/// Draws the four white scanner corners.
class _CornersPainter extends CustomPainter {
  const _CornersPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const l = 38.0, r = 12.0;
    final w = size.width, h = size.height;
    final paths = [
      Path()
        ..moveTo(0, l)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(l, 0),
      Path()
        ..moveTo(w - l, 0)
        ..lineTo(w - r, 0)
        ..quadraticBezierTo(w, 0, w, r)
        ..lineTo(w, l),
      Path()
        ..moveTo(0, h - l)
        ..lineTo(0, h - r)
        ..quadraticBezierTo(0, h, r, h)
        ..lineTo(l, h),
      Path()
        ..moveTo(w - l, h)
        ..lineTo(w - r, h)
        ..quadraticBezierTo(w, h, w, h - r)
        ..lineTo(w, h - l),
    ];
    for (final path in paths) {
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
