import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/summary.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../transactions/screens/transaction_form_screen.dart';
import '../providers/reports_providers.dart';

enum _ReportRange {
  thisMonth('Mwezi huu'),
  lastMonth('Mwezi uliopita'),
  last3Months('Miezi 3 iliyoita'),
  thisYear('Mwaka huu'),
  allTime('Muda wote');

  const _ReportRange(this.label);

  final String label;

  ({DateTime start, DateTime end}) range() {
    switch (this) {
      case thisMonth:
        return DateRanges.thisMonthRange();
      case lastMonth:
        return DateRanges.lastMonthRange();
      case last3Months:
        final now = DateTime.now();
        final start = DateTime(now.year, now.month - 2, 1);
        return (start: start, end: DateRanges.thisMonthRange().end);
      case thisYear:
        return DateRanges.thisYearRange();
      case allTime:
        return (start: DateTime(2000, 1, 1), end: DateRanges.endOfToday());
    }
  }
}

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  static const String routePath = '/reports';

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  _ReportRange _range = _ReportRange.thisMonth;

  @override
  Widget build(BuildContext context) {
    final range = _range.range();
    final reportAsync = ref.watch(reportDataProvider(range));
    final currency = ref.watch(settingsProvider).currencyCode;
    final scheme = Theme.of(context).colorScheme;

    return AppPage(
      appBar: AppBar(
        title: const Text('Ripoti'),
        actions: [
          IconButton(
            tooltip: 'Ongeza muamala',
            icon: const Icon(Icons.add_chart),
            onPressed: () => context.push(TransactionFormScreen.routeFor()),
          ),
        ],
      ),
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 32),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                for (final r in _ReportRange.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(r.label),
                      selected: _range == r,
                      onSelected: (_) => setState(() => _range = r),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          reportAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => AppCard(child: Text('$e')),
            data: (report) {
              final hasData =
                  report.summary.income > 0 || report.summary.expense > 0;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SummaryRow(summary: report.summary, currency: currency),
                  const SizedBox(height: 16),
                  _TrendCard(months: report.months, currency: currency),
                  const SizedBox(height: 24),
                  if (hasData) ...[
                    _CategoryBreakdownCard(
                      totals: report.categoryTotals,
                      currency: currency,
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (!hasData)
                    AppCard(
                      child: EmptyState(
                        icon: Icons.insights_outlined,
                        title: 'Hakuna shughuli kipindi hiki',
                        subtitle: 'Ongeza muamala kuona ripoti yako.',
                        actionLabel: 'Ongeza matumizi',
                        onAction: () =>
                            context.push(TransactionFormScreen.routeFor()),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Matumizi Leo',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.summary, required this.currency});

  final PeriodSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final net = summary.net;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          _Item(
            label: 'Mapato',
            amount: summary.income,
            currency: currency,
            color: scheme.primary,
          ),
          Container(
            width: 1,
            height: 44,
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
          _Item(
            label: 'Matumizi',
            amount: summary.expense,
            currency: currency,
            color: scheme.error,
          ),
          Container(
            width: 1,
            height: 44,
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
          _Item(
            label: 'Neti',
            amount: net,
            currency: currency,
            color: net >= 0 ? scheme.primary : scheme.error,
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.amount,
    required this.currency,
    required this.color,
  });

  final String label;
  final double amount;
  final String currency;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 6),
          AmountText(
            amount,
            currencyCode: currency,
            color: color,
            compact: true,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.months, required this.currency});

  final List<MonthTotals> months;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxValue = months.fold<double>(
      0,
      (m, p) => p.total > m ? p.total : m,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mapato vs Matumizi',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _LegendDot(color: scheme.primary, label: 'Mapato'),
              const SizedBox(width: 14),
              _LegendDot(color: scheme.error, label: 'Matumizi'),
            ],
          ),
          const SizedBox(height: 20),
          if (maxValue == 0)
            SizedBox(
              height: 160,
              child: Center(
                child: Text(
                  'Hakuna taarifa kipindi hiki',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  maxY: (maxValue * 1.2).clamp(10, double.infinity),
                  alignment: BarChartAlignment.spaceAround,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => scheme.inverseSurface,
                      tooltipBorder: BorderSide(color: scheme.inverseSurface),
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final month = months[group.x];
                        final label = rodIndex == 0 ? 'Mapato' : 'Matumizi';
                        final value = rodIndex == 0
                            ? month.income
                            : month.expense;
                        return BarTooltipItem(
                          '$label\n${Formatters.currency(value, currency)}',
                          TextStyle(
                            color: scheme.onInverseSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= months.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              months[index].label,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    for (var i = 0; i < months.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: months[i].income,
                            width: 9,
                            borderRadius: BorderRadius.circular(4),
                            color: scheme.primary,
                          ),
                          BarChartRodData(
                            toY: months[i].expense,
                            width: 9,
                            borderRadius: BorderRadius.circular(4),
                            color: scheme.error,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  const _CategoryBreakdownCard({required this.totals, required this.currency});

  final List<CategoryTotal> totals;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final expenseTotals = totals.where((t) => t.amount < 0).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Matumizi kwa Aina',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Pesa yako ilikwenda wapi',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: expenseTotals.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      'Hakuna matumizi kipindi hiki',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : _PieChartWithLegend(totals: expenseTotals, currency: currency),
        ),
      ],
    );
  }
}

class _PieChartWithLegend extends StatelessWidget {
  const _PieChartWithLegend({required this.totals, required this.currency});

  final List<CategoryTotal> totals;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final totalExpense = totals.fold<double>(
      0,
      (sum, t) => sum + t.amount.abs(),
    );
    final top = totals.take(6).toList();

    return Row(
      children: [
        SizedBox(
          width: 150,
          height: 150,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 44,
              sections: [
                for (var i = 0; i < top.length; i++)
                  PieChartSectionData(
                    value: top[i].amount.abs(),
                    color: ColorUtils.fromHex(top[i].color),
                    radius: 28,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            children: [
              for (final t in top)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      CategoryIcon(
                        icon: ColorUtils.iconFromName(t.icon),
                        color: t.color,
                        size: 30,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          t.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${totalExpense == 0 ? 0 : (t.amount.abs() / totalExpense * 100).round()}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
