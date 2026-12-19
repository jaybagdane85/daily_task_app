import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/services/auth_service.dart';
import '../../../data/models/task_model.dart';
import '../controllers/task_controller.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  static const _headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xff5B4FE9), Color(0xff3B82F6), Color(0xff6366F1)],
  );

  late final TaskController c;
  int tab = 0;
  DateTime selected = DateTime.now();
  final _searchCtrl = TextEditingController();
  final _homeSearchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    c = Get.find<TaskController>();
    _searchCtrl.text = c.searchQuery.value;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _homeSearchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final _ = (
        c.tasks.length,
        c.isLoading.value,
        c.searchQuery.value,
        c.filter.value,
        c.sortBy.value,
        c.displayName.value,
      );

      return Scaffold(
        backgroundColor: const Color(0xffF5F6FB),
        extendBody: true,
        // Keep bottom nav + FAB pinned; keyboard should not lift them.
        resizeToAvoidBottomInset: false,
        body: c.isLoading.value && c.tasks.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              )
            : IndexedStack(
                index: tab,
                children: [_home(), _tasks(), _calendar(), _profile()],
              ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: _CenterFab(onTap: () => _openForm()),
        bottomNavigationBar: _FloatingBottomNav(
          index: tab,
          onChanged: (i) => setState(() => tab = i),
        ),
      );
    });
  }

  // ───────────────────────────── HOME ─────────────────────────────

  Widget _home() {
    final name = c.displayName.value.isEmpty ? 'there' : c.displayName.value;
    final ongoing = c.ongoingTasks;
    final recent = c.recentActivity;
    final homeQuery = _homeSearchCtrl.text.trim().toLowerCase();
    final filteredOngoing = homeQuery.isEmpty
        ? ongoing
        : ongoing
              .where(
                (t) => '${t.title} ${t.description} ${t.category}'
                    .toLowerCase()
                    .contains(homeQuery),
              )
              .toList();
    final filteredRecent = homeQuery.isEmpty
        ? recent
        : recent
              .where(
                (t) => '${t.title} ${t.description} ${t.category}'
                    .toLowerCase()
                    .contains(homeQuery),
              )
              .toList();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            _homeHeader(name),
            Positioned(
              left: 20,
              right: 20,
              bottom: -28,
              child: _homeSearchBar(),
            ),
          ],
        ),
        // Space for overlapping search + gap before Overview.
        const SizedBox(height: 44),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _overviewHeader(),
              const SizedBox(height: 14),
              _statsGrid(),
              const SizedBox(height: 16),
              _sectionTitle(
                'Ongoing Task',
                actionLabel: 'View All',
                onAction: () => setState(() => tab = 1),
              ),
              const SizedBox(height: 12),
              if (filteredOngoing.isEmpty)
                _emptyCard(
                  homeQuery.isEmpty
                      ? 'No ongoing tasks yet. Tap + to add one.'
                      : 'No ongoing tasks match your search.',
                )
              else
                ...filteredOngoing.take(3).map(_featuredOngoingCard),
              const SizedBox(height: 28),
              _sectionTitle(
                'Recent Tasks',
                actionLabel: 'View All',
                onAction: () => setState(() => tab = 1),
              ),
              const SizedBox(height: 14),
              if (filteredRecent.isEmpty)
                _emptyCard("You don't have any tasks yet.")
              else
                ...filteredRecent.map(_recentTaskCard),
            ],
          ),
        ),
      ],
    );
  }

  Widget _homeHeader(String name) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, top + 12, 20, 56),
      decoration: const BoxDecoration(
        gradient: _headerGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.check_box_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'TaskFlow',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _headerIconButton(
                icon: Icons.notifications_none_rounded,
                badge: c.overdueCount > 0 || c.todayCount > 0,
                onTap: () {
                  Get.snackbar(
                    'Notifications',
                    c.overdueCount > 0
                        ? 'You have ${c.overdueCount} overdue task(s).'
                        : 'You are all caught up.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => setState(() => tab = 3),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person_rounded,
                      color: AppTheme.primary,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            '${_greeting()}, $name 👋',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Stay focused. Get things done!',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _homeSearchBar() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff4F46E5).withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),
          const Icon(Icons.search_rounded, color: AppTheme.muted),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _homeSearchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search tasks, categories…',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: true,
                fillColor: Colors.transparent,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: AppTheme.lavender,
              borderRadius: BorderRadius.circular(16),
            ),
            child: IconButton(
              onPressed: () => setState(() => tab = 1),
              icon: const Icon(
                Icons.tune_rounded,
                color: AppTheme.primary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _overviewHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.ink,
            ),
          ),
        ),
        Icon(Icons.calendar_today_rounded, size: 14, color: AppTheme.muted),
        const SizedBox(width: 6),
        Text(
          DateFormat('EEE, d MMM yyyy').format(DateTime.now()),
          style: const TextStyle(
            color: AppTheme.muted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _statsGrid() {
    final items = [
      _StatSpec(
        'Total Tasks',
        c.totalTasks,
        Icons.grid_view_rounded,
        const Color(0xff6A5AE0),
        const Color(0xffF0EEFF),
        () {
          c.filter.value = 'All';
          setState(() => tab = 1);
        },
      ),
      _StatSpec(
        'Pending',
        c.pendingTasks,
        Icons.timelapse_rounded,
        const Color(0xffF59E0B),
        const Color(0xffFFF7E8),
        () {
          c.filter.value = 'Pending';
          setState(() => tab = 1);
        },
      ),
      _StatSpec(
        'Done',
        c.completedTasks,
        Icons.check_circle_outline,
        const Color(0xff10B981),
        const Color(0xffE8FBF3),
        () {
          c.filter.value = 'Completed';
          setState(() => tab = 1);
        },
      ),
      _StatSpec(
        'Today',
        c.todayCount,
        Icons.today_outlined,
        const Color(0xff0EA5E9),
        const Color(0xffE8F7FE),
        () {
          c.filter.value = 'Today';
          setState(() => tab = 1);
        },
      ),
      _StatSpec(
        'Upcoming',
        c.upcomingCount,
        Icons.upcoming_outlined,
        const Color(0xff8B5CF6),
        const Color(0xffF3EEFF),
        () {
          c.filter.value = 'Upcoming';
          setState(() => tab = 1);
        },
      ),
      _StatSpec(
        'Overdue',
        c.overdueCount,
        Icons.warning_amber_rounded,
        const Color(0xffEF4444),
        const Color(0xffFEECEC),
        () {
          c.filter.value = 'Overdue';
          setState(() => tab = 1);
        },
      ),
    ];

    return Column(
      children: [
        for (var row = 0; row < 3; row++) ...[
          if (row > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _statCard(items[row * 2])),
                const SizedBox(width: 12),
                Expanded(child: _statCard(items[row * 2 + 1])),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _statCard(_StatSpec spec) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: spec.onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.border),
            boxShadow: AppTheme.softShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: spec.bg,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(spec.icon, color: spec.color, size: 17),
                  ),
                  Text(
                    '${spec.value}',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: spec.color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                spec.title,
                style: const TextStyle(
                  color: AppTheme.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 2,
                children: [
                  Text(
                    'View details',
                    style: TextStyle(
                      color: spec.color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 10,
                    color: spec.color,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featuredOngoingCard(TaskModel t) {
    final progress = c.progressOf(t);
    final pct = (progress * 100).round();
    final dueLabel = _relativeDueLabel(t.dueDate);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openForm(old: t),
          borderRadius: BorderRadius.circular(24),
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff5B4FE9), Color(0xff3B82F6)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xff4F46E5).withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(_categoryIcon(t.category), color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        t.description.isEmpty
                            ? 'No description'
                            : t.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _glassChip(t.priority),
                          _glassChip(dueLabel, icon: Icons.calendar_today),
                          _glassChip(t.category, icon: Icons.folder_outlined),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 5,
                          backgroundColor: Colors.white.withValues(alpha: 0.22),
                          valueColor: const AlwaysStoppedAnimation(
                            Colors.white,
                          ),
                        ),
                      ),
                      Text(
                        '$pct%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _glassChip(String label, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentTaskCard(TaskModel t) {
    final color = _priorityColor(t.priority);
    final dueLabel = _relativeDueLabel(t.dueDate);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.softShadow,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _openForm(old: t),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.lavender,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(_categoryIcon(t.category), color: AppTheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      t.description.isEmpty ? t.category : t.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _softChip(
                          dueLabel,
                          AppTheme.info,
                          icon: Icons.calendar_today,
                        ),
                        _softChip(
                          t.category,
                          AppTheme.primary,
                          icon: Icons.folder_outlined,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      t.priority,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onSelected: (v) {
                      if (v == 'edit') _openForm(old: t);
                      if (v == 'toggle') c.toggle(t);
                      if (v == 'delete') _delete(t);
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          t.isCompleted ? 'Mark pending' : 'Mark complete',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _softChip(String label, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────── MY TASKS ─────────────────────────────

  Widget _tasks() {
    final list = c.filteredTasks;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top),
        const Text(
          'My Tasks',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppTheme.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${list.length} task${list.length == 1 ? '' : 's'} shown',
          style: const TextStyle(color: AppTheme.muted),
        ),
        const SizedBox(height: 16),
        _searchField(
          controller: _searchCtrl,
          hint: 'Search tasks',
          onChanged: (v) => c.searchQuery.value = v,
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: TaskController.filters.map((f) {
              final selected = c.filter.value == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f),
                  selected: selected,
                  onSelected: (_) => c.filter.value = f,
                  selectedColor: AppTheme.lavender,
                  labelStyle: TextStyle(
                    color: selected ? AppTheme.primary : AppTheme.muted,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: selected ? AppTheme.primary : AppTheme.border,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.border),
            boxShadow: AppTheme.softShadow,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: c.sortBy.value,
              isExpanded: true,
              icon: const Icon(Icons.swap_vert_rounded, color: AppTheme.muted),
              items: TaskController.sortOptions
                  .map(
                    (e) =>
                        DropdownMenuItem(value: e, child: Text('Sort by $e')),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) c.sortBy.value = v;
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (list.isEmpty)
          _emptyCard(
            c.searchQuery.value.isNotEmpty
                ? 'No tasks found.'
                : c.filter.value == 'Pending'
                ? 'Great! You have completed all your tasks.'
                : 'No tasks here yet.',
          )
        else
          ...list.map(_taskTile),
      ],
    );
  }

  // ───────────────────────────── CALENDAR ─────────────────────────────

  Widget _calendar() {
    final year = selected.year;
    final month = selected.month;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstWeekday = DateTime(year, month, 1).weekday % 7;
    final dayTasks = c.tasksForDate(selected);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top),
        const Text(
          'Calendar',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppTheme.ink,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppTheme.border),
            boxShadow: AppTheme.softShadow,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _roundIconButton(
                    icon: Icons.chevron_left_rounded,
                    onTap: () =>
                        setState(() => selected = DateTime(year, month - 1)),
                    size: 40,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        DateFormat('MMMM yyyy').format(selected),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  _roundIconButton(
                    icon: Icons.chevron_right_rounded,
                    onTap: () =>
                        setState(() => selected = DateTime(year, month + 1)),
                    size: 40,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final dayWidth = constraints.maxWidth / 7;
                  return Column(
                    children: [
                      Row(
                        children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                            .map(
                              (day) => SizedBox(
                                width: dayWidth,
                                child: Center(
                                  child: Text(
                                    day,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        children: [
                          ...List.generate(
                            firstWeekday,
                            (_) => SizedBox(width: dayWidth, height: 46),
                          ),
                          ...List.generate(daysInMonth, (i) {
                            final d = i + 1;
                            final date = DateTime(year, month, d);
                            final has = c.hasTasksOn(date);
                            final isSelected = DateUtils.isSameDay(
                              date,
                              selected,
                            );
                            final isToday = DateUtils.isSameDay(
                              date,
                              DateTime.now(),
                            );
                            return SizedBox(
                              width: dayWidth,
                              height: 46,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => setState(() => selected = date),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  margin: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppTheme.primary
                                        : isToday
                                        ? AppTheme.lavender
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '$d',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isSelected
                                              ? Colors.white
                                              : AppTheme.ink,
                                        ),
                                      ),
                                      if (has)
                                        Container(
                                          width: 5,
                                          height: 5,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? Colors.white
                                                : AppTheme.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat('EEEE, d MMM').format(selected),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.lavender,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${dayTasks.length} ${dayTasks.length == 1 ? 'task' : 'tasks'}',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (dayTasks.isEmpty)
          _emptyCard('No tasks on this day.')
        else
          ...dayTasks.map(_taskTile),
      ],
    );
  }

  // ───────────────────────────── PROFILE ─────────────────────────────

  Widget _profile() {
    return FutureBuilder(
      future: Get.find<AuthService>().restore(),
      builder: (context, snapshot) {
        final u = snapshot.data;
        String memberSince = '—';
        if (u?.createdAt != null) {
          try {
            memberSince = DateFormat(
              'MMM yyyy',
            ).format(DateTime.parse(u!.createdAt));
          } catch (_) {
            memberSince = u!.createdAt;
          }
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top),
            const Text(
              'Profile',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Manage your account and preferences',
              style: TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: _headerGradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.45),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    u?.fullName ?? 'Profile',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '@${u?.username ?? ''}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Member since $memberSince',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Account',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 10),
            _accountInfoTile(
              Icons.badge_outlined,
              'Full name',
              u?.fullName ?? '—',
            ),
            _accountInfoTile(
              Icons.alternate_email_rounded,
              'Username',
              u?.username ?? '—',
            ),
            const SizedBox(height: 18),
            const Text(
              'Quick actions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 10),
            _settingsTile(
              Icons.checklist_rounded,
              'Go to My Tasks',
              () => setState(() => tab = 1),
            ),
            _settingsTile(
              Icons.calendar_month_rounded,
              'Open Calendar',
              () => setState(() => tab = 2),
            ),
            _settingsTile(
              Icons.add_task_rounded,
              'Add new task',
              () => _openForm(),
            ),
            const SizedBox(height: 18),
            const Text(
              'Support',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 10),
            _settingsTile(
              Icons.info_outline_rounded,
              'About TaskFlow',
              () => Get.dialog(
                AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  title: const Text('TaskFlow'),
                  content: const Text(
                    'A focused place for your daily tasks.\nVersion 1.0.0',
                  ),
                  actions: [
                    TextButton(onPressed: Get.back, child: const Text('Close')),
                  ],
                ),
              ),
            ),
            _settingsTile(
              Icons.logout_rounded,
              'Log out',
              _logout,
              danger: true,
            ),
          ],
        );
      },
    );
  }

  Widget _accountInfoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.lavender,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool danger = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: ListTile(
        leading: Icon(icon, color: danger ? AppTheme.danger : AppTheme.primary),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: danger ? AppTheme.danger : AppTheme.ink,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.soft),
        onTap: onTap,
      ),
    );
  }

  // ───────────────────────────── SHARED ─────────────────────────────

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _relativeDueLabel(String dueDate) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final tomorrow = DateFormat(
      'yyyy-MM-dd',
    ).format(DateTime.now().add(const Duration(days: 1)));
    if (dueDate == today) return 'Today';
    if (dueDate == tomorrow) return 'Tomorrow';
    try {
      return DateFormat('d MMM').format(DateTime.parse(dueDate));
    } catch (_) {
      return dueDate;
    }
  }

  Widget _taskTile(TaskModel t) {
    final priorityColor = _priorityColor(t.priority);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final isOverdue = !t.isCompleted && t.dueDate.compareTo(today) < 0;
    final status = t.isCompleted
        ? 'Complete'
        : isOverdue
        ? 'Overdue'
        : 'Pending';
    final statusColor = t.isCompleted
        ? const Color(0xff159A68)
        : isOverdue
        ? AppTheme.danger
        : const Color(0xff3974D8);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: SizedBox(
              width: 30,
              height: 30,
              child: Checkbox(
                value: t.isCompleted,
                onChanged: (_) => c.toggle(t),
                activeColor: AppTheme.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.title,
                  softWrap: true,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 15,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (t.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    t.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _miniChip(status, statusColor),
                    _miniChip(t.category, AppTheme.primary),
                    _miniChip(t.priority, priorityColor),
                    _miniChip(
                      '${t.dueDate}${t.dueTime.isEmpty ? '' : ' · ${t.dueTime}'}',
                      AppTheme.muted,
                    ),
                    if (t.reminder) _miniChip('Reminder', AppTheme.violet),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            icon: const Icon(Icons.more_vert_rounded, color: AppTheme.muted),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: (v) {
              if (v == 'edit') _openForm(old: t);
              if (v == 'delete') _delete(t);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _searchField({
    required TextEditingController controller,
    required String hint,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.softShadow,
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.muted),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: true,
          fillColor: Colors.transparent,
        ),
      ),
    );
  }

  Widget _sectionTitle(
    String title, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.ink,
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel,
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppTheme.primary,
                  size: 18,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _emptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.lavender,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.event_note_outlined,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.muted, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required VoidCallback onTap,
    bool badge = false,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white.withValues(alpha: 0.18),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(icon, color: Colors.white),
            ),
          ),
        ),
        if (badge)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xffFF4D4F),
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }

  Widget _roundIconButton({
    required IconData icon,
    required VoidCallback onTap,
    double size = 46,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.border),
          ),
          child: Icon(icon, color: AppTheme.ink),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Work':
        return Icons.work_outline_rounded;
      case 'Study':
        return Icons.menu_book_rounded;
      case 'Shopping':
        return Icons.shopping_bag_outlined;
      case 'Health':
        return Icons.favorite_border_rounded;
      case 'Other':
        return Icons.apps_rounded;
      default:
        return Icons.person_outline_rounded;
    }
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return AppTheme.danger;
      case 'Low':
        return AppTheme.success;
      default:
        return AppTheme.warning;
    }
  }

  Future<void> _openForm({TaskModel? old}) async {
    final titleCtrl = TextEditingController(text: old?.title ?? '');
    final descCtrl = TextEditingController(text: old?.description ?? '');
    DateTime date = old == null
        ? DateTime.now()
        : DateTime.tryParse(old.dueDate) ?? DateTime.now();
    String time = old?.dueTime ?? '';
    String priority = TaskController.priorities.contains(old?.priority)
        ? old!.priority
        : 'Medium';
    String category = TaskController.categories.contains(old?.category)
        ? old!.category
        : 'Personal';
    bool reminder = old?.reminder ?? false;
    final formKey = GlobalKey<FormState>();

    await Get.bottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      StatefulBuilder(
        builder: (context, setSheetState) {
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.92,
            ),
            decoration: const BoxDecoration(
              color: AppTheme.bg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            old == null ? 'Add Task' : 'Edit Task',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            old == null
                                ? 'Create a new task for your day'
                                : 'Update your task details',
                            style: const TextStyle(color: AppTheme.muted),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Task Name',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: titleCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Enter Task Name',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Title is required'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Description',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: descCtrl,
                            minLines: 3,
                            maxLines: 8,
                            keyboardType: TextInputType.multiline,
                            decoration: const InputDecoration(
                              hintText: 'Add details…',
                              alignLabelWithHint: true,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Category',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: category,
                            decoration: const InputDecoration(
                              hintText: 'Choose Category',
                            ),
                            items: TaskController.categories
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Row(
                                      children: [
                                        Icon(
                                          _categoryIcon(e),
                                          size: 18,
                                          color: AppTheme.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(e),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setSheetState(() => category = v);
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Priority',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: TaskController.priorities.map((p) {
                              final selected = priority == p;
                              final color = _priorityColor(p);
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: p == 'High' ? 0 : 8,
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(22),
                                    onTap: () =>
                                        setSheetState(() => priority = p),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 160,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected ? color : Colors.white,
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: selected
                                              ? color
                                              : AppTheme.border,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          p,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? Colors.white
                                                : AppTheme.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _pickerButton(
                                  icon: Icons.calendar_today_rounded,
                                  label: DateFormat('d MMM yyyy').format(date),
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: date,
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2100),
                                    );
                                    if (picked != null) {
                                      setSheetState(() => date = picked);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _pickerButton(
                                  icon: Icons.access_time_rounded,
                                  label: time.isEmpty ? 'Select a time' : time,
                                  onTap: () async {
                                    TimeOfDay initial = TimeOfDay.now();
                                    if (time.isNotEmpty) {
                                      try {
                                        final parsed = DateFormat.jm().parse(
                                          time,
                                        );
                                        initial = TimeOfDay.fromDateTime(
                                          parsed,
                                        );
                                      } catch (_) {}
                                    }
                                    final picked = await showTimePicker(
                                      context: context,
                                      initialTime: initial,
                                    );
                                    if (picked != null && context.mounted) {
                                      setSheetState(
                                        () => time = picked.format(context),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: SwitchListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              title: const Text(
                                'Turn on Notifications',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              value: reminder,
                              activeColor: AppTheme.primary,
                              onChanged: (v) =>
                                  setSheetState(() => reminder = v),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Obx(() {
                            final saving = c.isSaving.value;
                            return Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: saving ? null : Get.back,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppTheme.ink,
                                      side: const BorderSide(
                                        color: AppTheme.border,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                    child: const Text(
                                      'Cancel',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: FilledButton(
                                    onPressed: saving
                                        ? null
                                        : () async {
                                            if (!(formKey.currentState
                                                    ?.validate() ??
                                                false)) {
                                              return;
                                            }
                                            final ok = await c.put(
                                              old: old,
                                              title: titleCtrl.text,
                                              desc: descCtrl.text,
                                              date: date,
                                              time: time,
                                              priority: priority,
                                              category: category,
                                              reminder: reminder,
                                            );
                                            if (ok) Get.back();
                                          },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppTheme.navy,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                    child: saving
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Text(
                                            old == null
                                                ? 'Add Task'
                                                : 'Save changes',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    titleCtrl.dispose();
    descCtrl.dispose();
  }

  Widget _pickerButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppTheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(TaskModel t) async {
    final yes = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Delete task?'),
        content: Text('Delete “${t.title}”?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Get.back(result: true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) await c.remove(t);
  }

  Future<void> _logout() async {
    c.clearSessionData();
    await Get.find<AuthService>().logout();
    Get.offAllNamed(Routes.login);
  }
}

class _StatSpec {
  final String title;
  final int value;
  final IconData icon;
  final Color color;
  final Color bg;
  final VoidCallback onTap;
  const _StatSpec(
    this.title,
    this.value,
    this.icon,
    this.color,
    this.bg,
    this.onTap,
  );
}

class _CenterFab extends StatelessWidget {
  const _CenterFab({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff5B4FE9), Color(0xff3B82F6)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff4F46E5).withValues(alpha: 0.4),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
        ),
      ),
    );
  }
}

class _FloatingBottomNav extends StatelessWidget {
  const _FloatingBottomNav({required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 76,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppTheme.border),
            boxShadow: AppTheme.softShadow,
          ),
          child: Row(
            children: [
              _navItem(0, Icons.home_rounded, Icons.home_outlined, 'Home'),
              _navItem(
                1,
                Icons.checklist_rounded,
                Icons.checklist_outlined,
                'My Tasks',
              ),
              // Reserve the same width as the centered add button so the
              // four destinations remain balanced on either side of it.
              const SizedBox(width: 64),
              _navItem(
                2,
                Icons.calendar_month_rounded,
                Icons.calendar_month_outlined,
                'Calendar',
              ),
              _navItem(
                3,
                Icons.person_rounded,
                Icons.person_outline_rounded,
                'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int i, IconData selectedIcon, IconData icon, String label) {
    final selected = index == i;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => onChanged(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 44,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppTheme.lavender : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                selected ? selectedIcon : icon,
                color: selected ? AppTheme.primary : AppTheme.muted,
                size: 21,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppTheme.primary : AppTheme.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
