import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';
import 'package:nff_farmer_app/features/photos/presentation/cubit/photos_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// The photos of one record, small. Tap one to see it big.
class RecordPhotos extends StatelessWidget {
  const RecordPhotos({required this.recordId, super.key});

  final String recordId;

  static void _open(BuildContext context, String path) => showDialog<void>(
    context: context,
    builder: (BuildContext context) => Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          InteractiveViewer(child: Image.file(File(path))),
          Align(
            alignment: Alignment.topRight,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: RoundIconButton(
                  icon: AppIcons.close,
                  label: context.tr('Close'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final List<WorkPhoto> photos =
        context.watch<PhotosCubit>().state[recordId] ?? const <WorkPhoto>[];
    if (photos.isEmpty) {
      return const SizedBox();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: <Widget>[
          for (final WorkPhoto p in photos)
            if (p.path case final String path)
              Semantics(
                button: true,
                label: context.tr('Photo'),
                child: InkWell(
                  onTap: () => _open(context, path),
                  child: ClipRRect(
                    borderRadius: context.shape.small,
                    child: Image.file(
                      File(path),
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      cacheWidth: 216,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              )
            else
              Tooltip(
                message: context.tr('This photo is still on your other phone'),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: context.colors.surfaceMuted,
                    borderRadius: context.shape.small,
                  ),
                  child: Icon(AppIcons.camera, color: context.colors.heading),
                ),
              ),
        ],
      ),
    );
  }
}
