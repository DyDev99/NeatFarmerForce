import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/showcase/presentation/widgets/demo_block.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Components drawn for work in the field: big, with a picture and few words.
class FarmSection extends StatefulWidget {
  const FarmSection({super.key});

  @override
  State<FarmSection> createState() => _FarmSectionState();
}

class _FarmSectionState extends State<FarmSection> {
  final Set<String> _crops = <String>{'Rice'};
  String _when = 'This month';
  int _bags = 1;
  bool _done = false;
  bool _agree = false;
  bool _reminder = true;

  @override
  Widget build(BuildContext context) => DemoList(
    children: <Widget>[
      const DemoBlock(title: 'Logo', note: 'Follows the theme.', child: _Logo()),
      DemoBlock(
        title: 'Picture tiles',
        note: 'Choose by picture. A check mark shows when more than one can be chosen.',
        child: Row(
          spacing: 12,
          children: <Widget>[
            for (final (String name, String file) in const <(String, String)>[
              ('Rice', 'rice'),
              ('Corn', 'corn'),
              ('Bananas', 'banana'),
            ])
              Expanded(
                child: PictureTile(
                  picture: AppPicture('assets/pictures/crop_$file.svg'),
                  label: name,
                  showCheck: true,
                  selected: _crops.contains(name),
                  onTap: () => setState(
                    () => _crops.contains(name) ? _crops.remove(name) : _crops.add(name),
                  ),
                ),
              ),
          ],
        ),
      ),
      DemoBlock(
        title: 'Option buttons',
        note: 'Pick one, without opening a menu.',
        child: Row(
          spacing: 8,
          children: <Widget>[
            for (final String when in const <String>['This week', 'This month'])
              Expanded(
                child: OptionButton(
                  label: when,
                  selected: when == _when,
                  onTap: () => setState(() => _when = when),
                ),
              ),
          ],
        ),
      ),
      DemoBlock(
        title: 'Stepper',
        note: 'Numbers without a keyboard.',
        child: AppStepper(
          value: '$_bags',
          unit: _bags == 1 ? 'bag' : 'bags',
          onLess: _bags > 1 ? () => setState(() => _bags--) : null,
          onMore: () => setState(() => _bags++),
        ),
      ),
      DemoBlock(
        title: 'Leaf check, agree box and switch row',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: <Widget>[
            InkWell(
              onTap: () => setState(() => _done = !_done),
              child: Row(
                spacing: 14,
                children: <Widget>[
                  LeafCheck(checked: _done),
                  Text('Let water in', style: context.text.titleMedium),
                ],
              ),
            ),
            AgreeBox(
              value: _agree,
              label: 'I agree to the rules.',
              errorText: _agree ? null : 'Tap the box first, if you agree.',
              onChanged: (bool v) => setState(() => _agree = v),
            ),
            SwitchRow(
              title: 'Water',
              subtitle: 'When a farm needs water',
              value: _reminder,
              onChanged: (bool v) => setState(() => _reminder = v),
            ),
          ],
        ),
      ),
      const DemoBlock(
        title: 'Notes',
        note: 'One thing to know or to do now.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: <Widget>[
            NoteBox(title: 'Let water in today', text: 'Last watered 6 days ago'),
            NoteBox(quiet: true, text: 'January: spent 120,000, earned 150,000'),
          ],
        ),
      ),
      DemoBlock(
        title: 'Value bars',
        child: Column(
          children: <Widget>[
            for (final (String label, String value, double part)
                in const <(String, String, double)>[
                  ('Fertilizer', '360,000', 1),
                  ('Workers', '240,000', .67),
                ])
              ValueBar(label: label, value: value, fraction: part, color: context.scheme.primary),
          ],
        ),
      ),
      DemoBlock(
        title: 'Dashed, pill and round buttons',
        note: 'Dashed adds something new. Pill and round float over a map or a photo.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: <Widget>[
            DashedButton(label: 'Add a farm', icon: AppIcons.add, onPressed: () {}),
            Row(
              spacing: 12,
              children: <Widget>[
                PillButton(label: 'Map', icon: AppIcons.map, quiet: true, onPressed: () {}),
                RoundIconButton(icon: AppIcons.locate, label: 'Where I am', onPressed: () {}),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) =>
      const Align(alignment: AlignmentDirectional.centerStart, child: AppLogo(width: 200));
}
