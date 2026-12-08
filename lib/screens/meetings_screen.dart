import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../app_state.dart';

class MeetingsScreen extends StatelessWidget {
  const MeetingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.I;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        if (s.meetings.isEmpty) {
          return const Center(child: Text('No meetings yet.\nGo to Matches and schedule one!', textAlign: TextAlign.center));
        }
        return ListView(padding: const EdgeInsets.all(12), children: [
          for (final m in s.meetings)
            Card(
              child: ListTile(
                leading: const Icon(Icons.video_call, size: 32),
                title: Text('${m.topic} with ${m.other.name}'),
                subtitle: Text('${DateFormat('EEE, d MMM - h:mm a').format(m.when)}\n'
                    'Fun: ${m.funCategory} - ${m.other.university}\n${m.link}'),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'copy') {
                      Clipboard.setData(ClipboardData(text: m.link));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link copied')));
                    } else {
                      s.cancel(m);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'copy', child: Text('Copy meet link')),
                    PopupMenuItem(value: 'cancel', child: Text('Cancel')),
                  ],
                ),
              ),
            ),
        ]);
      },
    );
  }
}
