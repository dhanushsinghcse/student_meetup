import 'package:flutter/material.dart';
import 'screens/discover_screen.dart';
import 'screens/meetings_screen.dart';
import 'screens/profile_screen.dart';

void main() => runApp(const MeetMatesApp());

class MeetMatesApp extends StatelessWidget {
  const MeetMatesApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'MeetMates',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
        home: const Shell(),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  final _pages = const [DiscoverScreen(), MeetingsScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('MeetMates 🤝')),
        body: _pages[_i],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _i,
          onDestinationSelected: (v) => setState(() => _i = v),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.favorite_outline), label: 'Matches'),
            NavigationDestination(icon: Icon(Icons.event), label: 'Meetings'),
            NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
        ),
      );
}
