import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../budgets/providers/budget_providers.dart';
import '../../budgets/screens/budget_form_screen.dart';
import '../../onboarding/providers/onboarding_providers.dart';
import '../../transactions/models/category_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../../transactions/screens/transaction_detail_screen.dart';
import '../../transactions/screens/transaction_form_screen.dart';

/// Which records the list below the chart shows.
enum _RecordFilter { zote, zilizotoka, zilizoingia, wiki, mwezi }

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  _RecordFilter _filter = _RecordFilter.zote;

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(settingsProvider).currencyCode;
    final transactions = ref.watch(transactionsProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final profile = ref.watch(userProfileProvider).value;
    final filter = _filter;

    final filtered = _applyFilter(transactions, filter);

    final today = DateUtils.dateOnly(DateTime.now());
    final todayIncome = transactions
        .where((t) => t.isIncome && DateUtils.isSameDay(t.date, today))
        .fold<double>(0, (sum, t) => sum + t.amount);
    final todaySpent = transactions
        .where((t) => !t.isIncome && DateUtils.isSameDay(t.date, today))
        .fold<double>(0, (sum, t) => sum + t.amount);
    final todayBalance = todayIncome - todaySpent;

    final budgetStatuses = ref.watch(budgetStatusesProvider).value ?? const [];
    final now = DateTime.now();
    final hasBudgetForMonth = budgetStatuses.any(
      (b) => b.budget.startDate.year == now.year && b.budget.startDate.month == now.month,
    );
    final monthBudgets = budgetStatuses.where((b) =>
        b.budget.startDate.year == now.year &&
        b.budget.startDate.month == now.month).toList();
    final totalBudget = monthBudgets.fold<double>(0, (s, b) => s + b.budget.amount);
    final totalSpent = monthBudgets.fold<double>(0, (s, b) => s + b.spent);
    final totalRemaining = totalBudget - totalSpent;

    return AppPage(
      children: [
        const SizedBox(height: 8),
        _GreetingHeader(name: profile?.firstName ?? ''),
        const SizedBox(height: 20),
        _BalanceCard(
          todayBalance: todayBalance,
          todayIncome: todayIncome,
          todaySpent: todaySpent,
          currency: currency,
          hasBudgetForMonth: hasBudgetForMonth,
          totalBudget: totalBudget,
          totalSpent: totalSpent,
          totalRemaining: totalRemaining,
        ),
        const SizedBox(height: 18),
        _FilterChips(
          value: filter,
          onChange: (f) => setState(() => _filter = f),
        ),
        const SizedBox(height: 18),
        _WeeklyTrendCard(transactions: transactions, currency: currency),
        const SizedBox(height: 18),
        if (filtered.isEmpty)
          _EmptyRecords(filtered: transactions.isNotEmpty)
        else
          _RecordsList(
            transactions: filtered,
            categories: categories,
            currency: currency,
          ),
        const SizedBox(height: 32),
      ],
    );
  }

  List<TransactionModel> _applyFilter(
    List<TransactionModel> all,
    _RecordFilter filter,
  ) {
    final now = DateTime.now();
    final list = switch (filter) {
      _RecordFilter.zote => all,
      _RecordFilter.zilizotoka => all.where((t) => !t.isIncome).toList(),
      _RecordFilter.zilizoingia => all.where((t) => t.isIncome).toList(),
      _RecordFilter.wiki =>
        all.where((t) => now.difference(t.date).inDays < 7).toList(),
      _RecordFilter.mwezi =>
        all
            .where((t) => t.date.year == now.year && t.date.month == now.month)
            .toList(),
    };
    final sorted = [...list]..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(8).toList();
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.name});

  final String name;

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Habari za Asubuhi 👋';
    if (hour < 16) return 'Habari za Mchana 👋';
    if (hour < 19) return 'Habari za Jioni 👋';
    return 'Habari za Usiku 👋';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final initials = name.isNotEmpty ? name[0].toUpperCase() : 'S';

    return Row(
      children: [
        NeumorphicBox(
          shape: BoxShape.circle,
          width: 54,
          height: 54,
          padding: EdgeInsets.zero,
          depth: 5,
          child: Center(
            child: Text(
              initials,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                name.isEmpty ? 'Karibu' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        Builder(
          builder: (ctx) => NeumorphicBox(
            onTap: () {
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: scheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text(
                        'Data imesasishwa!',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              );
            },
            shape: BoxShape.circle,
            width: 42,
            height: 42,
            padding: EdgeInsets.zero,
            depth: 4,
            child: Icon(
              Icons.sync_rounded,
              color: scheme.onSurfaceVariant,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: 8),
        NeumorphicBox(
          onTap: () => _showNotifications(context),
          shape: BoxShape.circle,
          width: 42,
          height: 42,
          padding: EdgeInsets.zero,
          depth: 4,
          child: Icon(
            Icons.notifications_outlined,
            color: scheme.onSurfaceVariant,
            size: 22,
          ),
        ),
      ],
    );
  }

  static void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => const _NotificationSheet(),
    );
  }
}

class _NotificationSheet extends ConsumerWidget {
  const _NotificationSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final budgetStatuses = ref.watch(budgetStatusesProvider).value ?? [];
    final now = DateTime.now();

    final alerts = <_NotifItem>[];
    for (final bs in budgetStatuses) {
      if (bs.budget.startDate.year == now.year &&
          bs.budget.startDate.month == now.month) {
        if (bs.isOverspent) {
          alerts.add(_NotifItem(
            icon: Icons.warning_amber_rounded,
            color: scheme.error,
            title: 'Bajeti imevuka kikomo',
            subtitle: '${bs.budget.name}: umetumia ${bs.percentUsed.round()}%',
          ));
        } else if (bs.progress >= 0.8) {
          alerts.add(_NotifItem(
            icon: Icons.info_outline_rounded,
            color: scheme.tertiary,
            title: 'Bajeti inakaribia kikomo',
            subtitle: '${bs.budget.name}: umetumia ${bs.percentUsed.round()}%',
          ));
        }
      }
    }

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              'Arifa',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const Divider(height: 1),
          if (alerts.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.notifications_none_rounded, size: 48, color: scheme.onSurfaceVariant),
                    const SizedBox(height: 12),
                    Text(
                      'Hakuna arifa mpya',
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final a in alerts)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: a.color.withValues(alpha: 0.12),
                        child: Icon(a.icon, color: a.color, size: 22),
                      ),
                      title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(a.subtitle),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _NotifItem {
  const _NotifItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
}

// ---------------------------------------------------------------------------
// Balance
// ---------------------------------------------------------------------------

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.todayBalance,
    required this.todayIncome,
    required this.todaySpent,
    required this.currency,
    required this.hasBudgetForMonth,
    required this.totalBudget,
    required this.totalSpent,
    required this.totalRemaining,
  });

  final double todayBalance;
  final double todayIncome;
  final double todaySpent;
  final String currency;
  final bool hasBudgetForMonth;
  final double totalBudget;
  final double totalSpent;
  final double totalRemaining;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fmt = NumberFormat('#,##0');

    return NeumorphicBox(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SALIO LA LEO',
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Formatters.currency(todayBalance, currency),
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                color: todayBalance >= 0 ? scheme.onSurface : scheme.error,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.trending_up_rounded, size: 16, color: Colors.green),
              const SizedBox(width: 4),
              Text(
                'Mapato: TSh ${fmt.format(todayIncome)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 16),
              Icon(Icons.trending_down_rounded, size: 16, color: scheme.error),
              const SizedBox(width: 4),
              Text(
                'Matumizi: TSh ${fmt.format(todaySpent)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            Formatters.swahiliMonthYear(DateTime.now()),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (hasBudgetForMonth) ...[
            _BudgetSummaryRow(
              label: 'Bajeti',
              value: 'TSh ${fmt.format(totalBudget)}',
              color: scheme.primary,
              icon: Icons.account_balance_wallet_outlined,
            ),
            const SizedBox(height: 8),
            _BudgetSummaryRow(
              label: 'Imetumika',
              value: 'TSh ${fmt.format(totalSpent)}',
              color: scheme.error,
              icon: Icons.trending_down_rounded,
            ),
            const SizedBox(height: 8),
            _BudgetSummaryRow(
              label: 'Imesalia',
              value: 'TSh ${fmt.format(totalRemaining)}',
              color: totalRemaining >= 0 ? Colors.green : scheme.error,
              icon: totalRemaining >= 0
                  ? Icons.check_circle_outline_rounded
                  : Icons.warning_amber_rounded,
            ),
          ] else ...[
            NeumorphicButton(
              onPressed: () => context.push(BudgetFormScreen.routePath),
              padding: const EdgeInsets.symmetric(vertical: 14),
              borderRadius: 18,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, size: 20),
                  SizedBox(width: 8),
                  Text('Tengeneza Bajeti Mpya'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BudgetSummaryRow extends StatelessWidget {
  const _BudgetSummaryRow({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Filter chips
// ---------------------------------------------------------------------------

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.value, required this.onChange});

  final _RecordFilter value;
  final ValueChanged<_RecordFilter> onChange;

  static const _labels = {
    _RecordFilter.zote: 'Zote',
    _RecordFilter.zilizotoka: 'Zilizotoka',
    _RecordFilter.zilizoingia: 'Zilizoingia',
    _RecordFilter.wiki: 'Wiki hii',
    _RecordFilter.mwezi: 'Mwezi huu',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        children: [
          for (final entry in _labels.entries) ...[
            NeumorphicBox(
              onTap: () => onChange(entry.key),
              color: value == entry.key ? scheme.primary : null,
              borderRadius: 100,
              depth: value == entry.key ? 4 : 2,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
              child: Text(
                entry.value,
                style: TextStyle(
                  color: value == entry.key
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 7-day trend
// ---------------------------------------------------------------------------

class _WeeklyTrendCard extends StatelessWidget {
  const _WeeklyTrendCard({required this.transactions, required this.currency});

  final List<TransactionModel> transactions;
  final String currency;

  static const _dayLabels = ['Jtt', 'Jnn', 'Jtn', 'Alh', 'Iju', 'Jmo', 'Jpi'];

  /// Expense totals for the last 7 days, oldest first.
  List<({String label, double amount})> _series() {
    final today = DateUtils.dateOnly(DateTime.now());
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      final total = transactions
          .where((t) => !t.isIncome && DateUtils.isSameDay(t.date, day))
          .fold<double>(0, (sum, t) => sum + t.amount);
      return (label: _dayLabels[day.weekday - 1], amount: total);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final data = _series();
    final max = data.fold<double>(0, (m, d) => d.amount > m ? d.amount : m);

    return NeumorphicBox(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mwenendo wa Siku 7',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Matumizi yako wiki iliyopita',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 168,
            child: _TrendLineChart(data: data, max: max, currency: currency),
          ),
        ],
      ),
    );
  }
}

/// Smooth line chart of the last 7 days of spending.
class _TrendLineChart extends StatelessWidget {
  const _TrendLineChart({
    required this.data,
    required this.max,
    required this.currency,
  });

  final List<({String label, double amount})> data;
  final double max;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Headroom so the peak never touches the top edge.
    final maxY = max <= 0 ? 1.0 : max * 1.25;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (data.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        clipData: const FlClipData.all(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 3,
          getDrawingHorizontalLine: (_) => FlLine(
            color: scheme.onSurfaceVariant.withValues(alpha: 0.14),
            strokeWidth: 1,
            dashArray: const [5, 6],
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final i = value.round();
                if (i < 0 || i >= data.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    data[i].label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => scheme.inverseSurface,
            getTooltipItems: (spots) => spots
                .map(
                  (s) => LineTooltipItem(
                    '${data[s.x.round()].label}\n'
                    '${Formatters.currency(s.y, currency)}',
                    TextStyle(
                      color: scheme.onInverseSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < data.length; i++)
                FlSpot(i.toDouble(), data[i].amount),
            ],
            isCurved: true,
            curveSmoothness: 0.32,
            preventCurveOverShooting: true,
            barWidth: 3.5,
            gradient: LinearGradient(
              colors: [
                Color.lerp(scheme.primary, Colors.white, 0.35)!,
                scheme.primary,
              ],
            ),
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                radius: 4,
                color: scheme.surface,
                strokeWidth: 3,
                strokeColor: scheme.primary,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  scheme.primary.withValues(alpha: 0.30),
                  scheme.primary.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Records
// ---------------------------------------------------------------------------

class _EmptyRecords extends StatelessWidget {
  const _EmptyRecords({required this.filtered});

  /// True when records exist but the active filter matched none of them.
  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return NeumorphicBox(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      child: Column(
        children: [
          NeumorphicBox(
            style: NeumorphicStyle.inset,
            shape: BoxShape.circle,
            width: 104,
            height: 104,
            padding: EdgeInsets.zero,
            child: Icon(
              Icons.account_balance_wallet_outlined,
              size: 44,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            filtered ? 'Hakuna Rekodi Hapa' : 'Hakuna Rekodi Bado',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            filtered
                ? 'Hakuna rekodi zinazolingana na kichujio ulichochagua.'
                : 'Anza kufuatilia matumizi yako kwa kuongeza rekodi yako '
                      'ya kwanza sasa hivi',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: NeumorphicButton(
              onPressed: () => context.push(TransactionFormScreen.routePath),
              padding: const EdgeInsets.symmetric(vertical: 16),
              borderRadius: 18,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, size: 20),
                  SizedBox(width: 8),
                  Text('Ongeza Rekodi'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordsList extends StatelessWidget {
  const _RecordsList({
    required this.transactions,
    required this.categories,
    required this.currency,
  });

  final List<TransactionModel> transactions;
  final List<CategoryModel> categories;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final c in categories) c.id: c};

    return NeumorphicBox(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Column(
        children: [
          for (final t in transactions)
            TransactionTile(
              icon: byId[t.categoryId]?.icon ?? 'category',
              iconColor: byId[t.categoryId]?.color,
              title: t.displayTitle,
              subtitle: byId[t.categoryId]?.name ?? 'Bila kundi',
              amount: t.amount,
              isIncome: t.isIncome,
              currencyCode: currency,
              onTap: () => context.push(TransactionDetailScreen.routeFor(t.id)),
            ),
        ],
      ),
    );
  }
}
