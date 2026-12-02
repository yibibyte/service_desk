import 'package:flutter/material.dart';
import '../api.dart';
import '../widgets/async_view.dart';

class MaintenanceTab extends StatefulWidget {
  const MaintenanceTab({super.key});

  @override
  State<MaintenanceTab> createState() => _MaintenanceTabState();
}

class _MaintenanceTabState extends State<MaintenanceTab> {
  late Future<List<dynamic>> _future = Api.maintenance();

  void _reload() => setState(() => _future = Api.maintenance());

  Future<void> _complete(int id) async {
    try {
      await Api.completeMaintenance(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ТО отмечено выполненным')),
      );
      _reload();
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<dynamic>>(
      future: _future,
      onRetry: _reload,
      builder: (items) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 24, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Всего записей: ${items.length}',
                    style: Theme.of(context).textTheme.bodyMedium),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Обновить график ТО',
                  onPressed: _reload,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final m = items[i];
                final done = m['performed'] == true;
                return ListTile(
                  leading: Icon(
                    done ? Icons.check_circle : Icons.schedule,
                    color: done ? Colors.green : Colors.orange,
                  ),
                  title: Text(m['description'] ?? ''),
                  subtitle: Text(
                      'Оборудование ID: ${m['equipment_id']} · ${m['planned_date'] ?? ''}'),
                  trailing: done
                      ? const Chip(label: Text('Выполнено'))
                      : FilledButton.tonal(
                          onPressed: () => _complete(m['id']),
                          child: const Text('Выполнить'),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
