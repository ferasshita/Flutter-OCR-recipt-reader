import 'package:fl_chart/fl_chart.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers.dart';
import '../../../core/utils/money.dart';
import '../../../features/transactions/domain/expense_category.dart';
import '../../../generated/l10n/app_localizations.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  Map<String, dynamic>? _report;
  String? _reportError;
  bool _refreshing = false;

  String get _monthKey {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadCachedReport());
  }

  Future<void> _loadCachedReport() async {
    try {
      final report = await ref
          .read(expenseRepositoryProvider)
          .cachedCoachReport(_monthKey);
      if (mounted) setState(() => _report = report);
    } on Object {
      if (mounted) setState(() => _reportError = AppLocalizations.of(context).error);
    }
  }

  Future<void> _refreshCoach() async {
    setState(() {
      _refreshing = true;
      _reportError = null;
    });
    final month = DateTime.now();
    try {
      final currency = await ref.read(currentCurrencyProvider.future);
      final aggregates = await ref
          .read(expenseRepositoryProvider)
          .coachAggregates(month, currency: currency);
      final report = await ref.read(aiCoachServiceProvider).generate(
        aggregates: aggregates,
        language: Localizations.localeOf(context).languageCode,
      );
      await ref
          .read(expenseRepositoryProvider)
          .cacheCoachReport(_monthKey, report);
      if (mounted) setState(() => _report = report);
    } on Object {
      if (mounted) setState(() => _reportError = AppLocalizations.of(context).aiUnavailable);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(currentCurrencyProvider).value ?? 'LYD';
    final locale = Localizations.localeOf(context).toString();
    final data = ref.watch(insightsDataProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.insights)),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.error)),
        data: (insights) => ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            _ChartCard(
              title: l10n.categorySpending,
              child: insights.categories.isEmpty
                  ? Text(l10n.insightPlaceholder)
                  : SizedBox(
                      height: 220,
                      child: Row(
                        children: [
                          Expanded(
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 42,
                                sections: [
                                  for (final entry in insights.categories.entries)
                                    PieChartSectionData(
                                      value: entry.value.toDouble(),
                                      title: '',
                                      color: _categoryColor(entry.key),
                                      radius: 54,
                                    ),
                                ],
                              ),
                              duration: const Duration(milliseconds: 250),
                            ),
                          ),
                          Expanded(
                            child: ListView(
                              children: [
                                for (final entry in insights.categories.entries)
                                  _LegendRow(
                                    color: _categoryColor(entry.key),
                                    label: _categoryLabel(l10n, entry.key),
                                    amount: formatMinorUnits(
                                      entry.value,
                                      currency,
                                      locale: locale,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            _ChartCard(
              title: l10n.lastSixMonths,
              child: SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    barGroups: [
                      for (var index = 0; index < insights.months.length; index++)
                        BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: insights.months[index].total.toDouble(),
                              color: Theme.of(context).colorScheme.primary,
                              width: 16,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ],
                        ),
                    ],
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= insights.months.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                DateFormat.MMM(locale).format(
                                  insights.months[index].month,
                                ),
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    gridData: const FlGridData(show: true, drawVerticalLine: false),
                    borderData: FlBorderData(show: false),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _ChartCard(
              title: l10n.dailySpending,
              child: SizedBox(
                height: 190,
                child: LineChart(
                  LineChartData(
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          for (
                          var day = 1;
                          day <= DateTime(
                            DateTime.now().year,
                            DateTime.now().month + 1,
                            0,
                          ).day;
                          day++
                          )
                            FlSpot(
                              day.toDouble(),
                              double.parse(
                                minorUnitsToInput(insights.daily[day] ?? 0, currency),
                              ),
                            ),
                        ],
                        isCurved: false,
                        color: Theme.of(context).colorScheme.primary,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.12),
                        ),
                      ),
                    ],
                    titlesData: const FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: true, drawVerticalLine: false),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _CoachCard(
              report: _report,
              error: _reportError,
              refreshing: _refreshing,
              onRefresh: _refreshCoach,
            ),
          ],
        ),
      ),
    );
  }

  String _categoryLabel(AppLocalizations l10n, ExpenseCategory category) =>
      switch (category) {
        ExpenseCategory.food => l10n.food,
        ExpenseCategory.transport => l10n.transport,
        ExpenseCategory.groceries => l10n.groceries,
        ExpenseCategory.bills => l10n.bills,
        ExpenseCategory.health => l10n.health,
        ExpenseCategory.education => l10n.education,
        ExpenseCategory.shopping => l10n.shopping,
        ExpenseCategory.entertainment => l10n.entertainment,
        ExpenseCategory.other => l10n.other,
      };

  Color _categoryColor(ExpenseCategory category) {
    const colors = [
      Color(0xFFE97654),
      Color(0xFF4285A4),
      Color(0xFF66A182),
      Color(0xFF8C76B5),
      Color(0xFFE36B83),
      Color(0xFFCA9D3F),
      Color(0xFF917C6F),
      Color(0xFF748BC2),
      Color(0xFF78909C),
    ];
    return colors[category.index];
  }
}

final insightsDataProvider = FutureProvider<InsightsData>((ref) async {
  ref.watch(transactionsProvider);
  final repository = ref.watch(expenseRepositoryProvider);
  final currency = await ref.watch(currentCurrencyProvider.future);
  final now = DateTime.now();
  final categories = await repository.totalsByCategory(
    now,
    currency: currency,
  );
  final daily = await repository.dailyTotals(now, currency: currency);
  final months = <MonthTotal>[];
  for (var offset = 5; offset >= 0; offset--) {
    final month = DateTime(now.year, now.month - offset);
    months.add(
      MonthTotal(
        month,
        await repository.monthlyTotal(month, currency: currency),
      ),
    );
  }
  return InsightsData(categories: categories, daily: daily, months: months);
});

class InsightsData {
  const InsightsData({
    required this.categories,
    required this.daily,
    required this.months,
  });
  final Map<ExpenseCategory, int> categories;
  final Map<int, int> daily;
  final List<MonthTotal> months;
}

class MonthTotal {
  const MonthTotal(this.month, this.total);
  final DateTime month;
  final int total;
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          child,
        ],
      ),
    ),
  );
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.amount,
  });
  final Color color;
  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        CircleAvatar(radius: 5, backgroundColor: color),
        const SizedBox(width: 8),
        Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
        Text(amount, style: Theme.of(context).textTheme.labelSmall),
      ],
    ),
  );
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({
    required this.report,
    required this.error,
    required this.refreshing,
    required this.onRefresh,
  });

  final Map<String, dynamic>? report;
  final String? error;
  final bool refreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.coach,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: refreshing ? null : onRefresh,
                  tooltip: l10n.refreshReport,
                  icon: refreshing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                ),
              ],
            ),
            Text(l10n.coachDisclaimer),
            if (error case final message?) ...[
              const SizedBox(height: 8),
              Text(
                message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 12),
            if (report == null)
              Text(l10n.insightPlaceholder)
            else ...[
              Text(
                report!['summary'] as String,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),
              for (final insight in report!['insights'] as List)
                _CoachBullet(text: insight as String),
              const Divider(height: 24),
              for (final tip in report!['tips'] as List)
                _CoachBullet(text: tip as String, icon: Icons.lightbulb_outline),
              const SizedBox(height: 8),
              Text(
                '${l10n.savingOpportunity}: ${report!['savingOpportunity']}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CoachBullet extends StatelessWidget {
  const _CoachBullet({
    required this.text,
    this.icon = Icons.circle,
  });
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
