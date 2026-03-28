import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/mock_data.dart';
import '../core/widgets.dart';
import 'ar_viewer_screen.dart';
import 'quiz_screen.dart';
import 'puzzle_screen.dart';

class PackageDetailScreen extends StatefulWidget {
  final ARPackage package;
  const PackageDetailScreen({super.key, required this.package});
  @override State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  List<Quiz>   get _quizzes  => MockData.quizzes.where((q) => widget.package.quizIds.contains(q.id)).toList();
  List<Puzzle> get _puzzles  => MockData.puzzles.where((p) => widget.package.puzzleIds.contains(p.id)).toList();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AppProvider>().isAdmin;
    final pkg = widget.package;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textPrimary,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.white),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              if (isAdmin) ...[
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.3), shape: BoxShape.circle),
                    child: const Icon(Icons.edit_outlined, size: 18, color: Colors.white),
                  ),
                  onPressed: () {
                    // Edit package functionality
                  },
                ),
              ],
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PackageThumbnailPlaceholder(subject: pkg.subject),
                  // Gradient overlay
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                  // Bottom info
                  Positioned(
                    bottom: 16, left: 16, right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          SubjectChip(label: pkg.subject),
                          const SizedBox(width: 8),
                          GradeChip(grade: pkg.gradeLevel),
                        ]),
                        const SizedBox(height: 6),
                        Text(pkg.title,
                          style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700,
                            color: Colors.white, fontFamily: 'PlayfairDisplay',
                          ),
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Tab bar ───────────────────────────────────────────────────
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyTabBarDelegate(
              TabBar(
                controller: _tabs,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textHint,
                indicatorColor: AppColors.primary,
                indicatorWeight: 2.5,
                labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                unselectedLabelStyle: const TextStyle(fontSize: 13),
                tabs: const [
                  Tab(text: 'Overview'),
                  Tab(text: 'Activities'),
                  Tab(text: 'AR View'),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _OverviewTab(package: pkg),
            _ActivitiesTab(quizzes: _quizzes, puzzles: _puzzles, package: pkg),
            _ARTab(package: pkg),
          ],
        ),
      ),
    );
  }
}

// ─── Overview Tab ─────────────────────────────────────────────────────────────
class _OverviewTab extends StatelessWidget {
  final ARPackage package;
  const _OverviewTab({required this.package});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('About this Package', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Text(package.description,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: AppColors.textSecondary, height: 1.6,
            ),
          ),
          const SizedBox(height: 20),

          // Info row
          _InfoGrid(package: package),
          const SizedBox(height: 20),

          // QR Code section
          Text('Package QR Code', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('Scan this code at the trip site to access AR content',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.qr_code_2, size: 50, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('QR Code ID', style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(package.qrCode,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary, fontFamily: 'monospace')),
                const SizedBox(height: 8),
                Text('📍 ${package.siteLocation}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ])),
            ]),
          ),

          if (package.labels.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('AR Labels', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            ...package.labels.map((l) => _LabelTile(label: l)),
          ],
        ],
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final ARPackage package;
  const _InfoGrid({required this.package});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: _InfoCard(icon: Icons.school_outlined, label: 'Grade Level', value: 'Grade ${package.gradeLevel}')),
      const SizedBox(width: 12),
      Expanded(child: _InfoCard(icon: Icons.category_outlined, label: 'Subject', value: package.subject)),
      const SizedBox(width: 12),
      Expanded(child: _InfoCard(icon: Icons.extension_outlined, label: 'Activities', value: '${package.quizIds.length + package.puzzleIds.length}')),
    ]);
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon; final String label, value;
  const _InfoCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary), textAlign: TextAlign.center),
      ]),
    );
  }
}

class _LabelTile extends StatelessWidget {
  final ARLabel label;
  const _LabelTile({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: [
        Container(
          width: 8, height: 8,
          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 3),
          Text(label.description, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
        ])),
      ]),
    );
  }
}

// ─── Activities Tab ───────────────────────────────────────────────────────────
class _ActivitiesTab extends StatelessWidget {
  final List<Quiz> quizzes; final List<Puzzle> puzzles; final ARPackage package;
  const _ActivitiesTab({required this.quizzes, required this.puzzles, required this.package});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    if (quizzes.isEmpty && puzzles.isEmpty) {
      return const EmptyState(
        icon: Icons.extension_outlined,
        title: 'No activities yet',
        subtitle: 'Activities will be added by the admin',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (quizzes.isNotEmpty) ...[
          Text('Quizzes', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ...quizzes.map((q) {
            final done = provider.currentUser?.completedQuizIds.contains(q.id) ?? false;
            return _ActivityCard(
              icon: Icons.quiz_outlined,
              color: AppColors.info,
              title: q.title,
              subtitle: '${q.questions.length} questions  •  ${q.totalPoints} pts',
              completed: done,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => QuizScreen(quiz: q, package: package))),
            );
          }),
          const SizedBox(height: 16),
        ],
        if (puzzles.isNotEmpty) ...[
          Text('Puzzles', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ...puzzles.map((p) {
            final done = provider.currentUser?.completedPuzzleIds.contains(p.id) ?? false;
            return _ActivityCard(
              icon: Icons.extension_outlined,
              color: AppColors.accent,
              title: p.title,
              subtitle: '${p.items.length} items  •  ${p.pointsReward} pts',
              completed: done,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => PuzzleScreen(puzzle: p, package: package))),
            );
          }),
        ],
      ],
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final IconData icon; final Color color; final String title, subtitle;
  final bool completed; final VoidCallback onTap;
  const _ActivityCard({required this.icon, required this.color, required this.title,
    required this.subtitle, required this.completed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: completed ? AppColors.success.withOpacity(0.4) : AppColors.border),
            ),
            child: Row(children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ])),
              if (completed)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.successSurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.check_circle, color: AppColors.success, size: 13),
                    SizedBox(width: 4),
                    Text('Done', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.success)),
                  ]),
                )
              else
                const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textHint),
            ]),
          ),
        ),
      ),
    );
  }
}

// ─── AR Tab ───────────────────────────────────────────────────────────────────
class _ARTab extends StatelessWidget {
  final ARPackage package;
  const _ARTab({required this.package});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // View AR card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: AppColors.heroGradient,
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🏛️', style: TextStyle(fontSize: 40)),
                const SizedBox(height: 12),
                const Text('View in Augmented Reality',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
                        color: Colors.white, fontFamily: 'PlayfairDisplay')),
                const SizedBox(height: 6),
                Text('Interact with the 3D model — zoom, rotate and read labels',
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.8), height: 1.4)),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ARViewerScreen(package: package))),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 46),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.view_in_ar_rounded, size: 20),
                  label: const Text('Open AR Viewer', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Interactions guide
          Text('What you can do', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ...[
            (Icons.zoom_in_rounded, 'Zoom In / Out', 'Pinch to scale the 3D model'),
            (Icons.rotate_90_degrees_ccw_rounded, 'Rotate', 'Drag to rotate and view from any angle'),
            (Icons.label_outline_rounded, 'View Labels', 'Tap on hotspots to read descriptions'),
            (Icons.camera_alt_outlined, 'AR Mode', 'Place the model in your real environment'),
          ].map((t) => _InteractionRow(icon: t.$1, title: t.$2, desc: t.$3)),
        ],
      ),
    );
  }
}

class _InteractionRow extends StatelessWidget {
  final IconData icon; final String title, desc;
  const _InteractionRow({required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppColors.primarySurface, borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          Text(desc, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ])),
      ]),
    );
  }
}

// ─── Sticky tab bar delegate ──────────────────────────────────────────────────
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _StickyTabBarDelegate(this.tabBar);

  @override double get minExtent => tabBar.preferredSize.height;
  @override double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: AppColors.surface, child: tabBar);
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate old) => tabBar != old.tabBar;
}
