import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.I;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final list = s.matches();
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: list.length,
          itemBuilder: (_, i) => _MatchCard(m: list[i]),
        );
      },
    );
  }
}

class _MatchCard extends StatelessWidget {
  final MatchResult m;
  const _MatchCard({required this.m});

  @override
  Widget build(BuildContext context) {
    final st = m.student;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(child: Text(st.name[0])),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(st.name, style: Theme.of(context).textTheme.titleMedium),
                Text('${st.university} - ${st.course}', style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            Chip(label: Text('${m.score}% match')),
          ]),
          const SizedBox(height: 8),
          if (m.sharedInterests.isNotEmpty)
            Wrap(spacing: 6, children: [
              const Text('Topics:'),
              for (final t in m.sharedInterests) Chip(label: Text(t), visualDensity: VisualDensity.compact),
            ]),
          if (m.sharedFun.isNotEmpty)
            Wrap(spacing: 6, children: [
              const Text('Fun:'),
              for (final t in m.sharedFun)
                Chip(
                    label: Text(t),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Theme.of(context).colorScheme.tertiaryContainer),
            ]),
          const SizedBox(height: 6),
          Text(m.commonSlots.isEmpty ? 'No common free time yet' : 'Common time: ${m.commonSlots.map((e) => e.label).join(', ')}',
              style: TextStyle(color: m.commonSlots.isEmpty ? Colors.red : Colors.green[700])),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: m.commonSlots.isEmpty ? null : () => _schedule(context),
              icon: const Icon(Icons.event_available),
              label: const Text('Schedule meet'),
            ),
          ),
        ]),
      ),
    );
  }

  void _schedule(BuildContext context) {
    final topics = <String>{...m.sharedInterests, ...m.student.interests}.toList();
    final funs = <String>{...m.sharedFun, ...m.student.funCategories}.toList();
    String topic = m.sharedInterests.isNotEmpty ? m.sharedInterests.first : topics.first;
    String fun = funs.isNotEmpty ? (m.sharedFun.isNotEmpty ? m.sharedFun.first : funs.first) : 'Chat';
    if (funs.isEmpty) funs.add('Chat');
    Slot slot = m.commonSlots.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Meet ${m.student.name}', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: topic,
              decoration: const InputDecoration(labelText: 'Topic to discuss'),
              items: [for (final t in topics) DropdownMenuItem(value: t, child: Text(t))],
              onChanged: (v) => setS(() => topic = v!),
            ),
            DropdownButtonFormField<String>(
              value: fun,
              decoration: const InputDecoration(labelText: 'Fun category'),
              items: [for (final t in funs) DropdownMenuItem(value: t, child: Text(t))],
              onChanged: (v) => setS(() => fun = v!),
            ),
            DropdownButtonFormField<Slot>(
              value: slot,
              decoration: const InputDecoration(labelText: 'Time'),
              items: [for (final t in m.commonSlots) DropdownMenuItem(value: t, child: Text(t.label))],
              onChanged: (v) => setS(() => slot = v!),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  AppState.I.schedule(m, topic, fun, slot);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Meeting scheduled! See Meetings tab.')));
                },
                child: const Text('Confirm'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
