import 'package:flutter/material.dart';
import '../api.dart';
import '../widgets/async_view.dart';

const _eqStatuses = ['в работе', 'в ремонте', 'в простое', 'выведено из эксплуатации'];

class EquipmentTab extends StatefulWidget {
  const EquipmentTab({super.key});

  @override
  State<EquipmentTab> createState() => _EquipmentTabState();
}

class _EquipmentTabState extends State<EquipmentTab> {
  String? _status;
  late Future<List<dynamic>> _future = Api.equipment();

  void _reload() => setState(() => _future = Api.equipment());

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  value: _status,
                  decoration: const InputDecoration(
                    labelText: 'Статус',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Все')),
                    ..._eqStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))),
                  ],
                  onChanged: (v) => setState(() => _status = v),
                ),
              ),
              IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
            ],
          ),
        ),
        Expanded(
          child: AsyncView<List<dynamic>>(
            future: _future,
            onRetry: _reload,
            builder: (allItems) {
              // Фильтруем список по выбранному статусу
              final items = _status == null
                  ? allItems
                  : allItems.where((e) => e['status'] == _status).toList();

              if (items.isEmpty) {
                return const Center(child: Text('Оборудование с таким статусом не найдено'));
              }

              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final e = items[i];
                  return ListTile(
                    leading: const Icon(Icons.precision_manufacturing),
                    title: Text(e['name'] ?? ''),
                    subtitle: Text('${e['inventory_number']} · ${e['location'] ?? ''}'),
                    trailing: Chip(label: Text(e['status'] ?? '')),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
