import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Arka plandaki renkli "aurora" ışıkları: koyu zeminde bulanık mor, turkuaz ve pembe lekeler.
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: AppColors.background)),
        const _Blob(
          alignment: Alignment(-1.3, -1.1),
          color: AppColors.primary,
          size: 420,
          opacity: 0.38,
        ),
        const _Blob(
          alignment: Alignment(1.4, -0.2),
          color: AppColors.accent,
          size: 340,
          opacity: 0.22,
        ),
        const _Blob(
          alignment: Alignment(-0.6, 1.3),
          color: AppColors.hot,
          size: 380,
          opacity: 0.2,
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({
    required this.alignment,
    required this.color,
    required this.size,
    required this.opacity,
  });

  final Alignment alignment;
  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: opacity),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Buzlu cam panel: arkasını bulanıklaştırır, ince parlak kenarlı.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding = EdgeInsets.zero,
    this.tint = 0.06,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double tint;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: r,
            color: Colors.white.withValues(alpha: tint),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// İmza geçişli (mor -> turkuaz) yazı.
class GradientText extends StatelessWidget {
  const GradientText(
    this.text, {
    super.key,
    this.style,
    this.gradient = AppColors.signature,
  });

  final String text;
  final TextStyle? style;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.srcIn,
    shaderCallback: (b) => gradient.createShader(Offset.zero & b.size),
    child: Text(text, style: style),
  );
}

/// İmza geçişli ilerleme çubuğu.
class GradientProgress extends StatelessWidget {
  const GradientProgress({super.key, required this.value, this.height = 6});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: Colors.white.withValues(alpha: 0.08)),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value.clamp(0, 1),
            child: const DecoratedBox(
              decoration: BoxDecoration(gradient: AppColors.signature),
            ),
          ),
        ],
      ),
    ),
  );
}
