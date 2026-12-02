import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class Luna {
  static const cream = Color(0xFFF7F1EA);
  static const ivory = Color(0xFFFFF8F2);
  static const rose = Color(0xFFC47A8A);
  static const blush = Color(0xFFE8C4CB);
  static const plum = Color(0xFF5C3340);
  static const ink = Color(0xFF3A2A30);
  static const muted = Color(0xFF8A757C);
  static const radius = 28.0;
  static const heroAsset = 'assets/illustrations/luna_hero_scene.png';

  static List<BoxShadow> get lift => [
        BoxShadow(
          color: const Color(0xFF5C3340).withValues(alpha: 0.10),
          blurRadius: 28,
          offset: const Offset(0, 14),
        ),
      ];
}

class Luna3DCard extends StatefulWidget {
  const Luna3DCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.plum = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final bool plum;

  @override
  State<Luna3DCard> createState() => _Luna3DCardState();
}

class _Luna3DCardState extends State<Luna3DCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      transform: Matrix4.identity()
        ..translateByDouble(0, _down ? 2.0 : 0.0, 0, 1),
      padding: widget.padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Luna.radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.plum
              ? const [Color(0xFF6A3C4A), Color(0xFF432832)]
              : const [Color(0xFFFFFBF8), Color(0xFFF6EBE6)],
        ),
        boxShadow: _down
            ? [
                BoxShadow(
                  color: Luna.plum.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : Luna.lift,
        border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
      ),
      child: widget.child,
    );

    if (widget.onTap == null) {
      return card;
    }
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: card,
    );
  }
}

class LunaGlassCard extends StatelessWidget {
  const LunaGlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final body = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.85)),
            boxShadow: Luna.lift,
          ),
          child: child,
        ),
      ),
    );
    if (onTap == null) {
      return body;
    }
    return GestureDetector(onTap: onTap, child: body);
  }
}

class LunaHero extends StatelessWidget {
  const LunaHero({
    super.key,
    required this.child,
    this.height = 430,
  });

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.96, end: 1),
      duration: const Duration(milliseconds: 560),
      curve: Curves.easeOutCubic,
      builder: (context, value, heroChild) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.scale(scale: value, child: heroChild),
        );
      },
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                Luna.heroAsset,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const ColoredBox(color: Color(0xFFE8D7CC));
                },
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x66FFF8F2),
                      Color(0x00FFF8F2),
                      Color(0xAAF7F1EA),
                    ],
                    stops: [0, 0.35, 1],
                  ),
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class Luna3DIcon extends StatelessWidget {
  const Luna3DIcon({
    super.key,
    required this.icon,
    this.size = 52,
    this.tint = const Color(0xFFFFE8EE),
  });

  final IconData icon;
  final double size;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: tint,
        boxShadow: [
          BoxShadow(
            color: Luna.plum.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: Luna.plum, size: size * 0.42),
    );
  }
}

class LunaStatCard extends StatelessWidget {
  const LunaStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return LunaGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Luna3DIcon(icon: icon, size: 36),
          const Spacer(),
          Text(
            label,
            style: const TextStyle(
              color: Luna.muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Luna.ink,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class LunaActionCard extends StatelessWidget {
  const LunaActionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.tint = const Color(0xFFFFE8EE),
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Luna3DCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Luna3DIcon(icon: icon, tint: tint),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Luna.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class LunaPrimaryButton extends StatefulWidget {
  const LunaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  State<LunaPrimaryButton> createState() => _LunaPrimaryButtonState();
}

class _LunaPrimaryButtonState extends State<LunaPrimaryButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:
          widget.onPressed == null ? null : (_) => setState(() => _down = true),
      onTapUp:
          widget.onPressed == null ? null : (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 54,
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..translateByDouble(0, _down ? 2.0 : 0.0, 0, 1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            colors: [Color(0xFFC47A8A), Color(0xFF8E4D5C)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8E4D5C).withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: widget.busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

class LunaSectionHeader extends StatelessWidget {
  const LunaSectionHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Luna.ink,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: const TextStyle(color: Luna.muted)),
          ],
        ],
      ),
    );
  }
}

class LunaBottomNavigation extends StatelessWidget {
  const LunaBottomNavigation({
    super.key,
    required this.index,
    required this.onChanged,
  });

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_rounded, 'Home'),
      (Icons.calendar_today_rounded, 'Track'),
      (Icons.insights_rounded, 'Insights'),
      (Icons.spa_rounded, 'Wellness'),
      (Icons.person_rounded, 'Profile'),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(28),
            boxShadow: Luna.lift,
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => onChanged(i),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: index == i
                                ? const Color(0xFFF3D6DC)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            items[i].$1,
                            size: 20,
                            color: index == i ? Luna.plum : Luna.muted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          items[i].$2,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: index == i ? Luna.plum : Luna.muted,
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

class CycleRingPainter extends CustomPainter {
  CycleRingPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708,
      6.2832 * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = Luna.rose
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CycleRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class LunaMobileFrame extends StatelessWidget {
  const LunaMobileFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return child;
    }
    final height = MediaQuery.sizeOf(context).height;
    return ColoredBox(
      color: const Color(0xFF2A1E22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(size: Size(390, height)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class LunaFieldShell extends StatelessWidget {
  const LunaFieldShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: Luna.lift,
      ),
      child: child,
    );
  }
}

Route<T> lunaRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
          child: child,
        ),
      );
    },
  );
}