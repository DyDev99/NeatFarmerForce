import 'package:nff_farmer_app/core/core.dart';

/// A row in a list. Two lines and one trailing widget at most.
class AppListTile extends StatelessWidget {
  const AppListTile({
    required this.title,
    super.key,
    this.subtitle,
    this.leading,
    this.trailing,
    this.trailingText,
    this.onTap,
    this.showChevron = false,
    this.dense = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final String? trailingText;
  final VoidCallback? onTap;
  final bool showChevron;
  final bool dense;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: context.shape.small,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: dense ? AppSpacing.xs : AppSpacing.sm),
        child: Row(
          children: <Widget>[
            if (leading != null) ...<Widget>[leading!, const Gap.sm()],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(title, style: context.text.titleSmall!.copyWith(fontSize: 16)),
                  if (subtitle != null) Text(subtitle!, style: context.text.bodyMedium),
                ],
              ),
            ),
            if (trailingText != null) ...<Widget>[
              const Gap.xs(),
              Text(trailingText!, style: context.text.bodyMedium),
            ],
            if (trailing != null) ...<Widget>[const Gap.xs(), trailing!],
            if (showChevron) Icon(AppIcons.chevron, color: context.colors.textMuted),
          ],
        ),
      ),
    ),
  );
}

/// Rows with hairlines between them.
class AppListGroup extends StatelessWidget {
  const AppListGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      for (final (int i, Widget child) in children.indexed) ...<Widget>[
        if (i > 0) const Divider(),
        child,
      ],
    ],
  );
}
