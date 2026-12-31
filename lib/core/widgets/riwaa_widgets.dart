import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/riwaa_theme.dart';

String arabicNumber(int value) => arabicDigits('$value');

/// يحوّل الأرقام في أي نص إلى أرقام عربية.
String arabicDigits(String value) => value.replaceAllMapped(
  RegExp(r'[0-9]'),
  (match) => '٠١٢٣٤٥٦٧٨٩'[int.parse(match[0]!)],
);

class RiwaaPage extends StatelessWidget {
  const RiwaaPage({
    super.key,
    required this.title,
    this.caption,
    required this.children,
  });
  final String title;
  final String? caption;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(17, 10, 17, 22),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: context.ui.textTheme.headlineSmall?.copyWith(
                color: context.ink,
                fontWeight: FontWeight.w800,
                height: 1.55,
              ),
            ),
            if (caption != null) ...[
              const SizedBox(height: 2),
              Muted(caption!),
            ],
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class Muted extends StatelessWidget {
  const Muted(
    this.text, {
    super.key,
    this.align,
    this.color,
    this.maxLines,
  });
  final String text;
  final TextAlign? align;
  final Color? color;
  final int? maxLines;
  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: context.ui.textTheme.bodySmall?.copyWith(
      color: color ?? context.muted,
      height: 1.6,
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 6),
    child: Text(
      text,
      style: context.ui.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.border,
    this.padding = const EdgeInsets.all(13),
  });
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final Color? border;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Material(
    color:
        color ?? context.ui.cardTheme.color ?? context.ui.colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: border ?? context.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class IconChip extends StatelessWidget {
  const IconChip(this.icon, {super.key, this.bronze = false});
  final IconData icon;
  final bool bronze;
  @override
  Widget build(BuildContext context) => Container(
    width: 35,
    height: 35,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: bronze ? RiwaaColors.gold : context.tint,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(
      icon,
      size: 20,
      color: bronze ? RiwaaColors.ink : context.brand,
    ),
  );
}

class RowPanel extends StatelessWidget {
  const RowPanel({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.bronze = false,
    this.trailing,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool bronze;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final stack =
            trailing != null &&
            (constraints.maxWidth < 250 ||
                MediaQuery.textScalerOf(context).scale(14) > 21);
        final summary = Row(
          children: [
            IconChip(icon, bronze: bronze),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (subtitle != null) Muted(subtitle!),
                ],
              ),
            ),
            if (!stack && trailing != null) ...[
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * .45,
                ),
                child: trailing!,
              ),
            ] else if (onTap != null && trailing == null)
              const Icon(Icons.chevron_right, size: 19),
          ],
        );
        if (!stack) return summary;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [summary, const SizedBox(height: 7), trailing!],
        );
      },
    ),
  );
}

class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.tiles});
  final List<Widget> tiles;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final narrow =
          constraints.maxWidth < 270 ||
          MediaQuery.textScalerOf(context).scale(14) > 22;
      final width = narrow
          ? constraints.maxWidth
          : (constraints.maxWidth - 8) / 2;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final tile in tiles) SizedBox(width: width, child: tile),
        ],
      );
    },
  );
}

class FeatureTile extends StatelessWidget {
  const FeatureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.bronze = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool bronze;
  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconChip(icon, bronze: bronze),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        Muted(subtitle),
      ],
    ),
  );
}

class EmptyPanel extends StatelessWidget {
  const EmptyPanel({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
  });
  final IconData icon;
  final String title;
  final String detail;
  @override
  Widget build(BuildContext context) => Panel(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
      child: Column(
        children: [
          IconChip(icon),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Muted(detail, align: TextAlign.center),
        ],
      ),
    ),
  );
}

class ChoiceStrip extends StatelessWidget {
  const ChoiceStrip({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: context.tint,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Semantics(
              selected: index == i,
              child: TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 45),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 5,
                  ),
                  backgroundColor: index == i ? RiwaaColors.green : null,
                  foregroundColor: index == i ? Colors.white : context.ink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                onPressed: () => onChanged(i),
                child: Text(labels[i], textAlign: TextAlign.center),
              ),
            ),
          ),
      ],
    ),
  );
}

class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    required this.label,
    required this.onChanged,
    this.controller,
  });
  final String label;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.search, size: 20),
      isDense: true,
      filled: true,
      fillColor: context.tint,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

class GeometricLines extends CustomPainter {
  const GeometricLines(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;
    final center = Offset(size.width * 0.25, size.height * 0.48);
    final radius = math.min(size.width, size.height * 1.9) * 0.39;
    for (var layer = 0; layer < 4; layer++) {
      final path = Path();
      for (var point = 0; point < 16; point++) {
        final angle = math.pi * (point / 8 + layer * .09);
        final r = radius * (point.isEven ? 1 : 0.77) * (1 - layer * .09);
        final p = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
        if (point == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(path..close(), brush);
    }
  }

  @override
  bool shouldRepaint(GeometricLines oldDelegate) => color != oldDelegate.color;
}

class CountRing extends StatelessWidget {
  const CountRing({
    super.key,
    required this.value,
    required this.label,
    required this.color,
    this.onTap,
    this.background,
    this.borderColor,
    this.caption,
  });
  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  /// تعبئة الدائرة (السبحة) وحدودها، واختياريًا سطر إرشادي أسفل الرقم.
  final Color? background;
  final Color? borderColor;
  final String? caption;
  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      constraints: const BoxConstraints(minWidth: 145, minHeight: 145),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: background,
        border: Border.all(color: borderColor ?? color, width: 2.5),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 39,
                    height: 1.25,
                  ),
                ),
                Muted(
                  label,
                  align: TextAlign.center,
                  color: background == null ? null : Colors.white70,
                ),
                if (caption != null) ...[
                  const SizedBox(height: 6),
                  Muted(
                    caption!,
                    align: TextAlign.center,
                    color: background == null ? null : Colors.white60,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
