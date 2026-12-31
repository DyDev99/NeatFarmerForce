import 'package:nff_farmer_app/core/core.dart';

/// A bottom sheet with a title, a scrolling body and an optional footer that
/// always stays in reach of the thumb.
abstract final class AppBottomSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required WidgetBuilder builder,
    WidgetBuilder? footer,
    bool scrollable = true,
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext context) =>
        _SheetFrame(title: title, builder: builder, footer: footer, scrollable: scrollable),
  );
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.builder,
    required this.footer,
    required this.scrollable,
  });

  final String title;
  final WidgetBuilder builder;
  final WidgetBuilder? footer;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    const EdgeInsets sides = EdgeInsets.symmetric(horizontal: 20);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: sides,
              child: Semantics(header: true, child: Text(title, style: context.text.titleLarge)),
            ),
            const Gap.sm(),
            Flexible(
              child: scrollable
                  ? SingleChildScrollView(padding: sides, child: builder(context))
                  : Padding(padding: sides, child: builder(context)),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, AppSpacing.md, 20, 0),
                child: footer!(context),
              ),
            const Gap.md(),
          ],
        ),
      ),
    );
  }
}
