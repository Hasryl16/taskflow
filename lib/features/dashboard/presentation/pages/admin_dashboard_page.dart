import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  String _period = 'week';
  List<BarChartGroupData> _bars = [];
  int _total = 0, _success = 0, _failed = 0, _pending = 0;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final client = Supabase.instance.client;
      final now = DateTime.now();
      final start = switch (_period) {
        'week' => now.subtract(const Duration(days: 7)),
        'month' => DateTime(now.year, now.month - 1, now.day),
        'year' => DateTime(now.year - 1, now.month, now.day),
        _ => DateTime(now.year, now.month, now.day),
      };

      final data = await client.rpc('get_completion_stats', params: {
        'p_start': start.toIso8601String().split('T')[0],
        'p_end': now.toIso8601String().split('T')[0],
        'p_bucket': _period == 'year' ? 'month' : 'day',
      });

      int s = 0, f = 0;
      final List<BarChartGroupData> bars = [];
      for (int i = 0; i < (data as List).length; i++) {
        final row = data[i];
        final sc = (row['success_count'] as int? ?? 0);
        final fc = (row['failed_count'] as int? ?? 0);
        s += sc;
        f += fc;
        bars.add(BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(toY: sc.toDouble(), color: Colors.green, width: 12),
            BarChartRodData(toY: fc.toDouble(), color: Colors.red, width: 12),
          ],
        ));
      }

      // Count pending tasks
      final tasks = await client
          .from('tasks')
          .select('status')
          .eq('is_deleted', false);
      int p = 0;
      for (final t in tasks as List) {
        if (t['status'] == 'pending') p++;
      }

      setState(() {
        _bars = bars;
        _success = s;
        _failed = f;
        _pending = p;
        _total = s + f + p;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final p in ['today', 'week', 'month', 'year'])
                ChoiceChip(
                  label: Text(p),
                  selected: _period == p,
                  onSelected: (_) {
                    setState(() => _period = p);
                    _load();
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Stat('Total', _total, Colors.blue),
              _Stat('Success', _success, Colors.green),
              _Stat('Failed', _failed, Colors.red),
              _Stat('Pending', _pending, Colors.orange),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _bars.isEmpty
                    ? const Center(child: Text('No data for this period'))
                    : BarChart(
                        BarChartData(
                          barGroups: _bars,
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: true),
                          titlesData: const FlTitlesData(show: false),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _Stat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text(
                  '$value',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(label, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      );
}
