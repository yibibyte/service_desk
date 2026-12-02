import 'package:flutter/material.dart';
import '../api.dart';
import '../widgets/async_view.dart';

const _priorities = ['низкий', 'средний', 'высокий', 'критический'];

class RequestsTab extends StatefulWidget {
  const RequestsTab({super.key});

  @override
  State<RequestsTab> createState() => _RequestsTabState();
}

class _RequestsTabState extends State<RequestsTab> {
  late Future<List<dynamic>> _future = Api.requests();

  void _reload() => setState(() => _future = Api.requests());

  Future<void> _createDialog() async {
    final eqList = await Api.equipment();
    if (!mounted) return;

    int? eqId = eqList.isNotEmpty ? eqList.first['id'] : null;
    String prio = 'средний';
    final desc = TextEditingController();
    var start = DateTime.now();
    var end = start.add(const Duration(days: 1));
    String fmt(DateTime d) => d.toIso8601String().split('T').first;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Новая заявка'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  value: eqId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Оборудование'),
                  items: eqList
                      .map((e) => DropdownMenuItem<int>(
                            value: e['id'],
                            child: Text('${e['inventory_number']} — ${e['name']}'),
                          ))
                      .toList(),
                  onChanged: (v) => setS(() => eqId = v),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: desc,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Описание',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: prio,
                  decoration: const InputDecoration(labelText: 'Приоритет'),
                  items: _priorities
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) => setS(() => prio = v!),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Начало: ${fmt(start)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final p = await showDatePicker(
                      context: ctx,
                      initialDate: start,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (p != null) setS(() => start = p);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Окончание: ${fmt(end)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final p = await showDatePicker(
                      context: ctx,
                      initialDate: end,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (p != null) setS(() => end = p);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
            FilledButton(
              onPressed: () async {
                if (eqId == null || desc.text.trim().isEmpty) return;
                await Api.createRequest({
                  'equipment_id': eqId,
                  'description': desc.text.trim(),
                  'priority': prio,
                  'planned_start': fmt(start),
                  'planned_end': fmt(end),
                });
                if (mounted) {
                  Navigator.pop(ctx);
                  _reload();
                }
              },
              child: const Text('Создать'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AsyncView<List<dynamic>>(
        future: _future,
        onRetry: _reload,
        builder: (items) => ListView.builder(
          padding: const EdgeInsets.only(bottom: 72),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final r = items[i];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ListTile(
                title: Text('${r['request_number'] ?? ''} · ${r['description'] ?? ''}'),
                subtitle: Text('Приоритет: ${r['priority']} · ${r['planned_start'] ?? ''}'),
                trailing: Chip(label: Text(r['status'] ?? '')),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createDialog,
        icon: const Icon(Icons.add),
        label: const Text('Новая заявка'),
      ),
    );
  }
}
