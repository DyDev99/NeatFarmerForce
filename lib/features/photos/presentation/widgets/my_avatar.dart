import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';
import 'package:nff_farmer_app/features/photos/presentation/cubit/photos_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// The photo of the farmer, for a place that is [width] wide. Null without one,
/// or while it is still on another phone.
ImageProvider? watchMyPhoto(BuildContext context, {required double width}) {
  final String? path = context.select<PhotosCubit, String?>(
    (PhotosCubit c) => c.state[profilePhoto]?.last.path,
  );
  return path == null
      ? null
      : ResizeImage(
          FileImage(File(path)),
          width: (width * MediaQuery.devicePixelRatioOf(context)).round(),
        );
}

/// The farmer who uses the app: the photo, or the first letters of [name].
class MyAvatar extends StatelessWidget {
  const MyAvatar({required this.name, required this.size, super.key});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => AppAvatar(
    name: name,
    size: size,
    image: watchMyPhoto(context, width: size),
  );
}

enum _Way { camera, photos, remove }

/// Asks where the new photo comes from, and keeps it.
Future<void> changeMyPhoto(BuildContext context) async {
  final PhotosCubit cubit = context.read<PhotosCubit>();
  final bool has = cubit.state[profilePhoto]?.isNotEmpty ?? false;
  final _Way? way = await AppBottomSheet.show<_Way>(
    context,
    title: context.tr('Your photo'),
    builder: (BuildContext context) => Column(
      children: <Widget>[
        for (final (_Way way, IconData icon, String text) in <(_Way, IconData, String)>[
          (_Way.camera, AppIcons.camera, 'Take a photo'),
          (_Way.photos, AppIcons.photos, 'Choose from your photos'),
          if (has) (_Way.remove, AppIcons.delete, 'Remove this photo'),
        ])
          SettingRow(
            icon: icon,
            title: context.tr(text),
            danger: way == _Way.remove,
            onTap: () => Navigator.of(context).pop(way),
          ),
      ],
    ),
  );
  if (way == null) {
    return;
  }
  final PhotoResult result = way == _Way.remove
      ? await cubit.removeProfile()
      : await cubit.changeProfile(camera: way == _Way.camera);
  if (!context.mounted) {
    return;
  }
  switch (result) {
    case PhotoResult.closed:
      break;
    case PhotoResult.saved:
      AppToast.success(context, context.tr('Saved'));
    case PhotoResult.noCamera:
      AppToast.error(
        context,
        context.tr('The camera did not open. Allow it in the settings of your phone.'),
      );
    case PhotoResult.failed:
      AppToast.error(context, context.tr('This photo did not work. Choose another one.'));
  }
}
