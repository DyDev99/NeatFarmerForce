import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/widgets/icon_tile.dart';

/// What a [NotificationPanel] needs to draw one message.
@immutable
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    this.tone = AppTone.info,
    this.unread = false,
  });

  final String id;
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final AppTone tone;
  final bool unread;
}

/// A list of messages. Swipe one away when [onDismiss] is set.
class NotificationPanel extends StatelessWidget {
  const NotificationPanel({required this.items, required this.onTap, super.key, this.onDismiss});

  final List<NotificationItem> items;
  final ValueChanged<NotificationItem> onTap;
  final ValueChanged<NotificationItem>? onDismiss;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      for (final (int i, NotificationItem item) in items.indexed) ...<Widget>[
        if (i > 0) const Divider(),
        if (onDismiss == null)
          _NotificationRow(item: item, onTap: () => onTap(item))
        else
          Dismissible(
            key: ValueKey<String>(item.id),
            onDismissed: (_) => onDismiss!(item),
            background: ColoredBox(
              color: context.tone(AppTone.danger).soft,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  for (int side = 0; side < 2; side++)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Icon(AppIcons.delete, color: context.tone(AppTone.danger).onSoft),
                    ),
                ],
              ),
            ),
            child: _NotificationRow(item: item, onTap: () => onTap(item)),
          ),
      ],
    ],
  );
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.item, required this.onTap});

  final NotificationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: item.unread ? 'New' : null,
    child: Material(
      color: context.scheme.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.card,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              IconTile(icon: item.icon, tone: item.tone),
              const Gap.sm(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.title,
                      style: context.text.titleSmall!.copyWith(
                        fontSize: 16,
                        fontWeight: item.unread ? AppFontWeight.semibold : AppFontWeight.medium,
                      ),
                    ),
                    Text(item.message, style: context.text.bodyMedium),
                    const Gap.xxs(),
                    Text(item.time, style: context.text.bodySmall),
                  ],
                ),
              ),
              if (item.unread)
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(left: AppSpacing.xs, top: 6),
                  decoration: BoxDecoration(color: context.scheme.primary, shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
