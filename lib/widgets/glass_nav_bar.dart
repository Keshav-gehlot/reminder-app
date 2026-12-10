import 'dart:ui';

// ignore: deprecated_member_use -- material_ui migration waits until youtube_player_iframe and speech_to_text move too (see AUTOPILOT.md)
import 'package:flutter/material.dart';

import '../theme.dart';

class GlassNavItem {
  const GlassNavItem(this.icon, this.selectedIcon, this.label);
  final IconData icon, selectedIcon;
  final String label;
}

/// Floating liquid-glass tab bar: the only glass surface in the app.
/// Frost + saturation of what scrolls under it, a warm-paper tint, a diagonal
/// sheen and a one-pixel specular rim. The selected tab grows into a solid pill.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({super.key, required this.items, required this.selected, required this.onSelect});
  final List<GlassNavItem> items;
  final int selected;
  final ValueChanged<int> onSelect;

  static const height = 64.0;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 24, offset: Offset(0, 8))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: BackdropFilter(
            filter: ImageFilter.compose(
              outer: const ColorFilter.matrix(_saturate),
              inner: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            ),
            child: CustomPaint(
              foregroundPainter: const _RimPainter(radius: height / 2),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: const Alignment(0.2, 1),
                    colors: [
                      Color.alphaBlend(Colors.white.withValues(alpha: 0.24), AppColors.bg.withValues(alpha: 0.64)),
                      AppColors.bg.withValues(alpha: 0.64),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        flex: i == selected ? 2 : 1,
                        child: _Tab(item: items[i], active: i == selected, reduceMotion: reduceMotion, onTap: () => onSelect(i)),
                      ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.active, required this.reduceMotion, required this.onTap});
  final GlassNavItem item;
  final bool active, reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: active,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 380),
            curve: Curves.easeOutBack,
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(active ? item.selectedIcon : item.icon, size: 22, color: active ? Colors.white : AppColors.ink),
              if (active) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(item.label,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

const List<double> _saturate = <double>[
  1.394, -0.358, -0.036, 0, 0, //
  -0.106, 1.142, -0.036, 0, 0, //
  -0.106, -0.358, 1.464, 0, 0, //
  0, 0, 0, 1, 0, //
];

class _RimPainter extends CustomPainter {
  const _RimPainter({required this.radius});
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white.withValues(alpha: 0.9), Colors.white.withValues(alpha: 0.2), Colors.white.withValues(alpha: 0.4)],
        stops: const [0, 0.6, 1],
      ).createShader(rect);
    canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(radius)), paint);
  }

  @override
  bool shouldRepaint(_RimPainter old) => old.radius != radius;
}
