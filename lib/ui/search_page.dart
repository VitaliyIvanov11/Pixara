import 'package:flutter/material.dart';
import 'package:pixara/l10n/app_localizations.dart';
import 'package:pixara/utils/app_notifications.dart';
import '../data/simple_search.dart';
import 'dart:io' show Platform;
import 'pdf_view_page.dart';
import 'search_image_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  bool _busy = false;
  List<SimpleSearchResult> _hits = [];
  final List<String> _recent = [];
  // Removed index status logic to declutter the screen

  void _openFilters() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Filters', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: Text('By date')), 
                  Chip(label: Text('By size')), 
                  Chip(label: Text('By folder')),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context), 
                  child: const Text('Apply')
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _runSearch(String q) async {
    final query = q.trim();
    if (query.isEmpty) return;
    setState(() => _busy = true);
    final res = await SimpleSearch.searchByName(query);
    setState(() {
      _hits = res;
      _busy = false;
      _recent.remove(query);
      _recent.insert(0, query);
      if (_recent.length > 8) _recent.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final queryTokens = _controller.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();

    return CustomScrollView(
          slivers: [
            SliverAppBar(
              title: Text('Pixara search files'),
              pinned: true,
              actions: [
                IconButton(
                  tooltip: AppLocalizations.of(context)!.quickMenuTooltip,
                  icon: const Icon(Icons.tune),
                  onPressed: () => Scaffold.maybeOf(context)?.openEndDrawer(),
                ),
              ],
            ),



        // Search Field
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: cs.shadow.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: l10n.enterSearchQuery,
                  prefixIcon: Icon(Icons.search, color: cs.primary),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _controller.clear();
                              _hits = [];
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: cs.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: _runSearch,
                onChanged: (value) => setState(() {}),
              ),
            ),
          ),
        ),

        // Action Cards
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [
                _ModernActionCard(
                  icon: Icons.search,
                  title: l10n.modernSearch,
                  subtitle: '',
                  gradient: LinearGradient(
                    colors: [cs.primary, cs.primary.withOpacity(0.7)],
                  ),
                  onTap: () {
                    if (_controller.text.trim().isNotEmpty) {
                      _runSearch(_controller.text);
                    }
                  },
                ),
                _ModernActionCard(
                  icon: Icons.image_search,
                  title: l10n.visualSearch,
                  subtitle: '',
                  gradient: LinearGradient(
                    colors: [cs.secondary, cs.secondary.withOpacity(0.7)],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SearchImagePage()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),



        // Recent removed for a cleaner look
        // Extra action chips and status removed to declutter

        if (_busy) 
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  backgroundColor: cs.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                  minHeight: 3,
                ),
              ),
            ),
          ),

        if (!_busy && _hits.isEmpty && _controller.text.isNotEmpty)
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: cs.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.outline.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  Icon(Icons.search_off, size: 48, color: cs.onSurface.withOpacity(0.4)),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noResults,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: cs.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.tryDifferentQuery,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Quick Access Cards
        if (_hits.isEmpty && _controller.text.isEmpty && !_busy)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  _ModernActionCard(
                    icon: Icons.folder_open,
                    title: l10n.smartLibrary,
                    subtitle: '',
                    gradient: LinearGradient(
                      colors: [cs.tertiary, cs.tertiary.withOpacity(0.7)],
                    ),
                    onTap: () {
                      // Navigate to library tab
                      const GoHomeNotification().dispatch(context);
                    },
                  ),
                  _ModernActionCard(
                    icon: Icons.file_download,
                    title: l10n.quickImport,
                    subtitle: '',
                    gradient: LinearGradient(
                      colors: [Colors.green, Colors.green.withOpacity(0.7)],
                    ),
                    onTap: () {
                      // Navigate to import tab
                      const GoHomeNotification().dispatch(context);
                    },
                  ),
                ],
              ),
            ),
          ),

        // Info Card
        if (_hits.isEmpty && _controller.text.isEmpty && !_busy)
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.outline.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: cs.primary, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.importPdfsFirst,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: cs.onSurface.withOpacity(0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),





        if (_hits.isNotEmpty)
          SliverList.builder(
            itemCount: _hits.length,
            itemBuilder: (_, i) {
            final h = _hits[i];
            final name = h.file.split(Platform.pathSeparator).last;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: cs.shadow.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Material(
                borderRadius: BorderRadius.circular(12),
                color: cs.surface,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PdfViewPage(
                        path: h.file,
                        title: name,
                        initialPage: h.page,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              h.page.toString(),
                              style: TextStyle(
                                color: cs.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                h.snippet,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: cs.onSurface.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: cs.onSurface.withOpacity(0.4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            },
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _Highlighted extends StatelessWidget {
  final String text;
  final List<String> highlights;
  const _Highlighted({required this.text, required this.highlights});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty || highlights.isEmpty) {
      return Text(text, maxLines: 3, overflow: TextOverflow.ellipsis);
    }
    final lower = text.toLowerCase();
    final ranges = <_R>[];
    for (final h in highlights) {
      if (h.trim().isEmpty) continue;
      var s = 0;
      final needle = h.toLowerCase();
      while (true) {
        final i = lower.indexOf(needle, s);
        if (i == -1) break;
        ranges.add(_R(i, i + needle.length));
        s = i + needle.length;
      }
    }
    if (ranges.isEmpty) {
      return Text(text, maxLines: 3, overflow: TextOverflow.ellipsis);
    }
    ranges.sort((a, b) => a.s.compareTo(b.s));
    final merged = <_R>[];
    for (final r in ranges) {
      if (merged.isEmpty || r.s > merged.last.e) {
        merged.add(r);
      } else {
        merged.last = _R(
          merged.last.s,
          r.e > merged.last.e ? r.e : merged.last.e,
        );
      }
    }
    final spans = <TextSpan>[];
    var c = 0;
    for (final r in merged) {
      if (c < r.s) spans.add(TextSpan(text: text.substring(c, r.s)));
      spans.add(
        TextSpan(
          text: text.substring(r.s, r.e),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      );
      c = r.e;
    }
    if (c < text.length) spans.add(TextSpan(text: text.substring(c)));
    return RichText(
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: Theme.of(context).textTheme.bodyMedium,
        children: spans,
      ),
    );
  }
}

class _R {
  final int s, e;
  const _R(this.s, this.e);
}

class _ModernActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? color;
  final Gradient? gradient;
  final VoidCallback onTap;

  const _ModernActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.color,
    this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        color: cs.surface,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: gradient != null ? [
                  gradient!.colors.first.withOpacity(0.1),
                  gradient!.colors.last.withOpacity(0.05),
                ] : [
                  cs.primaryContainer.withOpacity(0.3),
                  cs.primaryContainer.withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: cs.outline.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: gradient ?? LinearGradient(
                      colors: [cs.primary, cs.primary.withOpacity(0.8)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: (gradient?.colors.first ?? cs.primary).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurface.withOpacity(0.6),
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final ButtonStyle style;
  final bool _filled;

  const _ActionButton._({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.style,
    required bool filled,
  }) : _filled = filled;
  bool get isFilled => _filled;

  factory _ActionButton.filled({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color? background,
    Color? foreground,
  }) {
    return _ActionButton._(
      icon: icon,
      label: label,
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: background,
        foregroundColor: foreground,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      filled: true,
    );
  }

  factory _ActionButton.outlined({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color? borderColor,
    Color? foreground,
  }) {
    return _ActionButton._(
      icon: icon,
      label: label,
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: borderColor != null ? BorderSide(color: borderColor, width: 1.2) : null,
        foregroundColor: foreground,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      filled: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Add a subtle elevation wrapper to echo Import page visuals
    return Material(
      elevation: 1,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 52,
        child: isFilled
            ? FilledButton.icon(
                onPressed: onPressed,
                icon: Icon(icon),
                label: Text(label),
                style: style,
              )
            : OutlinedButton.icon(
                onPressed: onPressed,
                icon: Icon(icon),
                label: Text(label),
                style: style,
              ),
      ),
    );
  }
}