import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Ladda sparad data innan appen startar
  final prefs = await SharedPreferences.getInstance();
  final savedName = prefs.getString('name') ?? '';
  final savedNewsletter = prefs.getBool('newsletter') ?? false;

  runApp(MyApp(initialName: savedName, initialNewsletter: savedNewsletter));
}

class MyApp extends StatelessWidget {
  final String initialName;
  final bool initialNewsletter;
  const MyApp({super.key, required this.initialName, required this.initialNewsletter});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => HomePage(
            initialName: initialName,
            initialNewsletter: initialNewsletter,
          ),
        ),
        GoRoute(
          path: '/details',
          builder: (context, state) {
            final name = state.uri.queryParameters['name'] ?? '';
            final newsletter =
                (state.uri.queryParameters['newsletter'] ?? 'false') == 'true';
            return DetailsPage(name: name, newsletter: newsletter);
          },
        ),
      ],
    );

    return MaterialApp.router(
      title: 'Flutter v3',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final String initialName;
  final bool initialNewsletter;
  const HomePage({
    super.key,
    required this.initialName,
    required this.initialNewsletter,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  bool _newsletter = false;

  bool _loadingJoke = false;
  String? _jokeError;
  String? _joke;

  @override
  void initState() {
    super.initState();
    // init med sparad data
    _nameCtrl.text = widget.initialName;
    _newsletter = widget.initialNewsletter;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveAndNext() async {
    if (!_formKey.currentState!.validate()) return;
    // spara till shared_preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', _nameCtrl.text.trim());
    await prefs.setBool('newsletter', _newsletter);

    if (!mounted) return;
    final name = Uri.encodeComponent(_nameCtrl.text.trim());
    context.go('/details?name=$name&newsletter=$_newsletter');
  }

  Future<void> _fetchJoke() async {
    setState(() {
      _loadingJoke = true;
      _jokeError = null;
    });

    try {
      // JokeAPI v2 (CORS-vänlig för web): single-line skämt
      final uri = Uri.parse('https://v2.jokeapi.dev/joke/Any?type=single&safe-mode');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final joke = data['joke'] as String?;
        if (joke == null || joke.trim().isEmpty) {
          throw Exception('Inget skämt hittades');
        }
        setState(() => _joke = joke);
      } else {
        throw Exception('Fel från servern (${res.statusCode})');
      }
    } catch (e) {
      setState(() => _jokeError = 'Kunde inte hämta skämt: $e');
    } finally {
      if (mounted) setState(() => _loadingJoke = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Startsida')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Lokal bild (min grit.jpg)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        const Text('Grit Academy'),
                        const SizedBox(height: 8),
                        Image.asset(
                          'assets/images/grit.png',
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Web-bild (bytt till en annan än jordgubbarna)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        const Text('Webbild'),
                        const SizedBox(height: 8),
                        Image.network(
                          'https://picsum.photos/id/1015/600/300', // naturbild
                          height: 160,
                          fit: BoxFit.cover,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Skämt från API
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Gerenera skämt'),
                        const SizedBox(height: 8),
                        if (_joke != null)
                          Text(
                            _joke!,
                            style: const TextStyle(fontSize: 16),
                          ),
                        if (_jokeError != null)
                          Text(
                            _jokeError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        if (_loadingJoke)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.emoji_emotions),
                                label: const Text('Hämta skämt'),
                                onPressed: _loadingJoke ? null : _fetchJoke,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Rensa skämt',
                              onPressed: () => setState(() {
                                _joke = null;
                                _jokeError = null;
                              }),
                              icon: const Icon(Icons.clear),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Form med interaktiva widgets
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // 1) TextFormField
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Ditt namn',
                          hintText: 'Skriv ditt namn',
                        ),
                        validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Namnet får inte vara tomt' : null,
                      ),
                      const SizedBox(height: 12),
                      // 2) Switch
                      SwitchListTile.adaptive(
                        title: const Text('Prenumerera på nyheter'),
                        value: _newsletter,
                        onChanged: (val) => setState(() => _newsletter = val),
                      ),
                      const SizedBox(height: 12),
                      // 3) ElevatedButton
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.navigate_next),
                          label: const Text('Spara & gå till detaljer'),
                          onPressed: _saveAndNext,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DetailsPage extends StatelessWidget {
  final String name;
  final bool newsletter;
  const DetailsPage({super.key, required this.name, required this.newsletter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Detaljer')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Hej, $name!', style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text(
                      newsletter
                          ? 'Du vill få nyhetsbrev.'
                          : 'Du vill inte få nyhetsbrev.',
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text('Tillbaka och ändra'),
                      onPressed: () => context.go('/'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
