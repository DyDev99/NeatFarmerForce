import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/showcase/presentation/widgets/demo_block.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class ButtonsSection extends StatelessWidget {
  const ButtonsSection({super.key});

  static void _nothing() {}

  @override
  Widget build(BuildContext context) => const DemoList(
    children: <Widget>[
      DemoBlock(
        title: 'Variants',
        note: 'One primary button on a screen. Everything else is quieter.',
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            AppButton(label: 'Primary', onPressed: _nothing),
            AppButton.secondary(label: 'Secondary', onPressed: _nothing),
            AppButton.outlined(label: 'Outlined', onPressed: _nothing),
            AppButton.text(label: 'Text', onPressed: _nothing),
            AppButton.danger(label: 'Danger', onPressed: _nothing),
          ],
        ),
      ),
      DemoBlock(
        title: 'Sizes',
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            AppButton(label: 'Small', size: AppButtonSize.small, onPressed: _nothing),
            AppButton(label: 'Medium', onPressed: _nothing),
            AppButton(label: 'Large', size: AppButtonSize.large, onPressed: _nothing),
          ],
        ),
      ),
      DemoBlock(
        title: 'With an icon',
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            AppButton(label: 'New request', icon: AppIcons.add, onPressed: _nothing),
            AppButton.outlined(label: 'Download', icon: AppIcons.download, onPressed: _nothing),
            AppButton.danger(label: 'Delete', icon: AppIcons.delete, onPressed: _nothing),
          ],
        ),
      ),
      DemoBlock(
        title: 'Loading and disabled',
        note: 'A loading button keeps its width. Tap Save to see it.',
        child: _LoadingDemo(),
      ),
      DemoBlock(
        title: 'Full width',
        child: AppButton(
          label: 'Send request',
          icon: AppIcons.send,
          size: AppButtonSize.large,
          expand: true,
          onPressed: _nothing,
        ),
      ),
      DemoBlock(
        title: 'Icon buttons',
        note: 'Each one has a name for screen readers, shown as a tooltip.',
        child: Wrap(
          spacing: AppSpacing.xs,
          children: <Widget>[
            AppIconButton(icon: AppIcons.search, label: 'Search', onPressed: _nothing),
            AppIconButton(icon: AppIcons.add, label: 'Add', filled: true, onPressed: _nothing),
            AppIconButton(
              icon: AppIcons.notifications,
              label: 'Alerts',
              badgeCount: 3,
              onPressed: _nothing,
            ),
            AppIconButton(icon: AppIcons.edit, label: 'Edit', onPressed: null),
          ],
        ),
      ),
    ],
  );
}

class _LoadingDemo extends StatefulWidget {
  const _LoadingDemo();

  @override
  State<_LoadingDemo> createState() => _LoadingDemoState();
}

class _LoadingDemoState extends State<_LoadingDemo> {
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: <Widget>[
      AppButton(label: 'Save changes', loading: _saving, onPressed: _save),
      AppButton.secondary(label: 'Saving', loading: true, onPressed: _save),
      const AppButton(label: 'Disabled', onPressed: null),
      const AppButton.outlined(label: 'Disabled', onPressed: null),
    ],
  );
}
