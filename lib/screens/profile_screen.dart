import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.I;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
        TextFormField(
          initialValue: s.me.name == 'You' ? '' : s.me.name,
          decoration: const InputDecoration(labelText: 'Your name', border: OutlineInputBorder()),
          onChanged: (v) => s.me.name = v.isEmpty ? 'You' : v,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: s.me.university,
          decoration: const InputDecoration(labelText: 'University / College', border: OutlineInputBorder()),
          onChanged: (v) => s.me.university = v,
        ),
        const SizedBox(height: 20),
        Text('Interested topics', style: Theme.of(context).textTheme.titleMedium),
        Wrap(spacing: 8, children: [
          for (final t in allInterests)
            FilterChip(label: Text(t), selected: s.me.interests.contains(t), onSelected: (_) => s.toggleInterest(t)),
        ]),
        const SizedBox(height: 20),
        Text('Fun categories 🎉', style: Theme.of(context).textTheme.titleMedium),
        Wrap(spacing: 8, children: [
          for (final t in allFunCategories)
            FilterChip(label: Text(t), selected: s.me.funCategories.contains(t), onSelected: (_) => s.toggleFun(t)),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Text('My free time (weekly)', style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          FilledButton.tonalIcon(
              onPressed: () => _addSlot(context), icon: const Icon(Icons.add), label: const Text('Add slot')),
        ]),
        if (s.me.slots.isEmpty) const Padding(padding: EdgeInsets.all(8), child: Text('No free time added yet.')),
        for (final slot in s.me.slots)
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(slot.label),
            trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => s.removeSlot(slot)),
          ),
      ]),
    );
  }

  Future<void> _addSlot(BuildContext context) async {
    int day = 1, start = 17, end = 19;
    final slot = await showDialog<Slot>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add free time'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<int>(
              value: day,
              decoration: const InputDecoration(labelText: 'Day'),
              items: [for (var i = 1; i <= 7; i++) DropdownMenuItem(value: i, child: Text(dayNames[i - 1]))],
              onChanged: (v) => setS(() => day = v!),
            ),
            DropdownButtonFormField<int>(
              value: start,
              decoration: const InputDecoration(labelText: 'From'),
              items: [for (var h = 6; h <= 22; h++) DropdownMenuItem(value: h, child: Text(hourLabel(h)))],
              onChanged: (v) => setS(() {
                start = v!;
                if (end <= start) end = start + 1;
              }),
            ),
            DropdownButtonFormField<int>(
              value: end,
              decoration: const InputDecoration(labelText: 'To'),
              items: [for (var h = start + 1; h <= 23; h++) DropdownMenuItem(value: h, child: Text(hourLabel(h)))],
              onChanged: (v) => setS(() => end = v!),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, Slot(day, start, end)), child: const Text('Add')),
          ],
        ),
      ),
    );
    if (slot != null) AppState.I.addSlot(slot);
  }
}
