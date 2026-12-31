import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/showcase/presentation/sections/buttons_section.dart';
import 'package:nff_farmer_app/features/showcase/presentation/sections/cards_section.dart';
import 'package:nff_farmer_app/features/showcase/presentation/sections/choices_section.dart';
import 'package:nff_farmer_app/features/showcase/presentation/sections/data_section.dart';
import 'package:nff_farmer_app/features/showcase/presentation/sections/dialogs_section.dart';
import 'package:nff_farmer_app/features/showcase/presentation/sections/farm_section.dart';
import 'package:nff_farmer_app/features/showcase/presentation/sections/feedback_section.dart';
import 'package:nff_farmer_app/features/showcase/presentation/sections/foundations_section.dart';
import 'package:nff_farmer_app/features/showcase/presentation/sections/inputs_section.dart';
import 'package:nff_farmer_app/features/showcase/presentation/sections/navigation_section.dart';

/// The chapters of the showcase. To add one, add a value here.
enum ShowcaseCategory {
  foundations('Foundations', AppIcons.brand, FoundationsSection()),
  farm('In the field', AppIcons.map, FarmSection()),
  buttons('Buttons', AppIcons.add, ButtonsSection()),
  inputs('Inputs', AppIcons.edit, InputsSection()),
  choices('Choices', AppIcons.check, ChoicesSection()),
  cards('Cards', AppIcons.document, CardsSection()),
  data('Data', AppIcons.chart, DataSection()),
  navigation('Navigation', AppIcons.menu, NavigationSection()),
  dialogs('Dialogs', AppIcons.info, DialogsSection()),
  feedback('Feedback', AppIcons.notifications, FeedbackSection());

  const ShowcaseCategory(this.label, this.icon, this.section);

  final String label;
  final IconData icon;
  final Widget section;
}
