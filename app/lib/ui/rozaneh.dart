import 'package:material_ui/material_ui.dart';

import 'widgets.dart';

/// Rozaneh's Telegram channel, which the home page and About link to.
const rozanehChannel = 'roozanehtg';

/// The warm light and the deep violet of Rozaneh's pictures.
const rozanehSun = Color(0xFFFFC98B);
const rozanehInk = Color(0xFF2D2466);

/// [fa] while the app is in Persian, else [en]: for the few texts that only
/// Rozaneh's own app has, which the other languages show in English.
String faOr(BuildContext context, String fa, String en) =>
    Localizations.localeOf(context).languageCode == 'fa' ? fa : en;

/// The window of Rozaneh's pictures: night while it is shut (0), the sun up
/// and the sky bright once it is open (1).
class RozanehWindow extends StatelessWidget {
  const RozanehWindow({
    super.key,
    required this.height,
    this.open = 1,
    this.sun,
  });

  static const _width = 281.0;
  static const _height = 373.0;

  final double height;
  final double open;

  /// The sun's color in place of its own, for an error.
  final Color? sun;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(height * _width / _height, height),
    painter: _WindowPainter(open, sun),
  );
}

class _WindowPainter extends CustomPainter {
  const _WindowPainter(this.open, this.sun);

  final double open;
  final Color? sun;

  static const _white = Color(0xFFF4F2FF);

  static Path _arch(double inset) {
    final left = 25 + inset, right = 255 - inset, top = inset;
    final radius = Radius.circular((right - left) / 2);
    return Path()..addRRect(
      RRect.fromLTRBAndCorners(
        left,
        top,
        right,
        356,
        topLeft: radius,
        topRight: radius,
      ),
    );
  }

  static Path _hills(List<Offset> points) => Path()..addPolygon(points, true);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.height / RozanehWindow._height);
    final fill = Paint()..isAntiAlias = true;
    canvas.drawPath(_arch(0), fill..color = _white);

    canvas.save();
    canvas.clipPath(_arch(13));
    const sky = Rect.fromLTRB(25, 0, 255, 356);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.72, 1],
          colors: [
            Color.lerp(const Color(0xFF171B45), const Color(0xFF7FD6FF), open)!,
            Color.lerp(const Color(0xFF3A2C78), const Color(0xFFFFD7A1), open)!,
            Color.lerp(const Color(0xFF6B4A92), const Color(0xFFFFB27A), open)!,
          ],
        ).createShader(sky),
    );
    canvas.drawCircle(
      Offset(140, 325 - 92 * open),
      58,
      fill
        ..color =
            sun ??
            Color.lerp(
              const Color(0xFFFFB27A),
              const Color(0xFFFFF4C9),
              open,
            )!,
    );
    canvas.drawPath(
      _hills(const [
        Offset(20, 297),
        Offset(95, 258),
        Offset(165, 308),
        Offset(215, 273),
        Offset(260, 302),
        Offset(260, 360),
        Offset(20, 360),
      ]),
      fill..color = const Color(0xFF4A3686),
    );
    canvas.drawPath(
      _hills(const [
        Offset(20, 334),
        Offset(75, 316),
        Offset(150, 345),
        Offset(205, 326),
        Offset(260, 340),
        Offset(260, 360),
        Offset(20, 360),
      ]),
      fill..color = const Color(0xFF2C205F),
    );
    canvas.restore();

    canvas.drawRRect(
      RRect.fromLTRBR(0, 350, 281, 373, const Radius.circular(11.5)),
      fill..color = _white,
    );
  }

  @override
  bool shouldRepaint(_WindowPainter old) => old.open != open || old.sun != sun;
}

/// The name as on Rozaneh's posters: white fading into the sun's light at
/// night, violet by day.
class RozanehName extends StatelessWidget {
  const RozanehName({super.key, required this.name, this.style});

  final String name;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (box) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: dark
            ? const [Colors.white, Color(0xFFFFD9A8)]
            : const [Color(0xFF6A4BC4), rozanehInk],
      ).createShader(box),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: (style ?? const TextStyle()).copyWith(
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Invites to Rozaneh's Telegram channel, in its poster's colors.
class RozanehChannelCard extends StatelessWidget {
  const RozanehChannelCard({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7447D8), Color(0xFFB8438A)],
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openLink(context, 'https://t.me/$rozanehChannel'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const RozanehWindow(height: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        faOr(context, 'کانال روزنه', 'Rozaneh on Telegram'),
                        style: text.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        faOr(
                          context,
                          'نسخه‌های جدید، استیکرساز و بازی‌ها',
                          'New versions, stickers, and games',
                        ),
                        style: text.bodySmall?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFE3A3), Color(0xFFFF9D6C)],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: Text(
                      faOr(context, 'عضو شو', 'Join'),
                      style: text.labelLarge?.copyWith(
                        color: rozanehInk,
                        fontWeight: FontWeight.w800,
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
}
