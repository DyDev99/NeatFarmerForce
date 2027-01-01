import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/records/presentation/open_speaking.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Choose the work by picture, or say it.
class RecordPage extends StatelessWidget {
  const RecordPage({super.key, this.farmId});

  /// Chosen already when the person comes from a farm.
  final String? farmId;

  @override
  Widget build(BuildContext context) => AppPage(
    title: context.tr('What did you do?'),
    footer: const <Widget>[_SpeakButton()],
    children: <Widget>[
      ResponsiveGrid(
        minItemWidth: 140,
        maxColumns: 2,
        children: <Widget>[
          for (final WorkKind kind in WorkKind.values)
            PictureTile(
              height: 112,
              picture: AppPicture(kind.picture, size: 48),
              label: context.tr(kind == WorkKind.other ? 'Other' : kind.label),
              onTap: () =>
                  context.open(AppRoute.recordDetails, arguments: (kind: kind, farmId: farmId)),
            ),
        ],
      ),
    ],
  );
}

class _SpeakButton extends StatelessWidget {
  const _SpeakButton();

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.accent,
    borderRadius: context.shape.card,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => openSpeaking(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          spacing: 16,
          children: <Widget>[
            Icon(AppIcons.microphone, size: 40, color: context.colors.onAccent),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.tr('Say it instead'),
                    style: context.text.titleLarge!.copyWith(color: context.colors.onAccent),
                  ),
                  Text(
                    context.tr('Talk, like a voice message'),
                    style: context.text.bodyMedium!.copyWith(color: context.colors.onAccent),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
