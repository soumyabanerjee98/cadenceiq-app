import 'package:material_ui/material_ui.dart';

/// Soft-fades scrollable content as it moves under the status bar.
///
/// Wrap a full-page scroll view with the default constructor. For scroll views
/// with a pinned header, use [ProgressiveStatusBarFade.overlay] in a [Stack]
/// above the scrollable so the header stays crisp.
class ProgressiveStatusBarFade extends StatelessWidget {
  const ProgressiveStatusBarFade({
    super.key,
    required this.child,
    this.height = 120,
  }) : _overlay = false,
       backgroundColor = null;

  const ProgressiveStatusBarFade.overlay({
    super.key,
    this.height = 120,
    this.backgroundColor,
  }) : child = null,
       _overlay = true;

  final Widget? child;
  final double height;
  final bool _overlay;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    if (_overlay) {
      final Color bg =
          backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;
      final double topInset = MediaQuery.viewPaddingOf(context).top;
      final double fadeHeight = topInset + height;
      final double end = fadeHeight / MediaQuery.sizeOf(context).height;

      return IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                bg,
                bg.withValues(alpha: 0.85),
                bg.withValues(alpha: 0.45),
                bg.withValues(alpha: 0.15),
                bg.withValues(alpha: 0),
              ],
              stops: [
                0.0,
                end * 0.25,
                end * 0.5,
                end * 0.75,
                end.clamp(0.0, 1.0),
              ],
            ),
          ),
          child: SizedBox(height: fadeHeight),
        ),
      );
    }

    final double end = height / MediaQuery.sizeOf(context).height;

    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0x00FFFFFF),
            Color(0x26FFFFFF),
            Color(0x66FFFFFF),
            Color(0xB3FFFFFF),
            Color(0xFFFFFFFF),
          ],
          stops: [
            0.0,
            end * 0.25,
            end * 0.5,
            end * 0.75,
            end,
          ],
        ).createShader(bounds);
      },
      blendMode: BlendMode.dstIn,
      child: child!,
    );
  }
}