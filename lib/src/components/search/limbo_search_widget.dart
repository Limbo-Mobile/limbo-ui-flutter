import 'package:flutter/material.dart';
import 'package:limbo_ui_flutter/src/core/limbo_colors.dart';

/// A self-contained search bar using Flutter's [SearchAnchor] API.
///
/// The widget manages suggestions internally. Persistence of recent searches
/// is handled externally via [recentSearches], [onSearch], and
/// [onRemoveRecentSearch] callbacks.
class LimboSearchWidget extends StatefulWidget {
  final List<String> recentSearches;
  final List<String> allProducts;
  final Future<void> Function(String query) onSearch;
  final Future<void> Function(String term) onRemoveRecentSearch;
  final VoidCallback? onBack;
  final String hintText;

  /// Shows a round search button instead of the bar, e.g. in a page header.
  final bool compact;

  /// Fires on every text change so the host can fetch remote suggestions
  /// (debounce on the host side) and feed them back through [allProducts].
  final ValueChanged<String>? onQueryChanged;

  const LimboSearchWidget({
    super.key,
    required this.recentSearches,
    required this.allProducts,
    required this.onSearch,
    required this.onRemoveRecentSearch,
    this.onBack,
    this.hintText = '¿Qué estás buscando?',
    this.onQueryChanged,
    this.compact = false,
  });

  @override
  State<LimboSearchWidget> createState() => _LimboSearchWidgetState();
}

class _LimboSearchWidgetState extends State<LimboSearchWidget> {
  static const double _barHeight = 48;

  final SearchController _searchController = SearchController();
  late final ValueNotifier<List<String>> _recentNotifier;
  List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _recentNotifier = ValueNotifier(List.from(widget.recentSearches));
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void didUpdateWidget(LimboSearchWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recentSearches != widget.recentSearches) {
      _recentNotifier.value = List.from(widget.recentSearches);
    }
    if (oldWidget.allProducts != widget.allProducts) _onSearchChanged();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _recentNotifier.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    widget.onQueryChanged?.call(_searchController.text);
    if (query.isEmpty) {
      if (mounted) setState(() => _suggestions = []);
      return;
    }
    setState(() {
      _suggestions = widget.allProducts
          .where((p) => p.toLowerCase().contains(query))
          .toList();
    });
  }

  Future<void> _handleSearch(String query) async {
    if (query.trim().isEmpty) return;
    await widget.onSearch(query);
    // Clear text so bar is fresh when user returns
    _searchController.closeView('');
  }

  Future<void> _handleRemove(String term) async {
    _recentNotifier.value = List.from(_recentNotifier.value)..remove(term);
    await widget.onRemoveRecentSearch(term);
  }

  @override
  Widget build(BuildContext context) {
    return SearchAnchor(
      searchController: _searchController,
      viewBackgroundColor: Colors.white,
      viewHintText: '',
      headerTextStyle: const TextStyle(color: Colors.black),
      headerHintStyle: TextStyle(color: LimboColors.icons),
      dividerColor: Colors.transparent,
      viewShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      viewOnSubmitted: _handleSearch,
      builder: (context, controller) {
        if (widget.compact) {
          return IconButton(
            tooltip: 'Buscar',
            onPressed: () => controller.openView(),
            style: IconButton.styleFrom(
              backgroundColor: LimboColors.white,
              fixedSize: const Size.square(_barHeight),
              side: BorderSide(color: LimboColors.lightGray),
            ),
            icon: Icon(Icons.search, color: LimboColors.black, size: 26),
          );
        }
        return SearchBar(
          controller: controller,
          constraints: const BoxConstraints(
            minHeight: _barHeight,
            maxHeight: _barHeight,
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.only(left: 8, right: 20),
          ),
          backgroundColor: WidgetStatePropertyAll(LimboColors.white),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shadowColor: WidgetStatePropertyAll(
            Colors.black.withValues(alpha: 0.3),
          ),
          elevation: const WidgetStatePropertyAll(4),
          hintText: widget.hintText,
          hintStyle: WidgetStatePropertyAll(
              TextStyle(color: LimboColors.textSecondary)),
          trailing: [
            Icon(Icons.search, color: LimboColors.black, size: 26),
          ],
          onTap: () => controller.openView(),
        );
      },
      suggestionsBuilder: (context, controller) {
        if (controller.text.isEmpty) {
          return [
            ValueListenableBuilder<List<String>>(
              valueListenable: _recentNotifier,
              builder: (_, recents, __) => _RecentSearchesView(
                recentSearches: recents,
                onSearch: _handleSearch,
                onRemove: _handleRemove,
              ),
            ),
          ];
        }
        return _suggestions.map((s) => ListTile(
              title: Text(s),
              onTap: () => _handleSearch(s),
              leading: const Icon(Icons.search, color: Colors.grey),
            ));
      },
      viewLeading: IconButton(
        icon: Container(
          decoration: BoxDecoration(
            color: LimboColors.black,
            shape: BoxShape.circle,
          ),
          padding: const EdgeInsets.all(8),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
        ),
        onPressed: widget.onBack ?? () => Navigator.of(context).maybePop(),
      ),
      viewTrailing: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: LimboColors.black,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
          ),
          child: IconButton(
            onPressed: () => _handleSearch(_searchController.text),
            icon: const Icon(Icons.search, color: Colors.white, size: 28),
          ),
        ),
      ],
    );
  }
}

/// Inline recent-searches panel used inside [LimboSearchWidget].
class _RecentSearchesView extends StatelessWidget {
  final List<String> recentSearches;
  final Future<void> Function(String) onSearch;
  final Future<void> Function(String) onRemove;

  const _RecentSearchesView({
    required this.recentSearches,
    required this.onSearch,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (recentSearches.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'Escribe algo para buscar',
            style: TextStyle(color: LimboColors.gray),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Recientes',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
        ...recentSearches.map(
          (term) => ListTile(
            leading: Icon(Icons.history, color: LimboColors.icons),
            title: Text(term),
            trailing: IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => onRemove(term),
            ),
            onTap: () => onSearch(term),
          ),
        ),
      ],
    );
  }
}
