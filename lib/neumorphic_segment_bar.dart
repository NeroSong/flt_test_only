import 'package:flutter/material.dart';

/// A neumorphic segmented bar with glow on selected item and realistic soft shadows.
class NeumorphicSegmentBar extends StatelessWidget {
  const NeumorphicSegmentBar({
    super.key,
    required this.icons,
    required this.selectedIndex,
    required this.onChanged,
    this.barColor = const Color(0xFF2B2D31),
    this.buttonColor = const Color(0xFF32353A),
    this.accentColor = const Color(0xFF99F6E4), // mint glow
    this.height = 64,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    this.radius = 8,
  });

  final List<IconData> icons;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Color barColor;
  final Color buttonColor;
  final Color accentColor;
  final double height;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final totalWidth = MediaQuery.of(context).size.width;
    const double groove = 2.0; // thickness for groove and gaps

    return SizedBox(
      width: totalWidth.clamp(320, 560),
      height: height + padding.vertical,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Base bar with subtle highlight and long shadow underneath
          _BarTrack(
            color: barColor,
            height: height,
            radius: radius + 8,
          ),
          // Groove fill under buttons area so gaps and outer rim share same color
          Positioned.fill(
            child: Padding(
              padding: padding,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.72),
                  borderRadius: BorderRadius.circular(radius + 6),
                  border: Border.all(
                    color: Colors.black.withOpacity(0.70),
                    width: groove,
                  ),
                ),
              ),
            ),
          ),
          // Buttons row
          Padding(
            padding: padding +
                const EdgeInsets.all(groove), // same groove on all sides
            child: Row(
              children: [
                for (int i = 0; i < icons.length; i++) ...[
                  Expanded(
                    child: _SegmentButton(
                      icon: icons[i],
                      selected: selectedIndex == i,
                      onTap: () => onChanged(i),
                      color: buttonColor,
                      accent: accentColor,
                      radius: radius,
                      margin: EdgeInsets.zero,
                      customRadius: i == 0
                          ? BorderRadius.only(
                              topLeft: Radius.circular(radius + 4),
                              bottomLeft: Radius.circular(radius + 4),
                              topRight: const Radius.circular(3.5),
                              bottomRight: const Radius.circular(3.5),
                            )
                          : (i == icons.length - 1
                              ? BorderRadius.only(
                                  topRight: Radius.circular(radius + 4),
                                  bottomRight: Radius.circular(radius + 4),
                                  topLeft: const Radius.circular(3.5),
                                  bottomLeft: const Radius.circular(3.5),
                                )
                              : const BorderRadius.all(Radius.circular(3.5))),
                    ),
                  ),
                  if (i != icons.length - 1) SizedBox(width: groove),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarTrack extends StatelessWidget {
  const _BarTrack({
    required this.color,
    required this.height,
    required this.radius,
  });

  final Color color;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(Colors.white.withOpacity(0.04), color),
            Color.alphaBlend(Colors.black.withOpacity(0.10), color),
          ],
        ),
        boxShadow: [
          // Soft long shadow underneath bar
          BoxShadow(
            color: Colors.black.withOpacity(0.50),
            blurRadius: 22,
            spreadRadius: 8,
            offset: const Offset(0, 22),
          ),
          // Outer subtle edge
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.color,
    required this.accent,
    required this.radius,
    this.margin = const EdgeInsets.symmetric(horizontal: 6),
    this.customRadius,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final Color color;
  final Color accent;
  final double radius;
  final EdgeInsets margin;
  final BorderRadius? customRadius;

  @override
  Widget build(BuildContext context) {
    // Raised look for unselected, subdued for selected (pressed)
    final raisedShadows = <BoxShadow>[
      const BoxShadow(
        color: Color(0x5F000000),
        blurRadius: 14,
        offset: Offset(0, 8), // downward only
      ),
    ];

    final pressedShadows = <BoxShadow>[
      BoxShadow(
        color: Colors.black.withOpacity(0.9),
        blurRadius: 8,
        offset: const Offset(2, 3),
      ),
    ];
    final r = customRadius ?? BorderRadius.circular(radius);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        margin: margin,
        height: double.infinity,
        decoration: BoxDecoration(
          color: color,
          borderRadius: r,
          border: Border.all(
            color: Colors.black,
            width: 1,
          ),
          boxShadow: selected ? pressedShadows : raisedShadows,
        ),
        child: ClipRRect(
          borderRadius: r,
          child: Stack(
            children: [
              // Inner shading for pressed (edge darkening + top highlight)
              if (selected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.33),
                          Colors.black.withOpacity(0.18),
                        ],
                        stops: const [0.0, 1.0],
                      ),
                    ),
                  ),
                ),
              // Inner edge dark bands (top/bottom/left/right) to enhance inset look
              if (selected)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.62),
                          Colors.black.withOpacity(0.24),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              if (selected)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.60),
                          Colors.black.withOpacity(0.22),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              if (selected)
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  width: 12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.black.withOpacity(0.50),
                          Colors.black.withOpacity(0.18),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.65, 1.0],
                      ),
                    ),
                  ),
                ),
              if (selected)
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,
                  width: 12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          Colors.black.withOpacity(0.50),
                          Colors.black.withOpacity(0.18),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.65, 1.0],
                      ),
                    ),
                  ),
                ),
              // Centered radial glow from icon area (instant, confined)
              if (selected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.72,
                        colors: [
                          accent.withOpacity(0.33),
                          accent.withOpacity(0.10),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.36, 0.78],
                      ),
                    ),
                  ),
                ),
              // Outer vignette to keep corners darker
              if (selected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 1.10,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.75),
                        ],
                        stops: const [0.90, 1.0],
                      ),
                    ),
                  ),
                ),
              // Corner radial shadows to emphasize inset corners (pressed)
              if (selected) ...[
                Positioned(
                  top: 0,
                  left: 0,
                  width: 46,
                  height: 46,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.topLeft,
                        radius: 0.9,
                        colors: [
                          Colors.black.withOpacity(0.55),
                          Colors.black.withOpacity(0.22),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  width: 46,
                  height: 46,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.topRight,
                        radius: 0.9,
                        colors: [
                          Colors.black.withOpacity(0.55),
                          Colors.black.withOpacity(0.22),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  width: 46,
                  height: 46,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.bottomLeft,
                        radius: 0.9,
                        colors: [
                          Colors.black.withOpacity(0.55),
                          Colors.black.withOpacity(0.22),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  width: 46,
                  height: 46,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.bottomRight,
                        radius: 0.9,
                        colors: [
                          Colors.black.withOpacity(0.55),
                          Colors.black.withOpacity(0.22),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ],
              // Pressed perimeter sheen: thin, long, center-bright, edges-dark, hugging the edge
              if (selected) ...[
                // Top sheen band
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 3,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: FractionallySizedBox(
                      widthFactor: 0.96,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.black.withOpacity(0.34),
                              accent.withOpacity(0.26),
                              Colors.black.withOpacity(0.34),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Bottom sheen band
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 3,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      widthFactor: 0.96,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.black.withOpacity(0.32),
                              accent.withOpacity(0.24),
                              Colors.black.withOpacity(0.32),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Left sheen band
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 3,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      heightFactor: 0.96,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.32),
                              accent.withOpacity(0.24),
                              Colors.black.withOpacity(0.32),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Right sheen band
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: 3,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FractionallySizedBox(
                      heightFactor: 0.96,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.32),
                              accent.withOpacity(0.24),
                              Colors.black.withOpacity(0.32),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              // Removed hard inner stroke to avoid visible thin edge
              // Edge-center reflective highlights (top/bottom/left/right)
              if (selected)
                Positioned(
                  top: 1,
                  left: 0,
                  right: 0,
                  height: 3,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: FractionallySizedBox(
                      widthFactor: 0.78,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.transparent,
                              accent.withOpacity(0.12),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (selected)
                Positioned(
                  bottom: 1,
                  left: 0,
                  right: 0,
                  height: 3,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      widthFactor: 0.78,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.transparent,
                              accent.withOpacity(0.10),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (selected)
                Positioned(
                  left: 1,
                  top: 0,
                  bottom: 0,
                  width: 3,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      heightFactor: 0.78,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              accent.withOpacity(0.10),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (selected)
                Positioned(
                  right: 1,
                  top: 0,
                  bottom: 0,
                  width: 3,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FractionallySizedBox(
                      heightFactor: 0.78,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              accent.withOpacity(0.10),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (!selected)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withOpacity(0.10),
                          Colors.white.withOpacity(0.04),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),
              Center(
                child: _GlowingIcon(
                  icon: icon,
                  size: 30,
                  color: selected ? accent : Colors.black.withOpacity(0.38),
                  glowColor: selected ? accent : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlowingIcon extends StatelessWidget {
  const _GlowingIcon({
    required this.icon,
    required this.size,
    required this.color,
    this.glowColor = Colors.transparent,
  });

  final IconData icon;
  final double size;
  final Color color;
  final Color glowColor;

  @override
  Widget build(BuildContext context) {
    // If no glow requested, render a plain icon (no blur/outline)
    if (glowColor == Colors.transparent) {
      return Icon(icon, size: size, color: color);
    }

    // Use Text to leverage Font shadow for a soft outline under the icon
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(
          icon,
          size: size + 2.0,
          color: Colors.black.withOpacity(0.55),
        ),
        // Soft halo hugging the icon glyph
        Text(
          String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: size,
            color: Colors.transparent,
            shadows: [
              Shadow(color: glowColor.withOpacity(0.35), blurRadius: 18),
              Shadow(color: glowColor.withOpacity(0.20), blurRadius: 8),
            ],
          ),
        ),
        // Visible icon on top
        Icon(icon, size: size, color: color),
      ],
    );
  }
}
