import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/mock_data.dart';
import '../core/widgets.dart';
import 'package_detail_screen.dart';

class PackagesScreen extends StatefulWidget {
  const PackagesScreen({super.key});
  @override State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  final _searchCtrl = TextEditingController();
  String? _filterSubject;
  int?    _filterGrade;
  bool    _showFilter = false;
  String  _searchQuery = '';

  List<ARPackage> get _filtered {
    return MockData.packages.where((p) {
      final matchSearch = _searchQuery.isEmpty ||
          p.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.subject.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchSubject = _filterSubject == null || p.subject == _filterSubject;
      final matchGrade   = _filterGrade   == null || p.gradeLevel == _filterGrade;
      return matchSearch && matchSubject && matchGrade;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AppProvider>().isAdmin;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: RichText(
          text: const TextSpan(children: [
            TextSpan(text: 'Gesht',
                style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 22,
                    fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            TextSpan(text: 'AR',
                style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 22,
                    fontWeight: FontWeight.w700, color: AppColors.primary)),
          ]),
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: _filterSubject != null || _filterGrade != null,
              backgroundColor: AppColors.primary,
              smallSize: 8,
              child: const Icon(Icons.tune_rounded),
            ),
            onPressed: () => setState(() => _showFilter = !_showFilter),
            tooltip: 'Filter',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // ── Search bar ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search AR packages...',
                prefixIcon: const Icon(Icons.search, color: AppColors.textHint, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () { _searchCtrl.clear(); setState(() => _searchQuery = ''); },
                )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // ── Filter panel ───────────────────────────────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child: _showFilter
                ? _FilterPanel(
              selectedSubject: _filterSubject,
              selectedGrade:   _filterGrade,
              onApply: (s, g) => setState(() {
                _filterSubject = s; _filterGrade = g; _showFilter = false;
              }),
              onClear: () => setState(() {
                _filterSubject = null; _filterGrade = null;
              }),
              onClose: () => setState(() => _showFilter = false),
            )
                : const SizedBox.shrink(),
          ),

          // ── Active filter chips ────────────────────────────────────────
          if (_filterSubject != null || _filterGrade != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(children: [
                const Text('Filters:', style: TextStyle(fontSize: 12, color: AppColors.textHint)),
                const SizedBox(width: 8),
                if (_filterSubject != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Chip(
                      label: Text(_filterSubject!),
                      deleteIcon: const Icon(Icons.close, size: 14),
                      onDeleted: () => setState(() => _filterSubject = null),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                if (_filterGrade != null)
                  Chip(
                    label: Text('Grade $_filterGrade'),
                    deleteIcon: const Icon(Icons.close, size: 14),
                    onDeleted: () => setState(() => _filterGrade = null),
                    visualDensity: VisualDensity.compact,
                  ),
              ]),
            ),

          // ── Results count ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Row(children: [
              Text('${_filtered.length} packages',
                  style: Theme.of(context).textTheme.labelMedium),
            ]),
          ),

          // ── Grid ──────────────────────────────────────────────────────
          Expanded(
            child: _filtered.isEmpty
                ? EmptyState(
              icon: Icons.explore_off_rounded,
              title: 'No packages found',
              subtitle: 'Try different search terms or clear the filters',
              action: TextButton(
                onPressed: () {
                  _searchCtrl.clear();
                  setState(() { _searchQuery = ''; _filterSubject = null; _filterGrade = null; });
                },
                child: const Text('Clear all'),
              ),
            )
                : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12,
                mainAxisSpacing: 12, childAspectRatio: 0.68,
              ),
              itemCount: _filtered.length,
              itemBuilder: (_, i) => _PackageCard(
                package: _filtered[i],
                isAdmin: isAdmin,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Package card ─────────────────────────────────────────────────────────────
class _PackageCard extends StatelessWidget {
  final ARPackage package;
  final bool isAdmin;

  const _PackageCard({required this.package, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => PackageDetailScreen(package: package))),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            AspectRatio(
              aspectRatio: 1.1,
              child: PackageThumbnailPlaceholder(subject: package.subject),
            ),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          SubjectChip(label: package.subject, small: true),
                          const Spacer(),
                          GradeChip(grade: package.gradeLevel, small: true),
                        ]),
                        const SizedBox(height: 6),
                        Text(package.title,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary, height: 1.3),
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                    // Activity badges
                    Row(children: [
                      if (package.quizIds.isNotEmpty)
                        _MiniTag(icon: Icons.quiz_outlined, label: '${package.quizIds.length}', color: AppColors.info),
                      if (package.puzzleIds.isNotEmpty) ...[
                        const SizedBox(width: 4),
                        _MiniTag(icon: Icons.extension_outlined, label: '${package.puzzleIds.length}', color: AppColors.accent),
                      ],
                      const Spacer(),
                      if (isAdmin)
                        _AdminActions(package: package),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final IconData icon; final String label; final Color color;
  const _MiniTag({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 10, color: color),
        const SizedBox(width: 3),
        Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
      ]),
    );
  }
}

class _AdminActions extends StatelessWidget {
  final ARPackage package;
  const _AdminActions({required this.package});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.edit_outlined, size: 16, color: AppColors.primary),
      const SizedBox(width: 8),
      GestureDetector(
        onTap: () => _confirmDelete(context),
        child: const Icon(Icons.delete_outline, size: 16, color: AppColors.error),
      ),
    ]);
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Package?'),
        content: Text('Are you sure you want to delete "${package.title}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Package deleted'))); },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ─── Filter Panel ─────────────────────────────────────────────────────────────
class _FilterPanel extends StatefulWidget {
  final String? selectedSubject; final int? selectedGrade;
  final void Function(String?, int?) onApply;
  final VoidCallback onClear, onClose;

  const _FilterPanel({
    required this.selectedSubject, required this.selectedGrade,
    required this.onApply, required this.onClear, required this.onClose,
  });

  @override State<_FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<_FilterPanel> {
  String? _sub;
  int?    _grade;

  @override
  void initState() {
    super.initState();
    _sub = widget.selectedSubject;
    _grade = widget.selectedGrade;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Filter Packages', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: widget.onClose,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Subject
          Text('Subject', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8, runSpacing: 6,
            children: MockData.subjects.map((s) => FilterChip(
              label: Text(s),
              selected: _sub == s,
              onSelected: (v) => setState(() => _sub = v ? s : null),
            )).toList(),
          ),
          const SizedBox(height: 14),

          // Grade
          Text('Grade Level', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6, runSpacing: 6,
            children: MockData.grades.map((g) => FilterChip(
              label: Text('Grade $g'),
              selected: _grade == g,
              onSelected: (v) => setState(() => _grade = v ? g : null),
            )).toList(),
          ),
          const SizedBox(height: 18),

          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () { setState(() { _sub = null; _grade = null; }); widget.onClear(); },
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
                child: const Text('Clear'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => widget.onApply(_sub, _grade),
                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 46)),
                child: const Text('Apply Filters'),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
