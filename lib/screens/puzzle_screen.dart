import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/mock_data.dart';
import '../core/widgets.dart';

class PuzzleScreen extends StatefulWidget {
  final Puzzle puzzle; final ARPackage package;
  const PuzzleScreen({super.key, required this.puzzle, required this.package});
  @override State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> with TickerProviderStateMixin {
  late List<PuzzleItem> _items;
  bool _finished   = false;
  bool _showHint   = false;
  int  _totalFound = 0;
  late AnimationController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _items = widget.puzzle.items.map((i) => PuzzleItem(
      id: i.id, name: i.name, imageUrl: i.imageUrl, clue: i.clue,
    )).toList();
    _confettiCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  }

  @override
  void dispose() { _confettiCtrl.dispose(); super.dispose(); }

  void _markFound(int idx) {
    if (_items[idx].found) return;
    setState(() {
      _items[idx].found = true;
      _totalFound++;
    });
    _confettiCtrl.forward(from: 0);
    if (_totalFound == _items.length) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          setState(() => _finished = true);
          context.read<AppProvider>().completePuzzle(
              widget.puzzle.id, widget.puzzle.pointsReward);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.puzzle.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (widget.puzzle.hintText != null)
            IconButton(
              icon: Icon(Icons.lightbulb_outline,
                  color: _showHint ? AppColors.accent : AppColors.textHint),
              onPressed: () => setState(() => _showHint = !_showHint),
              tooltip: 'Hint',
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: _finished ? _buildCompletion() : _buildPuzzle(),
    );
  }

  Widget _buildPuzzle() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header banner ──────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF5B6BBF), Color(0xFF3D4D9E)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Text('🔍', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(widget.puzzle.type == PuzzleType.findItem
                      ? 'Find the Hidden Objects'
                      : 'Solve the Mystery',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
                          color: Colors.white, fontFamily: 'PlayfairDisplay')),
                ),
              ]),
              const SizedBox(height: 8),
              Text(widget.puzzle.instruction,
                  style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.8), height: 1.4)),
              const SizedBox(height: 14),
              // Progress
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$_totalFound / ${_items.length} found',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                    Text('${widget.puzzle.pointsReward} pts reward',
                        style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7))),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _items.isNotEmpty ? _totalFound / _items.length : 0,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    color: AppColors.accentLight,
                    minHeight: 7,
                  ),
                ),
              ]),
            ]),
          ),

          // ── Hint ──────────────────────────────────────────────────────
          if (_showHint && widget.puzzle.hintText != null)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accentSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accent.withOpacity(0.4)),
              ),
              child: Row(children: [
                const Icon(Icons.lightbulb_rounded, color: AppColors.accent, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('💡 ${widget.puzzle.hintText!}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
                ),
              ]),
            ),

          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Objects to Find', style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 12),

          // ── Item cards ────────────────────────────────────────────────
          ...List.generate(_items.length, (i) => _PuzzleItemCard(
            item: _items[i],
            index: i,
            onFound: () => _markFound(i),
          )),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildCompletion() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 20),
            Text('Puzzle Complete!',
                style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 10),
            Text('You found all ${_items.length} hidden objects!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium!
                    .copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 28),
            // Points awarded card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppColors.heroGradient),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('⭐', style: TextStyle(fontSize: 32)),
                const SizedBox(width: 16),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Points Awarded', style: TextStyle(fontSize: 13, color: Colors.white70)),
                  Text('+${widget.puzzle.pointsReward} pts',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ]),
              ]),
            ),
            const SizedBox(height: 32),
            PrimaryButton(onPressed: () => Navigator.pop(context), label: 'Back to Package'),
          ],
        ),
      ),
    );
  }
}

class _PuzzleItemCard extends StatelessWidget {
  final PuzzleItem item; final int index; final VoidCallback onFound;
  const _PuzzleItemCard({required this.item, required this.index, required this.onFound});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      decoration: BoxDecoration(
        color: item.found ? AppColors.successSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.found ? AppColors.success.withOpacity(0.5) : AppColors.border,
          width: item.found ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          // Number badge
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: item.found ? AppColors.success.withOpacity(0.12) : AppColors.primarySurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: item.found
                ? const Icon(Icons.check_rounded, color: AppColors.success, size: 24)
                : Center(child: Text('${index + 1}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800,
                    color: AppColors.primary))),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.found ? item.name : '???',
                style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700,
                  color: item.found ? AppColors.success : AppColors.textPrimary,
                )),
            const SizedBox(height: 4),
            Text('Clue: ${item.clue}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
          ])),
          if (!item.found)
            ElevatedButton(
              onPressed: onFound,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(72, 36),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              child: const Text('Found!'),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Found ✓',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.success)),
            ),
        ]),
      ),
    );
  }
}
