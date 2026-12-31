import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/cards/app_card.dart';

/// A column of an [AppDataTable] for rows of type [T].
@immutable
class AppColumn<T> {
  const AppColumn({
    required this.label,
    required this.cell,
    this.flex = 1,
    this.numeric = false,
    this.compare,
  });

  final String label;
  final Widget Function(BuildContext context, T row) cell;
  final int flex;

  /// Aligns to the end, as numbers should.
  final bool numeric;

  /// Makes the header sortable.
  final Comparator<T>? compare;
}

/// A typed table that becomes a stack of cards on phones.
///
/// The first column is the title of each card, so put the name there.
class AppDataTable<T> extends StatefulWidget {
  const AppDataTable({
    required this.columns,
    required this.rows,
    super.key,
    this.onRowTap,
    this.emptyMessage = 'Nothing to show yet',
  });

  final List<AppColumn<T>> columns;
  final List<T> rows;
  final ValueChanged<T>? onRowTap;
  final String emptyMessage;

  @override
  State<AppDataTable<T>> createState() => _AppDataTableState<T>();
}

class _AppDataTableState<T> extends State<AppDataTable<T>> {
  int? _sortColumn;
  bool _ascending = true;

  List<T> get _rows {
    final Comparator<T>? compare = _sortColumn == null
        ? null
        : widget.columns[_sortColumn!].compare;
    if (compare == null) {
      return widget.rows;
    }
    return <T>[...widget.rows]..sort((T a, T b) => _ascending ? compare(a, b) : compare(b, a));
  }

  void _sort(int column) => setState(() {
    _ascending = _sortColumn != column || !_ascending;
    _sortColumn = column;
  });

  @override
  Widget build(BuildContext context) {
    if (widget.rows.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Text(
          widget.emptyMessage,
          textAlign: TextAlign.center,
          style: context.text.bodyMedium,
        ),
      );
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) =>
          box.maxWidth < 560 ? _buildCards(context) : _buildTable(context),
    );
  }

  Widget _buildCards(BuildContext context) => Column(
    children: <Widget>[
      for (final (int i, T row) in _rows.indexed) ...<Widget>[
        if (i > 0) const Gap.xs(),
        AppCard(
          onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(row),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              DefaultTextStyle.merge(
                style: context.text.titleMedium,
                child: widget.columns.first.cell(context, row),
              ),
              for (final AppColumn<T> column in widget.columns.skip(1))
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Row(
                    children: <Widget>[
                      Expanded(child: Text(column.label, style: context.text.bodyMedium)),
                      const Gap.xs(),
                      Flexible(
                        child: DefaultTextStyle.merge(
                          style: context.text.labelMedium,
                          textAlign: TextAlign.end,
                          child: column.cell(context, row),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ],
  );

  Widget _buildTable(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: <Widget>[
        ColoredBox(
          color: context.colors.surfaceMuted,
          child: _TableRowLayout<T>(
            columns: widget.columns,
            cells: <Widget>[
              for (final (int i, AppColumn<T> column) in widget.columns.indexed)
                _HeaderCell(
                  label: column.label,
                  numeric: column.numeric,
                  sorted: _sortColumn == i,
                  ascending: _ascending,
                  onTap: column.compare == null ? null : () => _sort(i),
                ),
            ],
          ),
        ),
        for (final T row in _rows) ...<Widget>[
          const Divider(),
          InkWell(
            onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(row),
            child: DefaultTextStyle.merge(
              style: context.text.bodyLarge!.copyWith(fontSize: 15),
              child: _TableRowLayout<T>(
                columns: widget.columns,
                cells: <Widget>[
                  for (final AppColumn<T> column in widget.columns) column.cell(context, row),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _TableRowLayout<T> extends StatelessWidget {
  const _TableRowLayout({required this.columns, required this.cells});

  final List<AppColumn<T>> columns;
  final List<Widget> cells;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 52),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xxs),
      child: Row(
        children: <Widget>[
          for (final (int i, AppColumn<T> column) in columns.indexed) ...<Widget>[
            if (i > 0) const Gap.md(),
            Expanded(
              flex: column.flex,
              child: Align(
                alignment: column.numeric ? Alignment.centerRight : Alignment.centerLeft,
                child: cells[i],
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({
    required this.label,
    required this.numeric,
    required this.sorted,
    required this.ascending,
    required this.onTap,
  });

  final String label;
  final bool numeric;
  final bool sorted;
  final bool ascending;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.text.titleSmall!.copyWith(fontSize: 14),
    );
    if (onTap == null) {
      return text;
    }
    return Semantics(
      button: true,
      label: sorted ? '$label, sorted ${ascending ? 'up' : 'down'}' : '$label, sort',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: AppSpacing.touch,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(child: text),
              const Gap.xxs(),
              Icon(
                sorted && !ascending ? AppIcons.down : AppIcons.up,
                size: 16,
                color: sorted ? context.scheme.primary : context.colors.borderStrong,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
