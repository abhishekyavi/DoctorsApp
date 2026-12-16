import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// On wide screens, shows the app as a centered phone-width column.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const width = AppTheme.maxContentWidth;
        if (constraints.maxWidth <= width) {
          return child;
        }
        final palette = context.palette;
        final media = MediaQuery.of(context);
        return ColoredBox(
          color: palette.outerCanvas,
          child: Center(
            child: Container(
              width: width,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 40,
                  ),
                ],
              ),
              child: ClipRect(
                child: MediaQuery(
                  data: media.copyWith(
                    size: Size(width, constraints.maxHeight),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
