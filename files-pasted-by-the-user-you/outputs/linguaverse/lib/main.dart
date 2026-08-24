import 'package:flutter/material.dart';
import 'data/content.dart';
import 'models/learning_item.dart';
import 'services/app_state.dart';

void main() => runApp(const App());

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final s = AppState();
  @override
  void initState() {
    super.initState();
    s.load();
  }

  @override
  Widget build(BuildContext c) => AnimatedBuilder(
      animation: s,
      builder: (_, __) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'LinguaVerse',
          theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
          darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              colorSchemeSeed: Colors.indigo),
          themeMode: s.dark ? ThemeMode.dark : ThemeMode.light,
          home: s.ready
              ? Shell(s)
              : const Scaffold(
                  body: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.language, size: 80),
                  Text('LinguaVerse',
                      style:
                          TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  Text('Learn. Practice. Connect.'),
                  Text('Created by Eman Jamil')
                ])))));
}

class Shell extends StatefulWidget {
  const Shell(this.s, {super.key});
  final AppState s;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int t = 0;
  @override
  Widget build(BuildContext c) {
    final p = [
      Home(widget.s),
      Learn(widget.s),
      Quiz(widget.s),
      Progress(widget.s),
      Profile(widget.s)
    ];
    return Scaffold(
        body: SafeArea(child: p[t]),
        bottomNavigationBar: NavigationBar(
            selectedIndex: t,
            onDestinationSelected: (x) => setState(() => t = x),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
              NavigationDestination(
                  icon: Icon(Icons.menu_book), label: 'Learn'),
              NavigationDestination(icon: Icon(Icons.quiz), label: 'Quiz'),
              NavigationDestination(
                  icon: Icon(Icons.insights), label: 'Progress'),
              NavigationDestination(icon: Icon(Icons.person), label: 'Profile')
            ]));
  }
}

class Home extends StatelessWidget {
  const Home(this.s, {super.key});
  final AppState s;
  @override
  Widget build(BuildContext c) {
    final x = itemsFor(s.language);
    final n = x.where((e) => s.learned.contains(e.id)).length;
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('LinguaVerse',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      const Text('Hello, Learner!',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      const Text('Ready to learn something new today?'),
      Card(
          child: ListTile(
              leading: const Icon(Icons.language),
              title: Text('Learning ${s.language}'),
              subtitle:
                  Text('${languages[s.language]} • $n / ${x.length} words'))),
      Card(
          child: ListTile(
              leading: const Icon(Icons.play_circle),
              title: const Text("Today's Lesson"),
              subtitle: const Text('10 useful words'),
              onTap: () => Navigator.push(
                  c,
                  MaterialPageRoute(
                      builder: (_) => Cards(s, x.take(10).toList()))))),
      Card(
          child: ListTile(
              leading: const Icon(Icons.local_fire_department),
              title: const Text('Current Streak'),
              trailing: Text('${s.completedDaily.length} days'))),
      const Text('Created by Eman Jamil')
    ]);
  }
}

class Learn extends StatefulWidget {
  const Learn(this.s, {super.key});
  final AppState s;
  @override
  State<Learn> createState() => _LearnState();
}

class _LearnState extends State<Learn> {
  String q = '';
  @override
  Widget build(BuildContext c) {
    final l = itemsFor(widget.s.language)
        .where((x) =>
            x.word.toLowerCase().contains(q.toLowerCase()) ||
            x.translation.toLowerCase().contains(q.toLowerCase()))
        .toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Learn ${widget.s.language}',
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      TextField(
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search words and phrases'),
          onChanged: (v) => setState(() => q = v)),
      ...l.map((x) => Card(
          child: ListTile(
              title: Text(x.word),
              subtitle: Text('${x.translation} • ${x.pronunciation}'),
              onTap: () => Navigator.push(
                  c, MaterialPageRoute(builder: (_) => Cards(widget.s, [x]))))))
    ]);
  }
}

class Cards extends StatefulWidget {
  const Cards(this.s, this.a, {super.key});
  final AppState s;
  final List<LearningItem> a;
  @override
  State<Cards> createState() => _CardsState();
}

class _CardsState extends State<Cards> {
  int i = 0;
  bool show = false;
  @override
  Widget build(BuildContext c) {
    final x = widget.a[i];
    return Scaffold(
        appBar: AppBar(title: Text('Card ${i + 1} of ${widget.a.length}')),
        body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              LinearProgressIndicator(value: (i + 1) / widget.a.length),
              const SizedBox(height: 35),
              Card(
                  child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(children: [
                        Text(x.category),
                        Text(x.word,
                            style: const TextStyle(
                                fontSize: 30, fontWeight: FontWeight.bold)),
                        if (show) ...[
                          Text(x.translation,
                              style: const TextStyle(fontSize: 22)),
                          Text('Pronunciation: ${x.pronunciation}'),
                          Text(x.example, textAlign: TextAlign.center)
                        ]
                      ]))),
              if (!show)
                FilledButton(
                    onPressed: () => setState(() => show = true),
                    child: const Text('Show Answer'))
              else
                Row(children: [
                  Expanded(
                      child: OutlinedButton(
                          onPressed: () async => widget.s.mark(x.id, false),
                          child: const Text('Need Practice'))),
                  Expanded(
                      child: FilledButton(
                          onPressed: () async => widget.s.mark(x.id, true),
                          child: const Text('I Know This')))
                ]),
              const Spacer(),
              FilledButton(
                  onPressed: () async {
                    if (i + 1 == widget.a.length) {
                      await widget.s.daily(
                          DateTime.now().toIso8601String().substring(0, 10));
                      if (c.mounted) Navigator.pop(c);
                    } else {
                      setState(() {
                        i++;
                        show = false;
                      });
                    }
                  },
                  child:
                      Text(i + 1 == widget.a.length ? 'Finish Lesson' : 'Next'))
            ])));
  }
}

class Quiz extends StatelessWidget {
  const Quiz(this.s, {super.key});
  final AppState s;
  @override
  Widget build(BuildContext c) => Center(
      child: FilledButton.icon(
          onPressed: () => Navigator.push(
              c,
              MaterialPageRoute(
                  builder: (_) =>
                      Cards(s, itemsFor(s.language).take(10).toList()))),
          icon: const Icon(Icons.quiz),
          label: const Text('Start Quick Practice')));
}

class Progress extends StatelessWidget {
  const Progress(this.s, {super.key});
  final AppState s;
  @override
  Widget build(BuildContext c) {
    final a = itemsFor(s.language);
    final n = a.where((x) => s.learned.contains(x.id)).length;
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Your Progress',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      Text('$n / ${a.length} words learned'),
      LinearProgressIndicator(value: n / a.length),
      Text('Lessons Completed: ${s.completedDaily.length}'),
      Text('Quizzes Completed: ${s.scores.length}'),
      Text('Current Streak: ${s.completedDaily.length} days')
    ]);
  }
}

class Profile extends StatelessWidget {
  const Profile(this.s, {super.key});
  final AppState s;
  @override
  Widget build(BuildContext c) =>
      ListView(padding: const EdgeInsets.all(20), children: [
        const Text('LinguaVerse',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const Text('Created by Eman Jamil'),
        SwitchListTile(
            title: const Text('Dark Mode'),
            value: s.dark,
            onChanged: (_) => s.toggleTheme()),
        ListTile(
            title: Text('Language: ${s.language}'),
            onTap: () => showModalBottomSheet(
                context: c,
                builder: (_) => ListView(
                    children: languages.entries
                        .map((e) => ListTile(
                            title: Text(e.key),
                            subtitle: Text(e.value),
                            onTap: () async {
                              await s.setLanguage(e.key);
                              if (c.mounted) Navigator.pop(c);
                            }))
                        .toList()))),
        ListTile(
            title: const Text('Reset Progress'),
            onTap: () => showDialog(
                context: c,
                builder: (d) => AlertDialog(
                        title: const Text('Reset progress?'),
                        content: const Text(
                            'Are you sure you want to reset your learning progress?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(d),
                              child: const Text('Cancel')),
                          FilledButton(
                              onPressed: () async {
                                await s.reset();
                                if (d.mounted) Navigator.pop(d);
                              },
                              child: const Text('Reset'))
                        ])))
      ]);
}
