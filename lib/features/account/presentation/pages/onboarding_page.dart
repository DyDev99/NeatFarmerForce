import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/shared.dart';

@immutable
class _Slide {
  const _Slide(this.number, this.photo, this.title, this.text, this.alignment);

  final String number;
  final String photo;
  final String title;
  final String text;
  final Alignment alignment;
}

/// Three pictures that say what the app is for.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const List<_Slide> _slides = <_Slide>[
    _Slide(
      '1',
      'Rice fields of different ages along a path at sunrise',
      'All your farms in one place',
      'Rice, corn, bananas and more. See which one needs you today.',
      Alignment(-.4, 0),
    ),
    _Slide(
      '2',
      'A farmer walking barefoot beside his rice',
      'Write down the work as you do it',
      'Tap a picture or say it. It works in the field, even with no signal.',
      Alignment.center,
    ),
    _Slide(
      '3',
      'A farmer and a child leading two buffalo past a stilt house',
      'Go home knowing what each farm earns',
      'Your costs and sales add up by themselves, farm by farm.',
      Alignment(.4, 1),
    ),
  ];

  final PageController _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _show(int index) =>
      _pages.animateToPage(index, duration: AppMotion.normal, curve: AppMotion.curve);

  void _back() => _index == 0 ? context.back() : _show(_index - 1);

  void _next() => _index == _slides.length - 1 ? context.open(AppRoute.join) : _show(_index + 1);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppPage.maxWidth),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Stack(
                children: <Widget>[
                  PageView(
                    controller: _pages,
                    onPageChanged: (int i) => setState(() => _index = i),
                    children: <Widget>[
                      for (final _Slide slide in _slides) _SlideView(slide: slide),
                    ],
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: MediaQuery.paddingOf(context).top + 20,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        RoundIconButton(
                          icon: AppIcons.back,
                          label: context.tr('Back'),
                          onPressed: _back,
                        ),
                        PillButton(
                          label: context.tr('Skip'),
                          onPressed: () => context.open(AppRoute.join),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _Dots(count: _slides.length, index: _index),
            PageFooter(
              children: <Widget>[
                AppButton(
                  label: context.tr(_index == _slides.length - 1 ? 'Start' : 'Next'),
                  size: AppButtonSize.large,
                  expand: true,
                  onPressed: _next,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        HeroPhoto(
          asset: 'assets/images/onboarding_${slide.number}.jpg',
          label: context.tr(slide.photo),
          height: 470,
          alignment: slide.alignment,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: <Widget>[
              Text(context.tr(slide.title), style: context.text.headlineMedium),
              Text(context.tr(slide.text), style: context.text.bodyLarge),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.tr('Page {n} of {all}', <String, Object>{'n': index + 1, 'all': count}),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.xs,
      children: <Widget>[
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.normal),
            width: i == index ? 28 : 10,
            height: 10,
            decoration: BoxDecoration(
              color: i == index ? context.scheme.primary : context.colors.border,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
      ],
    ),
  );
}
