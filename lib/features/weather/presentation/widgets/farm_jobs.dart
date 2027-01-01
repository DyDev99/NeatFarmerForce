import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// What the farm has on one day. Nothing when there is nothing.
class FarmJobs extends StatelessWidget {
  const FarmJobs({required this.events, super.key});

  final List<FarmEvent> events;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: <Widget>[
      for (final FarmEvent e in events)
        NoteBox(
          title: context.tr(e.kind.label),
          text: context.tr('Your job on this day'),
          trailing: AppPicture(e.kind.work.picture, size: 40),
        ),
    ],
  );
}
