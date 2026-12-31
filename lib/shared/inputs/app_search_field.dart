import 'dart:async';

import 'package:nff_farmer_app/core/core.dart';

/// A search box that waits for a pause in typing before it calls [onChanged].
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    required this.onChanged,
    super.key,
    this.hint = 'Search',
    this.initialValue = '',
    this.autofocus = false,
    this.debounce = AppConstants.searchDebounce,
  });

  final ValueChanged<String> onChanged;
  final String hint;
  final String initialValue;
  final bool autofocus;
  final Duration debounce;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialValue);
  Timer? _timer;

  void _changed(String value) {
    _timer?.cancel();
    _timer = Timer(widget.debounce, () => widget.onChanged(value));
    setState(() {});
  }

  void _clear() {
    _timer?.cancel();
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    autofocus: widget.autofocus,
    textInputAction: TextInputAction.search,
    style: context.text.bodyLarge,
    onChanged: _changed,
    decoration: InputDecoration(
      hintText: widget.hint,
      prefixIcon: const Icon(AppIcons.search),
      suffixIcon: _controller.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'Clear search',
              onPressed: _clear,
              icon: const Icon(AppIcons.close, size: 20),
            ),
    ),
  );
}
