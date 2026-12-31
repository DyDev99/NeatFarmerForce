import 'package:nff_farmer_app/core/core.dart';

/// Builds from the width a widget really has, not from the window.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({required this.builder, super.key});

  final Widget Function(BuildContext context, AppWidth width) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) =>
        builder(context, AppBreakpoints.of(box.maxWidth)),
  );
}

/// Equal columns: as many as fit when each is at least [minItemWidth] wide.
/// Items in one row share the height of the tallest.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    required this.children,
    super.key,
    this.minItemWidth = 160,
    this.maxColumns = 4,
    this.gap = AppSpacing.sm,
  });

  final List<Widget> children;
  final double minItemWidth;
  final int maxColumns;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      final int columns = ((box.maxWidth + gap) / (minItemWidth + gap)).floor().clamp(
        1,
        maxColumns,
      );
      return Column(
        children: <Widget>[
          for (int start = 0; start < children.length; start += columns) ...<Widget>[
            if (start > 0) SizedBox(height: gap),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = start; i < start + columns; i++) ...<Widget>[
                    if (i > start) SizedBox(width: gap),
                    Expanded(child: i < children.length ? children[i] : const SizedBox()),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// The scrolling body of a page: side margins, a maximum width, and room for
/// the content to breathe at the bottom.
class PageBody extends StatelessWidget {
  const PageBody({
    required this.children,
    super.key,
    this.maxWidth = AppBreakpoints.maxContent,
    this.onRefresh,
  });

  final List<Widget> children;
  final double maxWidth;
  final RefreshCallback? onRefresh;

  @override
  Widget build(BuildContext context) => ResponsiveBuilder(
    builder: (BuildContext context, AppWidth width) {
      final double side = width.isCompact ? AppSpacing.md : AppSpacing.lg;
      final Widget list = SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(side, AppSpacing.xs, side, AppSpacing.xl),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      );
      return onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, child: list);
    },
  );
}
