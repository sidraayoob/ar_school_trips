import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/mock_data.dart';
import '../core/widgets.dart';

class QuizScreen extends StatefulWidget {
  final Quiz quiz; final ARPackage package;
  const QuizScreen({super.key, required this.quiz, required this.package});
  @override State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int  _currentQ   = 0;
  int? _selected;
  bool _answered   = false;
  int  _score      = 0;
  bool _finished   = false;
  final List<int?> _answers = [];

  Quiz get _quiz => widget.quiz;
  QuizQuestion get _question => _quiz.questions[_currentQ];
  double get _progress => (_currentQ + (_answered ? 1 : 0)) / _quiz.questions.length;

  void _selectAnswer(int idx) {
    if (_answered) return;
    setState(() {
      _selected  = idx;
      _answered  = true;
      if (idx == _question.correctIndex) _score += _question.points;
      _answers.add(idx);
    });
  }

  void _next() {
    if (_currentQ < _quiz.questions.length - 1) {
      setState(() { _currentQ++; _selected = null; _answered = false; });
    } else {
      setState(() => _finished = true);
      context.read<AppProvider>().completeQuiz(_quiz.id, _score);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_quiz.title, style: Theme.of(context).textTheme.headlineSmall),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => _finished ? Navigator.pop(context) : _confirmExit(),
        ),
      ),
      body: _finished ? _buildResults() : _buildQuestion(),
    );
  }

  Widget _buildQuestion() {
    return Column(
      children: [
        // ── Progress bar ────────────────────────────────────────────────
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Question ${_currentQ + 1} of ${_quiz.questions.length}',
                    style: Theme.of(context).textTheme.labelMedium),
                Text('$_score pts', style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: _progress,
                backgroundColor: AppColors.primarySurface,
                color: AppColors.primary,
                minHeight: 6,
              ),
            ),
          ]),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Question card ─────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: AppColors.heroGradient,
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('${_question.points} pts',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                      ),
                      const SizedBox(height: 14),
                      Text(_question.question,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600,
                              color: Colors.white, height: 1.4, fontFamily: 'PlayfairDisplay')),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Options ───────────────────────────────────────────
                Text('Choose your answer',
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 12),
                ...List.generate(_question.options.length, (i) => _OptionCard(
                  text: _question.options[i],
                  index: i,
                  selected: _selected == i,
                  answered: _answered,
                  isCorrect: i == _question.correctIndex,
                  onTap: () => _selectAnswer(i),
                )),

                const SizedBox(height: 20),

                // ── Feedback ──────────────────────────────────────────
                if (_answered)
                  AnimatedOpacity(
                    opacity: _answered ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _selected == _question.correctIndex
                            ? AppColors.successSurface
                            : AppColors.errorSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selected == _question.correctIndex
                              ? AppColors.success.withOpacity(0.4)
                              : AppColors.error.withOpacity(0.4),
                        ),
                      ),
                      child: Row(children: [
                        Icon(
                          _selected == _question.correctIndex
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: _selected == _question.correctIndex
                              ? AppColors.success : AppColors.error,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(
                          _selected == _question.correctIndex
                              ? 'Correct! +${_question.points} points'
                              : 'Incorrect. The answer was: ${_question.options[_question.correctIndex]}',
                          style: TextStyle(
                            fontSize: 13,
                            color: _selected == _question.correctIndex
                                ? AppColors.success : AppColors.error,
                            fontWeight: FontWeight.w500,
                          ),
                        )),
                      ]),
                    ),
                  ),

                const SizedBox(height: 32),

                // ── Next button ───────────────────────────────────────
                if (_answered)
                  PrimaryButton(
                    onPressed: _next,
                    label: _currentQ < _quiz.questions.length - 1
                        ? 'Next Question →'
                        : 'See Results',
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    final total     = _quiz.totalPoints;
    final pct       = total > 0 ? (_score / total) : 0.0;
    final passed    = pct >= 0.6;
    final emoji     = pct >= 0.9 ? '🏆' : pct >= 0.6 ? '🎉' : '📚';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        const SizedBox(height: 20),
        // Score circle
        Container(
          width: 140, height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: passed ? AppColors.success : AppColors.warning,
              width: 6,
            ),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(emoji, style: const TextStyle(fontSize: 36)),
            Text('$_score / $total',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary)),
            Text('points', style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
        const SizedBox(height: 24),

        Text(passed ? 'Great Job!' : 'Keep Trying!',
            style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 8),
        Text(
          passed
              ? 'You scored ${(pct * 100).round()}% — excellent work!'
              : 'You scored ${(pct * 100).round()}%. Review the material and try again.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            color: AppColors.textSecondary, height: 1.5,
          ),
        ),

        const SizedBox(height: 28),

        // Question summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Summary', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ...List.generate(_quiz.questions.length, (i) {
                final correct = i < _answers.length && _answers[i] == _quiz.questions[i].correctIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Icon(correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        color: correct ? AppColors.success : AppColors.error, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('Q${i+1}. ${_quiz.questions[i].question}',
                          style: const TextStyle(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: 24),
        PrimaryButton(
          onPressed: () => Navigator.pop(context),
          label: 'Back to Package',
        ),
      ]),
    );
  }

  void _confirmExit() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Exit Quiz?'),
        content: const Text('Your progress will be lost if you exit now.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Stay')),
          TextButton(
            onPressed: () { Navigator.pop(context); Navigator.pop(context); },
            child: const Text('Exit', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ─── Option Card ──────────────────────────────────────────────────────────────
class _OptionCard extends StatelessWidget {
  final String text; final int index;
  final bool selected, answered, isCorrect;
  final VoidCallback onTap;

  const _OptionCard({
    required this.text, required this.index, required this.selected,
    required this.answered, required this.isCorrect, required this.onTap,
  });

  Color get _bgColor {
    if (!answered) return selected ? AppColors.primarySurface : AppColors.surface;
    if (isCorrect) return AppColors.successSurface;
    if (selected && !isCorrect) return AppColors.errorSurface;
    return AppColors.surface;
  }

  Color get _borderColor {
    if (!answered) return selected ? AppColors.primary : AppColors.border;
    if (isCorrect) return AppColors.success;
    if (selected && !isCorrect) return AppColors.error;
    return AppColors.border;
  }

  Widget get _trailingIcon {
    if (!answered) {
      if (selected) return const Icon(Icons.radio_button_checked, color: AppColors.primary, size: 20);
      return const Icon(Icons.radio_button_unchecked, color: AppColors.textHint, size: 20);
    }
    if (isCorrect) return const Icon(Icons.check_circle, color: AppColors.success, size: 20);
    if (selected && !isCorrect) return const Icon(Icons.cancel, color: AppColors.error, size: 20);
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: answered ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _borderColor, width: selected || (answered && isCorrect) ? 1.5 : 1),
        ),
        child: Row(children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(child: Text(
              ['A', 'B', 'C', 'D'][index],
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary),
            )),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text,
              style: const TextStyle(fontSize: 14, height: 1.4))),
          _trailingIcon,
        ]),
      ),
    );
  }
}
