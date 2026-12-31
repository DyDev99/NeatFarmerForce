import 'package:nff_farmer_app/core/core.dart';

/// A photo, or the initials of [name] when there is none.
class AppAvatar extends StatelessWidget {
  const AppAvatar({required this.name, super.key, this.image, this.size = 44});

  final String name;
  final ImageProvider? image;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: name,
    image: true,
    excludeSemantics: true,
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.scheme.primaryContainer,
        borderRadius: size < 60 ? context.shape.small : context.shape.control,
        image: image == null ? null : DecorationImage(image: image!, fit: BoxFit.cover),
      ),
      child: image == null
          ? Text(
              AppFormat.initials(name),
              textScaler: TextScaler.noScaling,
              style: context.text.titleMedium!.copyWith(
                color: context.scheme.onPrimaryContainer,
                fontSize: size * .36,
                height: 1,
              ),
            )
          : null,
    ),
  );
}
