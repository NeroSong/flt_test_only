import 'package:flutter/material.dart';
import 'package:flt_test_only/neumorphic_segment_bar.dart';

class RadioPage extends StatefulWidget {
  const RadioPage({super.key});

  @override
  State<RadioPage> createState() => _RadioPageState();
}

class _RadioPageState extends State<RadioPage> {
  int _index = 1;

  final _icons = const <IconData>[
    Icons.cloudy_snowing,
    Icons.park_rounded,
    Icons.local_fire_department_rounded,
    Icons.flight_rounded,
    Icons.nightlight_round,
    Icons.menu_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF232429),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Original component
                NeumorphicSegmentBar(
                  icons: _icons,
                  selectedIndex: _index,
                  onChanged: (i) => setState(() => _index = i),
                ),
                // Page-level sheen overlay (does not intercept taps)
                Positioned.fill(
                  child: IgnorePointer(
                    child: _PressedSheenOverlay(
                      selectedIndex: _index,
                      count: _icons.length,
                      accent: const Color(0xFF99F6E4),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              '选中: ${_index + 1}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white60,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PressedSheenOverlay extends StatelessWidget {
  const _PressedSheenOverlay({
    required this.selectedIndex,
    required this.count,
    required this.accent,
  });

  final int selectedIndex;
  final int count;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    // This overlay sizes itself to the NeumorphicSegmentBar via the surrounding Stack.
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        if (size.width == 0 || size.height == 0 || count <= 0) {
          return const SizedBox.shrink();
        }

        // Heuristic insets to align to button outer edge (matches component's internal paddings/grooves visually)
        const horizontalPadding = 12.0; // NeumorphicSegmentBar default padding
        const verticalPadding = 12.0; // default padding
        const groove = 2.0; // internal groove and gaps

        // Inner row area (approximate where buttons sit)
        final innerLeft = horizontalPadding + groove;
        final innerRight = size.width - (horizontalPadding + groove);
        final innerTop = verticalPadding + groove;
        final innerBottom = size.height - (verticalPadding + groove);
        final innerWidth = (innerRight - innerLeft).clamp(0.0, size.width);

        final segWidth = innerWidth / count;
        final clampedIndex = selectedIndex.clamp(0, count - 1);
        final segLeft = innerLeft + segWidth * clampedIndex;
        final segRight = segLeft + segWidth;

        // Sheen geometry
        const bandTopBottom = 1.2; // Narrower top/bottom bands
        const bandLeftRight = 3.4; // Even wider left/right bands
        const edgeInsetHorizontal = 1.0; // Make horizontal bands longer
        const overhang = 2.0; // Move sheen further into the groove

        return Stack(
          children: [
            // Top sheen
            Positioned(
              left: segLeft + edgeInsetHorizontal,
              right: size.width - segRight + edgeInsetHorizontal,
              top: innerTop - overhang,
              height: bandTopBottom,
              child:
                  _SheenBand.horizontal(accent: accent, dark: 0.40, mid: 0.52),
            ),
            // Bottom sheen
            Positioned(
              left: segLeft + edgeInsetHorizontal,
              right: size.width - segRight + edgeInsetHorizontal,
              bottom:
                  size.height - innerBottom - overhang, // fix bottom position
              height: bandTopBottom,
              child:
                  _SheenBand.horizontal(accent: accent, dark: 0.38, mid: 0.44),
            ),
            // Left sheen
            Positioned(
              left: segLeft - overhang,
              top: innerTop + (innerBottom - innerTop) / 4,
              bottom: innerTop + (innerBottom - innerTop) / 4,
              width: bandLeftRight,
              child: _SheenBand.vertical(accent: accent, dark: 0.24, mid: 0.18),
            ),
            // Right sheen
            Positioned(
              left: segRight - bandLeftRight + overhang,
              top: innerTop + (innerBottom - innerTop) / 4,
              bottom: innerTop + (innerBottom - innerTop) / 4,
              width: bandLeftRight,
              child: _SheenBand.vertical(accent: accent, dark: 0.24, mid: 0.18),
            ),
          ],
        );
      },
    );
  }
}

class _SheenBand extends StatelessWidget {
  const _SheenBand._({
    required this.gradient,
  });

  factory _SheenBand.horizontal(
      {required Color accent, double dark = 0.32, double mid = 0.24}) {
    return _SheenBand._(
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.black.withOpacity(dark),
          accent.withOpacity(mid),
          Colors.black.withOpacity(dark),
        ],
        stops: const [0.0, 0.5, 1.0],
      ),
    );
  }

  factory _SheenBand.vertical(
      {required Color accent, double dark = 0.32, double mid = 0.24}) {
    return _SheenBand._(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withOpacity(dark),
          accent.withOpacity(mid),
          Colors.black.withOpacity(dark),
        ],
        stops: const [0.0, 0.5, 1.0],
      ),
    );
  }

  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
    );
  }
}
