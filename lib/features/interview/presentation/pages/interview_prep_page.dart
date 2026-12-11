import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/interview_question.dart';
import '../providers/interview_view_model.dart';

class InterviewPrepPage extends StatefulWidget {
  const InterviewPrepPage({required this.viewModel, super.key});

  final InterviewViewModel viewModel;

  @override
  State<InterviewPrepPage> createState() => _InterviewPrepPageState();
}

class _InterviewPrepPageState extends State<InterviewPrepPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openTracksPopup(BuildContext context, InterviewViewModel vm) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _TracksAndRolesSheet(
        viewModel: vm,
        onSelectCategory: (category) {
          vm.setCategory(category);
          Navigator.of(sheetContext).pop();
        },
        onSelectRole: (role) {
          vm.setRole(role);
          Navigator.of(sheetContext).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final progress = vm.totalCount == 0
            ? 0.0
            : (vm.practicedCount / vm.totalCount).clamp(0.0, 1.0);

        return RefreshIndicator(
          onRefresh: vm.refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeroBanner(
                      trackLabel: vm.activeTrackLabel,
                      totalCount: vm.totalCount,
                      juniorCount: vm.juniorCount,
                      seniorCount: vm.seniorCount,
                      practicedCount: vm.practicedCount,
                      progress: progress,
                      onOpenMoreTracks: () => _openTracksPopup(context, vm),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      onChanged: vm.setSearch,
                      decoration: InputDecoration(
                        hintText:
                            'Search questions, LeetCode (palindrome, zeroes), topics...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: vm.search.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  vm.setSearch('');
                                },
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _RoleSelector(
                      selected: vm.selectedRole,
                      totalCount: vm.totalCount,
                      se1Count: vm.se1Count,
                      se2Count: vm.se2Count,
                      se3Count: vm.se3Count,
                      onSelected: vm.setRole,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ActionChip(
                          avatar: const Icon(
                            Icons.apps_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          label: Text(
                            'More Tracks (${vm.allTracksTotalCount > 0 ? vm.allTracksTotalCount : vm.totalCount})',
                          ),
                          onPressed: () => _openTracksPopup(context, vm),
                          backgroundColor: isDark
                              ? const Color(0xFF1B2420)
                              : AppColors.surface,
                          side: BorderSide(
                            color: isDark
                                ? const Color(0xFF38453E)
                                : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFFE6EEE9)
                                : AppColors.ink,
                          ),
                        ),
                        FilterChip(
                          avatar: Icon(
                            Icons.local_fire_department_rounded,
                            size: 16,
                            color: vm.mostAskedOnly
                                ? (isDark
                                      ? AppColors.amber
                                      : const Color(0xFF8C5A00))
                                : (isDark
                                      ? const Color(0xFF9AA89F)
                                      : AppColors.muted),
                          ),
                          label: Text('Most Asked (${vm.veryCommonCount})'),
                          selected: vm.mostAskedOnly,
                          onSelected: (_) => vm.toggleMostAskedOnly(),
                          selectedColor: isDark
                              ? const Color(0xFF3E3018)
                              : const Color(0xFFFFF3DA),
                          backgroundColor: isDark
                              ? const Color(0xFF1B2420)
                              : AppColors.surface,
                          side: BorderSide(
                            color: vm.mostAskedOnly
                                ? AppColors.amber
                                : (isDark
                                      ? const Color(0xFF38453E)
                                      : AppColors.border),
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: vm.mostAskedOnly
                                ? (isDark
                                      ? AppColors.amber
                                      : const Color(0xFF8C5A00))
                                : (isDark
                                      ? const Color(0xFFCAD6CE)
                                      : AppColors.muted),
                          ),
                          showCheckmark: false,
                        ),
                        FilterChip(
                          avatar: Icon(
                            Icons.pending_actions_rounded,
                            size: 16,
                            color: vm.unpracticedOnly
                                ? (isDark
                                      ? Colors.white
                                      : AppColors.primaryDark)
                                : (isDark
                                      ? const Color(0xFF9AA89F)
                                      : AppColors.muted),
                          ),
                          label: const Text('Unpracticed Only'),
                          selected: vm.unpracticedOnly,
                          onSelected: (_) => vm.toggleUnpracticedOnly(),
                          selectedColor: isDark
                              ? const Color(0xFF235C44)
                              : AppColors.accent,
                          backgroundColor: isDark
                              ? const Color(0xFF1B2420)
                              : AppColors.surface,
                          side: BorderSide(
                            color: vm.unpracticedOnly
                                ? AppColors.primary
                                : (isDark
                                      ? const Color(0xFF38453E)
                                      : AppColors.border),
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: vm.unpracticedOnly
                                ? (isDark
                                      ? Colors.white
                                      : AppColors.primaryDark)
                                : (isDark
                                      ? const Color(0xFFCAD6CE)
                                      : AppColors.muted),
                          ),
                          showCheckmark: false,
                        ),
                      ],
                    ),
                    if (vm.topics.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _TopicChip(
                              label: 'All topics',
                              selected: vm.selectedTopic == null,
                              onTap: () => vm.setTopic(null),
                            ),
                            ...vm.topics.map(
                              (topic) => Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: _TopicChip(
                                  label: topic,
                                  selected: vm.selectedTopic == topic,
                                  onTap: () => vm.setTopic(topic),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          '${vm.questions.length} ${vm.questions.length == 1 ? 'question' : 'questions'}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFF9AA89F)
                                : AppColors.muted,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          vm.activeTrackLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? const Color(0xFF62B58C)
                                : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              if (vm.isLoading && vm.questions.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (vm.errorMessage != null && vm.questions.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorState(
                    message: vm.errorMessage!,
                    onRetry: vm.refresh,
                  ),
                )
              else if (vm.questions.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    onReset: () {
                      _searchController.clear();
                      vm.clearFilters();
                    },
                  ),
                )
              else
                SliverList.separated(
                  itemCount: vm.questions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = vm.questions[index];
                    return _InterviewQuestionCard(
                      key: ValueKey(item.id),
                      question: item,
                      index: index + 1,
                      showCategoryBadge: vm.selectedCategory == null,
                      practiced: vm.isPracticed(item.id),
                      onTogglePracticed: () => vm.togglePracticed(item.id),
                    );
                  },
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        );
      },
    );
  }
}

class _TracksAndRolesSheet extends StatelessWidget {
  const _TracksAndRolesSheet({
    required this.viewModel,
    required this.onSelectCategory,
    required this.onSelectRole,
  });

  final InterviewViewModel viewModel;
  final ValueChanged<InterviewCategory?> onSelectCategory;
  final ValueChanged<InterviewRole?> onSelectRole;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? const Color(0xFFE6EEE9) : AppColors.ink;
    final muted = isDark ? const Color(0xFF9AA89F) : AppColors.muted;
    final categories = viewModel.categories.isNotEmpty
        ? viewModel.categories
        : InterviewCategory.values
              .map(
                (c) => InterviewCategorySummary(
                  category: c,
                  label: c.label,
                  count: 0,
                ),
              )
              .toList(growable: false);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Languages, Tracks & Roles',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Switch between Java, LeetCode DSA, Kotlin/Android, Node, React, SQL & Reasoning',
                          style: TextStyle(fontSize: 12.5, color: muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'POSITION / ROLE LEVEL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .9,
                  color: muted,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _SheetRoleChip(
                    label: 'All Roles',
                    selected: viewModel.selectedRole == null,
                    onTap: () => onSelectRole(null),
                  ),
                  _SheetRoleChip(
                    label: 'SE1 · Junior',
                    selected: viewModel.selectedRole == InterviewRole.se1,
                    onTap: () => onSelectRole(InterviewRole.se1),
                  ),
                  _SheetRoleChip(
                    label: 'SE2 · Mid-Level',
                    selected: viewModel.selectedRole == InterviewRole.se2,
                    onTap: () => onSelectRole(InterviewRole.se2),
                  ),
                  _SheetRoleChip(
                    label: 'SE3 · Senior',
                    selected: viewModel.selectedRole == InterviewRole.se3,
                    onTap: () => onSelectRole(InterviewRole.se3),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'LANGUAGES & INTERVIEW TRACKS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .9,
                  color: muted,
                ),
              ),
              const SizedBox(height: 10),
              _TrackOptionTile(
                icon: Icons.layers_rounded,
                title: 'All Interview Tracks',
                subtitle: 'Every language, LeetCode DSA, SQL & reasoning combined',
                count: viewModel.allTracksTotalCount,
                selected: viewModel.selectedCategory == null,
                onTap: () => onSelectCategory(null),
              ),
              const SizedBox(height: 8),
              ...categories.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _TrackOptionTile(
                    icon: _iconForCategory(item.category),
                    title: item.label,
                    subtitle: _subtitleForCategory(item.category),
                    count: item.count,
                    selected: viewModel.selectedCategory == item.category,
                    onTap: () => onSelectCategory(item.category),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _iconForCategory(InterviewCategory category) =>
      switch (category) {
        InterviewCategory.javaSpringBoot => Icons.coffee_rounded,
        InterviewCategory.dsaLeetcode => Icons.code_rounded,
        InterviewCategory.kotlinAndroid => Icons.android_rounded,
        InterviewCategory.nodeJs => Icons.hub_rounded,
        InterviewCategory.react => Icons.web_rounded,
        InterviewCategory.sql => Icons.storage_rounded,
        InterviewCategory.reasoning => Icons.psychology_rounded,
      };

  static String _subtitleForCategory(InterviewCategory category) =>
      switch (category) {
        InterviewCategory.javaSpringBoot =>
          'Core DI, JPA, @Transactional, Security, Microservices',
        InterviewCategory.dsaLeetcode =>
          'Move Zeroes, Palindrome, Two Sum, Sliding Window, LRU Cache',
        InterviewCategory.kotlinAndroid =>
          'Coroutines, StateFlow, Jetpack Compose, WorkManager, ANRs',
        InterviewCategory.nodeJs =>
          'Event Loop, Streams, Backpressure, Worker Threads, Express',
        InterviewCategory.react =>
          'Virtual DOM, Hooks, Performance, Context, Concurrent UI',
        InterviewCategory.sql =>
          'Window functions, Joins, Indexes, EXPLAIN ANALYZE, ACID',
        InterviewCategory.reasoning =>
          'Logic puzzles, latency debugging, estimation & trade-offs',
      };
}

class _SheetRoleChip extends StatelessWidget {
  const _SheetRoleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
      backgroundColor: isDark ? const Color(0xFF1B2420) : AppColors.surface,
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: selected
            ? Colors.white
            : (isDark ? const Color(0xFFE6EEE9) : AppColors.ink),
      ),
      showCheckmark: false,
    );
  }
}

class _TrackOptionTile extends StatelessWidget {
  const _TrackOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected
        ? (isDark ? const Color(0xFF1E3E30) : AppColors.accent)
        : (isDark ? const Color(0xFF1B2420) : AppColors.surface);
    final border = selected
        ? AppColors.primary
        : (isDark ? const Color(0xFF33423A) : AppColors.border);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: selected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary
                      : (isDark
                            ? const Color(0xFF26332D)
                            : const Color(0xFFF0F4F1)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: selected
                      ? Colors.white
                      : (isDark ? const Color(0xFF7AD6A8) : AppColors.primary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? const Color(0xFFE6EEE9) : AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? const Color(0xFF9AA89F)
                            : AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary
                      : (isDark
                            ? const Color(0xFF26332D)
                            : const Color(0xFFF0F4F1)),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: selected
                        ? Colors.white
                        : (isDark ? const Color(0xFFE6EEE9) : AppColors.ink),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.trackLabel,
    required this.totalCount,
    required this.juniorCount,
    required this.seniorCount,
    required this.practicedCount,
    required this.progress,
    required this.onOpenMoreTracks,
  });

  final String trackLabel;
  final int totalCount;
  final int juniorCount;
  final int seniorCount;
  final int practicedCount;
  final double progress;
  final VoidCallback onOpenMoreTracks;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.primaryDark,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'INTERVIEW PREP HUB',
                    style: TextStyle(
                      color: AppColors.amber,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    trackLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonalIcon(
              onPressed: onOpenMoreTracks,
              icon: const Icon(Icons.apps_rounded, size: 18),
              label: const Text('More'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: .15),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Real LinkedIn & LeetCode questions with progressive hints, code examples, and SE1–SE3 role filters.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: .8),
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _StatPill(label: '$juniorCount Junior'),
            _StatPill(label: '$seniorCount Senior'),
            _StatPill(label: '$practicedCount/$totalCount Practiced'),
          ],
        ),
        if (totalCount > 0) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: .16),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.amber),
            ),
          ),
        ],
      ],
    ),
  );
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _RoleSelector extends StatelessWidget {
  const _RoleSelector({
    required this.selected,
    required this.totalCount,
    required this.se1Count,
    required this.se2Count,
    required this.se3Count,
    required this.onSelected,
  });

  final InterviewRole? selected;
  final int totalCount;
  final int se1Count;
  final int se2Count;
  final int se3Count;
  final ValueChanged<InterviewRole?> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _LevelButton(
          label: 'All ($totalCount)',
          selected: selected == null,
          onTap: () => onSelected(null),
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: _LevelButton(
          label: 'SE1 ($se1Count)',
          selected: selected == InterviewRole.se1,
          onTap: () => onSelected(InterviewRole.se1),
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: _LevelButton(
          label: 'SE2 ($se2Count)',
          selected: selected == InterviewRole.se2,
          onTap: () => onSelected(InterviewRole.se2),
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: _LevelButton(
          label: 'SE3 ($se3Count)',
          selected: selected == InterviewRole.se3,
          onTap: () => onSelected(InterviewRole.se3),
        ),
      ),
    ],
  );
}

class _LevelButton extends StatelessWidget {
  const _LevelButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected
        ? AppColors.primary
        : (isDark ? const Color(0xFF1B2420) : AppColors.surface);
    final border = selected
        ? AppColors.primary
        : (isDark ? const Color(0xFF38453E) : AppColors.border);
    final fg = selected
        ? Colors.white
        : (isDark ? const Color(0xFFE6EEE9) : AppColors.ink);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: isDark ? const Color(0xFF235C44) : AppColors.accent,
      backgroundColor: isDark ? const Color(0xFF1B2420) : AppColors.surface,
      side: BorderSide(
        color: selected
            ? AppColors.primary
            : (isDark ? const Color(0xFF38453E) : AppColors.border),
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: selected
            ? (isDark ? Colors.white : AppColors.primaryDark)
            : (isDark ? const Color(0xFFCAD6CE) : AppColors.muted),
      ),
      showCheckmark: false,
    );
  }
}

class _InterviewQuestionCard extends StatefulWidget {
  const _InterviewQuestionCard({
    required this.question,
    required this.index,
    required this.showCategoryBadge,
    required this.practiced,
    required this.onTogglePracticed,
    super.key,
  });

  final InterviewQuestion question;
  final int index;
  final bool showCategoryBadge;
  final bool practiced;
  final VoidCallback onTogglePracticed;

  @override
  State<_InterviewQuestionCard> createState() => _InterviewQuestionCardState();
}

class _InterviewQuestionCardState extends State<_InterviewQuestionCard> {
  int _revealedHints = 0;
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF1B2420) : AppColors.surface;
    final border = isDark ? const Color(0xFF314038) : AppColors.border;
    final ink = isDark ? const Color(0xFFE6EEE9) : AppColors.ink;
    final muted = isDark ? const Color(0xFF9AA89F) : AppColors.muted;

    final roleBg = switch (q.role) {
      InterviewRole.se3 =>
        isDark ? const Color(0xFF33264D) : const Color(0xFFEEE8FD),
      InterviewRole.se2 =>
        isDark ? const Color(0xFF1C354A) : const Color(0xFFE3F2FD),
      InterviewRole.se1 => isDark ? const Color(0xFF1A3A2D) : AppColors.accent,
    };
    final roleFg = switch (q.role) {
      InterviewRole.se3 =>
        isDark ? const Color(0xFFD2B8FF) : const Color(0xFF563299),
      InterviewRole.se2 =>
        isDark ? const Color(0xFF90CAF9) : const Color(0xFF1565C0),
      InterviewRole.se1 =>
        isDark ? const Color(0xFF7AD6A8) : AppColors.primaryDark,
    };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: widget.practiced ? AppColors.primary : border,
          width: widget.practiced ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Badge(label: q.role.code, bg: roleBg, fg: roleFg),
              if (widget.showCategoryBadge) ...[
                const SizedBox(width: 6),
                _Badge(
                  label: q.category.label,
                  bg: isDark
                      ? const Color(0xFF21362D)
                      : const Color(0xFFE9F4EE),
                  fg: isDark
                      ? const Color(0xFF8BE0B5)
                      : AppColors.primaryDark,
                ),
              ],
              const SizedBox(width: 6),
              Flexible(
                child: _Badge(
                  label: q.topic,
                  bg: isDark
                      ? const Color(0xFF26332D)
                      : const Color(0xFFF1F4F2),
                  fg: muted,
                ),
              ),
              if (q.isVeryCommon) ...[
                const SizedBox(width: 6),
                _Badge(
                  label: 'Most Asked',
                  bg: isDark
                      ? const Color(0xFF3E3018)
                      : const Color(0xFFFFF3DA),
                  fg: isDark ? AppColors.amber : const Color(0xFF8C5A00),
                ),
              ],
              const Spacer(),
              IconButton(
                onPressed: widget.onTogglePracticed,
                tooltip: widget.practiced
                    ? 'Marked as practiced'
                    : 'Mark as practiced',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  widget.practiced
                      ? Icons.check_circle_rounded
                      : Icons.check_circle_outline_rounded,
                  color: widget.practiced ? AppColors.primary : muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'QUESTION ${widget.index}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .9,
                  color: isDark ? const Color(0xFF62B58C) : AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '· ${q.askedIn}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            q.question,
            style: TextStyle(
              fontSize: 16,
              height: 1.38,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (q.hints.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    if (_revealedHints < q.hints.length) {
                      _revealedHints++;
                    } else {
                      _revealedHints = 0;
                    }
                  }),
                  icon: Icon(
                    _revealedHints == 0
                        ? Icons.lightbulb_outline_rounded
                        : Icons.lightbulb_rounded,
                    size: 18,
                  ),
                  label: Text(
                    _revealedHints == 0
                        ? 'Show Hint (1/${q.hints.length})'
                        : _revealedHints < q.hints.length
                        ? 'Next Hint (${_revealedHints + 1}/${q.hints.length})'
                        : 'Hide Hints',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark
                        ? AppColors.amber
                        : const Color(0xFF8C5A00),
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF644D22)
                          : const Color(0xFFE9CFA0),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              FilledButton.tonalIcon(
                onPressed: () => setState(() => _showAnswer = !_showAnswer),
                icon: Icon(
                  _showAnswer
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 18,
                ),
                label: Text(_showAnswer ? 'Hide Answer' : 'Show Answer'),
                style: FilledButton.styleFrom(
                  backgroundColor: isDark
                      ? const Color(0xFF214A38)
                      : AppColors.accent,
                  foregroundColor: isDark
                      ? const Color(0xFF9BE6BE)
                      : AppColors.primaryDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          if (_revealedHints > 0) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2A2416)
                    : const Color(0xFFFFFBF0),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF5A4822)
                      : const Color(0xFFF2DFB6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_rounded,
                        size: 16,
                        color: isDark
                            ? AppColors.amber
                            : const Color(0xFF9A6600),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'HINTS ($_revealedHints/${q.hints.length})',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .8,
                          color: isDark
                              ? AppColors.amber
                              : const Color(0xFF9A6600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < _revealedHints; i++) ...[
                    if (i > 0) const SizedBox(height: 6),
                    Text(
                      '${i + 1}. ${q.hints[i]}',
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (_showAnswer) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF15241D)
                    : const Color(0xFFF4FAF6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF2B5240)
                      : const Color(0xFFCDE5D6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.menu_book_rounded,
                        size: 16,
                        color: isDark
                            ? const Color(0xFF62B58C)
                            : AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'ANSWER',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .8,
                          color: isDark
                              ? const Color(0xFF62B58C)
                              : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    q.answer,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.55,
                      color: ink,
                    ),
                  ),
                  if (q.codeExample != null &&
                      q.codeExample!.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131B17),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Text(
                          q.codeExample!,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12.5,
                            height: 1.45,
                            color: Color(0xFFD7F2E3),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (q.keyPoints.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'KEY INTERVIEW TAKEAWAYS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .8,
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...q.keyPoints.map(
                      (point) => Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Icon(
                                Icons.circle,
                                size: 6,
                                color: isDark
                                    ? const Color(0xFF62B58C)
                                    : AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                point,
                                style: TextStyle(
                                  fontSize: 13.2,
                                  height: 1.4,
                                  color: ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: fg,
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 40,
            color: AppColors.danger,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.danger),
          ),
          const SizedBox(height: 14),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onReset});
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 40,
            color: AppColors.muted,
          ),
          const SizedBox(height: 10),
          const Text(
            'No interview questions match your filter.',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onReset, child: const Text('Clear filters')),
        ],
      ),
    ),
  );
}
