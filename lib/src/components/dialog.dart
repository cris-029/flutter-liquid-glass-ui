import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../core/surface.dart';
import '../core/theme.dart';
import 'button.dart';

/// Rise — a frosted glass pane that rises over the page while it waits.
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    required this.title,
    this.description,
    this.content,
    this.actions = const <Widget>[],
    this.alert = false,
  });

  final Widget title;
  final Widget? description;
  final Widget? content;
  final List<Widget> actions;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final theme = LiquidGlassTheme.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: LiquidGlassSurface(
        radius: 28,
        blur: 16,
        tintStrength: theme.isDark ? 0.72 : 0.9,
        elevation: 18,
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        semanticLabel: alert ? 'Alert' : 'Dialog',
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DefaultTextStyle(
                style: TextStyle(
                  color: theme.foregroundColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                child: title,
              ),
              if (description != null) ...[
                const SizedBox(height: 8),
                DefaultTextStyle(
                  style: TextStyle(
                    color: theme.mutedForegroundColor,
                    fontSize: 14,
                    height: 1.4,
                  ),
                  child: description!,
                ),
              ],
              if (content != null) ...[
                const SizedBox(height: 16),
                content!,
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      actions[i],
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows a [GlassDialog] with a fade + scale rise (380–460 ms).
Future<T?> showGlassDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool alert = false,
}) {
  final reduce = glassReduceMotion(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible && !alert,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration:
        reduce ? Duration.zero : const Duration(milliseconds: 420),
    pageBuilder: (context, animation, secondary) => builder(context),
    transitionBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Asks a yes/no question with Cancel first and a destructive confirm.
Future<bool> showGlassConfirm({
  required BuildContext context,
  required String title,
  String? description,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
}) async {
  final result = await showGlassDialog<bool>(
    context: context,
    alert: true,
    barrierDismissible: false,
    builder: (context) {
      return GlassDialog(
        alert: true,
        title: Text(title),
        description: description == null ? null : Text(description),
        actions: [
          GlassButton(
            material: GlassMaterial.clear,
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelLabel),
          ),
          GlassButton(
            material: GlassMaterial.tinted,
            tint: 1.0,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
