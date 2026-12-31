import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/showcase/presentation/widgets/demo_block.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class InputsSection extends StatefulWidget {
  const InputsSection({super.key});

  @override
  State<InputsSection> createState() => _InputsSectionState();
}

class _InputsSectionState extends State<InputsSection> {
  String? _team = 'takeo';
  String? _farmer;
  DateTime? _date;
  TimeOfDay? _time;

  static const List<AppOption<String>> _farmers = <AppOption<String>>[
    AppOption<String>(value: '1', label: 'Chea Sophea', description: 'Takeo, 0.8 hectares'),
    AppOption<String>(value: '2', label: 'Keo Pisey', description: 'Kampot, 1.2 hectares'),
    AppOption<String>(value: '3', label: 'Nou Samnang', description: 'Takeo, 0.5 hectares'),
    AppOption<String>(value: '4', label: 'Pich Chenda', description: 'Battambang, 2 hectares'),
    AppOption<String>(value: '5', label: 'Sao Veasna', description: 'Battambang, 3.4 hectares'),
  ];

  @override
  Widget build(BuildContext context) => DemoList(
    children: <Widget>[
      const DemoBlock(
        title: 'Search',
        note: 'Waits for a short pause before it searches.',
        child: AppSearchField(hint: 'Search farmers', onChanged: _ignore),
      ),
      const DemoBlock(
        title: 'Text fields',
        note: 'The label stays visible. An error says what to do.',
        child: FormSection(
          title: 'Farm details',
          description: 'All fields are needed unless marked.',
          columns: 2,
          children: <Widget>[
            AppTextField(label: 'Farm name', hint: 'Canal field'),
            AppTextField(
              label: 'Size',
              initialValue: '0.8',
              suffixText: 'hectares',
              helper: 'One decimal is enough.',
            ),
            AppTextField(
              label: 'Email',
              initialValue: 'sok.dara@example',
              prefixIcon: AppIcons.mail,
              errorText: 'Use an address like name@company.com',
            ),
            AppPasswordField(helper: 'At least 8 characters.'),
            AppTextField(label: 'Farm number', initialValue: 'F-2041', enabled: false),
            AppTextField(label: 'Notes', optional: true, maxLines: 3),
          ],
        ),
      ),
      DemoBlock(
        title: 'Dropdowns',
        note: 'A menu for a few options, a searchable list for many.',
        child: AppCard(
          child: Column(
            children: <Widget>[
              AppDropdown<String>(
                label: 'Team',
                value: _team,
                onChanged: (String? v) => setState(() => _team = v),
                options: const <AppOption<String>>[
                  AppOption<String>(value: 'takeo', label: 'Takeo'),
                  AppOption<String>(value: 'kampot', label: 'Kampot'),
                  AppOption<String>(value: 'battambang', label: 'Battambang'),
                ],
              ),
              const Gap.md(),
              AppSearchableDropdown<String>(
                label: 'Farmer',
                value: _farmer,
                options: _farmers,
                onChanged: (String v) => setState(() => _farmer = v),
              ),
            ],
          ),
        ),
      ),
      DemoBlock(
        title: 'Date and time',
        child: AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: AppDateField(
                  label: 'Visit on',
                  value: _date,
                  firstDate: DateTime.now().dayOnly,
                  lastDate: DateTime.now().dayOnly.add(const Duration(days: 365)),
                  onChanged: (DateTime d) => setState(() => _date = d),
                ),
              ),
              const Gap.md(),
              Expanded(
                child: AppTimeField(
                  label: 'At',
                  value: _time,
                  onChanged: (TimeOfDay t) => setState(() => _time = t),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  static void _ignore(String _) {}
}
