import 'package:flutter/material.dart';
import '../api.dart';
import '../widgets/async_view.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  late Future<Map<String, dynamic>> _future = Api.summary();

  void _reload({bool notify = false}) {
    setState(() {
      _future = Api.summary();
    });
    if (notify && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Сводка обновлена'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AsyncView<Map<String, dynamic>>(
      future: _future,
      onRetry: () => _reload(notify: true),
      builder: (s) {
        final byStatus = (s['requests_by_status'] as Map?) ?? {};
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 24, 16),
          children: [
            Row(
              children: [
                _StatCard('Оборудования всего', '${s['total_equipment'] ?? 0}', Icons.inventory_2, Colors.blue),
                _StatCard('В ремонте', '${s['equipment_in_repair'] ?? 0}', Icons.handyman, Colors.orange),
                _StatCard('Ожидают ТО', '${s['pending_maintenance'] ?? 0}', Icons.event_repeat, Colors.purple),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Заявки по статусам', style: Theme.of(context).textTheme.titleMedium),
                IconButton.filledTonal(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Обновить сводку',
                  onPressed: () => _reload(notify: true),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...byStatus.entries.map(
              (e) => Card(
                child: ListTile(
                  title: Text('${e.key}'),
                  trailing: CircleAvatar(child: Text('${e.value}')),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String val;
  final IconData icon;
  final Color color;

  const _StatCard(this.title, this.val, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              Text(val, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
