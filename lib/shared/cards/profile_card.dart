import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/buttons/app_icon_button.dart';
import 'package:nff_farmer_app/shared/cards/app_card.dart';
import 'package:nff_farmer_app/shared/widgets/app_avatar.dart';
import 'package:nff_farmer_app/shared/widgets/app_badge.dart';

/// A person: who they are, what they do, how to reach them.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    required this.name,
    required this.role,
    super.key,
    this.detail,
    this.image,
    this.badge,
    this.badgeTone = AppTone.success,
    this.onTap,
    this.onCall,
    this.onMail,
  });

  final String name;
  final String role;
  final String? detail;
  final ImageProvider? image;
  final String? badge;
  final AppTone badgeTone;
  final VoidCallback? onTap;
  final VoidCallback? onCall;
  final VoidCallback? onMail;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Row(
      children: <Widget>[
        AppAvatar(name: name, image: image, size: 60),
        const Gap.sm(),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(name, style: context.text.titleMedium),
              Text(role, style: context.text.bodyMedium),
              if (detail != null) Text(detail!, style: context.text.bodySmall),
              if (badge != null) ...<Widget>[
                const Gap.xs(),
                AppBadge(label: badge!, tone: badgeTone),
              ],
            ],
          ),
        ),
        if (onCall != null)
          AppIconButton(icon: AppIcons.phone, label: 'Call $name', onPressed: onCall),
        if (onMail != null)
          AppIconButton(icon: AppIcons.mail, label: 'Email $name', onPressed: onMail),
      ],
    ),
  );
}
