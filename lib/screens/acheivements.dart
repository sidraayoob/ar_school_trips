import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/mock_data.dart';
import '../core/widgets.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user     = provider.currentUser!;
    final allBadges = provider.allBadges;
    final earned    = provider.earnedBadges.map((b) => b.id).toSet();

    // Find next badge milestone
    final nextBadge = allBadges.firstWhere(
          (b) => !earned.contains(b.id),
      orElse: () => allBadges.last,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Achievements')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero stats card ──────────────────────────────────────────
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppColors.heroGradient,
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      // Avatar
                      Container(
                        width: 64, height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
                        ),
                        child: Center(
                          child: Text(
                            user.displayName.isNotEmpty
                                ? user.displayName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700,
                                color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(user.displayName,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('Level ${user.level} Explorer',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                                  color: Colors.white)),
                        ),
                      ])),
                    ]),

                    const SizedBox(height: 24),

                    // Stats row
                    Row(children: [
                      _StatPill(label: 'Total Points', value: '${user.points}', icon: '⭐'),
                      const SizedBox(width: 12),
                      _StatPill(label: 'Badges', value: '${user.badgeIds.length}', icon: '🏅'),
                      const SizedBox(width: 12),
                      _StatPill(label: 'Level', value: '${user.level}', icon: '🎯'),
                    ]),

                    const SizedBox(height: 20),

                    // Progress to next badge
                    Text('Progress to next badge',
                        style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.7))),
                    const SizedBox(height: 6),
                    Row(children: [
                      Text('${nextBadge.icon}', style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(nextBadge.name,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                            Text('${user.points} / ${nextBadge.pointsRequired} pts',
                                style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.6))),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: nextBadge.pointsRequired > 0
                                ? (user.points / nextBadge.pointsRequired).clamp(0.0, 1.0)
                                : 1.0,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            color: AppColors.accentLight,
                            minHeight: 7,
                          ),
                        ),
                      ])),
                    ]),
                  ],
                ),
              ),
            ),

            // ── Level indicator ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(children: [
                ...List.generate(5, (i) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 4),
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < user.level
                          ? AppColors.primary
                          : AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                )),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: Text('Level ${user.level} — ${user.points} points earned',
                  style: Theme.of(context).textTheme.labelSmall),
            ),

            // ── Badges section ───────────────────────────────────────────
            const SectionTitle(title: 'Badges'),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${user.badgeIds.length} of ${allBadges.length} badges earned',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 16),

            // Bronze badges
            _BadgeSection(
              title: '🥉 Bronze',
              badges: allBadges.where((b) => b.tier == BadgeTier.bronze).toList(),
              earnedIds: earned,
            ),
            const SizedBox(height: 16),

            // Silver badges
            _BadgeSection(
              title: '🥈 Silver',
              badges: allBadges.where((b) => b.tier == BadgeTier.silver).toList(),
              earnedIds: earned,
            ),
            const SizedBox(height: 16),

            // Gold badges
            _BadgeSection(
              title: '🥇 Gold',
              badges: allBadges.where((b) => b.tier == BadgeTier.gold).toList(),
              earnedIds: earned,
            ),

            const SizedBox(height: 32),

            // ── Completed activities ────────────────────────────────────
            const SectionTitle(title: 'Completed Activities'),
            const SizedBox(height: 12),
            if (user.completedQuizIds.isEmpty && user.completedPuzzleIds.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: EmptyState(
                  icon: Icons.extension_outlined,
                  title: 'No activities yet',
                  subtitle: 'Complete quizzes and puzzles to earn points',
                ),
              )
            else ...[
              ...user.completedQuizIds.map((id) {
                final quiz = MockData.quizzes.where((q) => q.id == id).firstOrNull;
                if (quiz == null) return const SizedBox.shrink();
                return _CompletedItem(
                  icon: Icons.quiz_outlined, color: AppColors.info,
                  title: quiz.title, subtitle: '${quiz.totalPoints} pts earned',
                );
              }),
              ...user.completedPuzzleIds.map((id) {
                final puzzle = MockData.puzzles.where((p) => p.id == id).firstOrNull;
                if (puzzle == null) return const SizedBox.shrink();
                return _CompletedItem(
                  icon: Icons.extension_outlined, color: AppColors.accent,
                  title: puzzle.title, subtitle: '${puzzle.pointsReward} pts earned',
                );
              }),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label, value, icon;
  const _StatPill({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
          Text(label,
              style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.65))),
        ]),
      ),
    );
  }
}

class _BadgeSection extends StatelessWidget {
  final String title; final List<BadgeModel> badges; final Set<String> earnedIds;
  const _BadgeSection({required this.title, required this.badges, required this.earnedIds});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(title, style: Theme.of(context).textTheme.titleSmall),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 110,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: badges.length,
          separatorBuilder: (_, __) => const SizedBox(width: 16),
          itemBuilder: (_, i) => BadgeTierWidget(
            badge: badges[i],
            earned: earnedIds.contains(badges[i].id),
          ),
        ),
      ),
    ]);
  }
}

class _CompletedItem extends StatelessWidget {
  final IconData icon; final Color color; final String title, subtitle;
  const _CompletedItem({required this.icon, required this.color, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ])),
        const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
      ]),
    );
  }
}
