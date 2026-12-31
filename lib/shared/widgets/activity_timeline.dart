import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/widgets/icon_tile.dart';

/// One step in an [ActivityTimeline].
@immutable
class TimelineEntry {
  const TimelineEntry({
    required this.title,
    required this.time,
    required this.icon,
    this.detail,
    this.tone = AppTone.neutral,
  });

  final String title;
  final String? detail;
  final String time;
  final IconData icon;
  final AppTone tone;
}

/// What happened, newest first, joined by a line.
class ActivityTimeline extends StatelessWidget {
  const ActivityTimeline({required this.entries, super.key});

  final List<TimelineEntry> entries;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      for (final (int i, TimelineEntry entry) in entries.indexed)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Column(
                children: <Widget>[
                  IconTile(icon: entry.icon, tone: entry.tone, size: 36),
                  if (i < entries.length - 1)
                    Expanded(child: Container(width: 2, color: context.colors.border)),
                ],
              ),
              const Gap.sm(),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 6, bottom: i < entries.length - 1 ? 20 : 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(entry.title, style: context.text.titleSmall),
                      if (entry.detail != null) Text(entry.detail!, style: context.text.bodyMedium),
                      Text(entry.time, style: context.text.bodySmall),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
