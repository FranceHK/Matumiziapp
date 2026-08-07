import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../budgets/screens/budgets_screen.dart';
import '../../onboarding/providers/onboarding_providers.dart';
import '../../reports/screens/reports_screen.dart';
import '../../transactions/models/category_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../../transactions/screens/transaction_detail_screen.dart';
import '../../transactions/screens/transaction_form_screen.dart';
import '../../wallets/providers/wallet_providers.dart';
import '../../wallets/screens/wallets_screen.dart';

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
    final totalBalance = ref.watch(totalBalanceProvider).value;
    final transactions = ref.watch(transactionsProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final profile = ref.watch(userProfileProvider).value;
    final filter = _filter;

    final filtered = _applyFilter(transactions, filter);

    return AppPage(
      children: [
        const SizedBox(height: 8),
        _GreetingHeader(name: profile?.firstName ?? ''),
        const SizedBox(height: 20),
        _BalanceCard(balance: totalBalance ?? 0, currency: currency),
        const SizedBox(height: 18),
        const _ActionRow(),
        const SizedBox(height: 24),
        Text(
          'Vitendo vya Haraka',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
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
        NeumorphicBox(
          onTap: () => context.push('/search'),
          shape: BoxShape.circle,
          width: 48,
          height: 48,
          padding: EdgeInsets.zero,
          depth: 4,
          child: Icon(
            Icons.search_rounded,
            color: scheme.onSurfaceVariant,
            size: 24,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Balance
// ---------------------------------------------------------------------------

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance, required this.currency});

  final double balance;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return NeumorphicBox(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SALIO LA MKOBA WA PESA',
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
              Formatters.currency(balance, currency),
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            Formatters.swahiliMonthYear(DateTime.now()),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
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
                  Text('Weka Pesa'),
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
// Quick actions
// ---------------------------------------------------------------------------

class _ActionRow extends StatelessWidget {
  const _ActionRow();

  @override
  Widget build(BuildContext context) {
    return NeumorphicBox(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ActionButton(
            icon: Icons.trending_down_rounded,
            label: 'Matumizi',
            onTap: () => context.push(TransactionFormScreen.routePath),
          ),
          _ActionButton(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Akaunti',
            onTap: () => context.push(WalletsScreen.routePath),
          ),
          _ActionButton(
            icon: Icons.track_changes_rounded,
            label: 'Bajeti',
            onTap: () => context.push(BudgetsScreen.routePath),
          ),
          _ActionButton(
            icon: Icons.insert_chart_outlined_rounded,
            label: 'Ripoti',
            onTap: () => context.push(ReportsScreen.routePath),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NeumorphicBox(
          onTap: onTap,
          shape: BoxShape.circle,
          width: 60,
          height: 60,
          padding: EdgeInsets.zero,
          depth: 5,
          child: Icon(icon, color: scheme.primary, size: 26),
        ),
        const SizedBox(height: 8),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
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
