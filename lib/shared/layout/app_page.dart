import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/buttons/app_icon_button.dart';

/// The frame of a normal page: an optional picture, a title with a back
/// arrow, a scrolling body, and buttons that stay at the bottom, where the
/// thumb is.
class AppPage extends StatelessWidget {
  const AppPage({
    required this.children,
    super.key,
    this.title,
    this.subtitle,
    this.trailing,
    this.hero,
    this.footer = const <Widget>[],
    this.showBack = true,
    this.onBack,
    this.bodyGap = 0,
  });

  final String? title;
  final String? subtitle;

  /// Beside the title, on the right.
  final Widget? trailing;

  /// Full width, above the title, reaching under the status bar.
  final Widget? hero;
  final List<Widget> children;
  final List<Widget> footer;
  final bool showBack;
  final VoidCallback? onBack;

  /// Space between [children].
  final double bodyGap;

  /// Pages do not grow wider than this on tablets.
  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ?hero,
                    if (title != null)
                      PageTitle(
                        title: title!,
                        subtitle: subtitle,
                        trailing: trailing,
                        belowStatusBar: hero == null,
                        onBack: showBack
                            ? (onBack ?? () => Navigator.of(context).maybePop())
                            : null,
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: bodyGap,
                        children: children,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (footer.isNotEmpty) PageFooter(children: footer),
          ],
        ),
      ),
    ),
  );
}

class PageTitle extends StatelessWidget {
  const PageTitle({
    required this.title,
    super.key,
    this.subtitle,
    this.trailing,
    this.onBack,
    this.belowStatusBar = true,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool belowStatusBar;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      onBack == null ? 20 : 8,
      belowStatusBar ? MediaQuery.paddingOf(context).top + 20 : AppSpacing.md,
      20,
      AppSpacing.sm,
    ),
    child: Row(
      // What stands on the right belongs to the title, not to a long subtitle.
      crossAxisAlignment: trailing == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: <Widget>[
        if (onBack != null) ...<Widget>[
          AppIconButton(icon: AppIcons.back, label: context.tr('Back'), onPressed: onBack),
          const Gap.xxs(),
        ],
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.touch),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(header: true, child: Text(title, style: context.text.headlineMedium)),
                if (subtitle != null) Text(subtitle!, style: context.text.bodyMedium),
              ],
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Stacked buttons at the bottom of a page.
class PageFooter extends StatelessWidget {
  const PageFooter({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, AppSpacing.sm, 20, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: children,
      ),
    ),
  );
}
