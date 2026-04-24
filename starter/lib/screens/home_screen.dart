import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:share_plus/share_plus.dart';
import 'package:memory_cards/screens/settings_screen.dart';
import 'package:memory_cards/storage.dart';
import '../models/entry.dart';
import '../widgets/entry_card.dart';
import '../widgets/empty_feed.dart';
import 'create_entry_screen.dart';

class HomeScreen extends StatefulWidget {
  final ThemeMode currentThemeMode;
  final Function(ThemeMode) onThemeChanged;

  const HomeScreen({
    super.key,
    required this.currentThemeMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocalAuthentication auth = LocalAuthentication();

  List<Entry> _entries = [];
  String _searchQuery = '';
  bool isOnlyFav = false;
  bool isSearching = false;

  // Aplikacja startuje w stanie zablokowanym
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authenticate();
    });
  }

  Future<void> _authenticate() async {
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final bool canAuthenticate =
          await auth.isDeviceSupported() || await auth.canCheckBiometrics;

      if (!canAuthenticate) {
        _unlock();
        return;
      }

      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Identify',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
          useErrorDialogs: true,
        ),
      );

      if (didAuthenticate) {
        _unlock();
      }
    } catch (e) {
      debugPrint("BŁĄD AUTORYZACJI: $e");
    }
  }

  void _unlock() {
    if (mounted) {
      setState(() => _isAuthenticated = true);
      _loadFromStorage();
    }
  }

  // Funkcja blokująca aplikację
  void _lock() {
    setState(() {
      _isAuthenticated = false;
      _entries = []; // Czyszczenie listy w pamięci dla bezpieczeństwa
    });
  }

  Future<void> _loadFromStorage() async {
    final saved = await loadEntries();
    setState(() => _entries = saved);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (!_isAuthenticated) {
      return Scaffold(
        body: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [colorScheme.primary, colorScheme.primaryContainer],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 100, color: Colors.white),
              const SizedBox(height: 30),
              const Text(
                "Access denied",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 50),
              ElevatedButton.icon(
                onPressed: _authenticate,
                icon: const Icon(Icons.lock_open),
                label: const Text("Unlock"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  backgroundColor: Colors.white,
                  foregroundColor: colorScheme.primary,
                  elevation: 5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: isSearching
          ? _buildSearchAppBar(colorScheme)
          : _buildDefaultAppBar(colorScheme),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colorScheme.primary, colorScheme.primaryContainer],
          ),
        ),
        child: Column(children: [Expanded(child: _buildFeed())]),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newEntry = await Navigator.push<Entry>(
            context,
            MaterialPageRoute(builder: (_) => const CreateEntryScreen()),
          );
          if (newEntry != null) {
            setState(() => _entries.insert(0, newEntry));
            await saveEntries(_entries);
          }
        },
        backgroundColor: colorScheme.secondaryContainer,
        child: const Icon(Icons.add),
      ),
    );
  }

  PreferredSizeWidget _buildDefaultAppBar(ColorScheme colorScheme) {
    return AppBar(
      title: const Text('Memory Cards', style: TextStyle(color: Colors.white)),
      backgroundColor: colorScheme.primary,
      actions: [
        // PRZYCISK BLOKOWANIA
        IconButton(
          onPressed: _lock,
          icon: const Icon(Icons.lock, color: Colors.white),
          tooltip: 'Lock app',
        ),
        IconButton(
          onPressed: () => setState(() => isOnlyFav = !isOnlyFav),
          icon: Icon(
            isOnlyFav ? Icons.star : Icons.star_border,
            color: Colors.white,
          ),
        ),
        IconButton(
          onPressed: () => setState(() => isSearching = true),
          icon: const Icon(Icons.search, color: Colors.white),
        ),
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => SettingsScreen(
                currentThemeMode: widget.currentThemeMode,
                onThemeChanged: widget.onThemeChanged,
              ),
            ),
          ),
          icon: const Icon(Icons.settings, color: Colors.white),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildSearchAppBar(ColorScheme colorScheme) {
    return AppBar(
      backgroundColor: colorScheme.primary,
      title: TextField(
        autofocus: true,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: 'Search...',
          hintStyle: TextStyle(color: Colors.white60),
        ),
        onChanged: (value) => setState(() => _searchQuery = value),
      ),
      actions: [
        IconButton(
          onPressed: () => setState(() {
            isSearching = false;
            _searchQuery = '';
          }),
          icon: const Icon(Icons.cancel, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildFeed() {
    final filtered = _entries.where((e) {
      final matchesFav = !isOnlyFav || e.isFav;
      final matchesQuery = e.title.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      return matchesFav && matchesQuery;
    }).toList();

    if (_entries.isEmpty && !isSearching)
      return const Center(child: EmptyFeed());

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final entry = filtered[index];
        return Dismissible(
          background: Container(
            color: Colors.yellowAccent,
            child: Icon(Icons.star, color: Colors.white, size: 60),
            alignment: AlignmentDirectional.centerStart,
            padding: EdgeInsets.all(10),
          ),
          secondaryBackground: Container(
            color: Colors.red,
            child: Icon(Icons.cancel, color: Colors.white, size: 60),
            alignment: AlignmentDirectional.centerEnd,
            padding: EdgeInsets.all(10),
          ),
          key: ValueKey(entry.id),
          confirmDismiss: (dir) async {
            if (dir == DismissDirection.startToEnd) {
              final idx = _entries.indexWhere((e) => e.id == entry.id);
              setState(
                () => _entries[idx] = _entries[idx].copyWith(
                  isFav: !_entries[idx].isFav,
                ),
              );
              await saveEntries(_entries);
              return false;
            }
            return await showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Delete?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('No'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Yes'),
                  ),
                ],
              ),
            );
          },
          onDismissed: (_) {
            setState(() => _entries.removeWhere((e) => e.id == entry.id));
            saveEntries(_entries);
          },
          child: EntryCard(
            entry: entry,
            backgroundColor: Theme.of(context).colorScheme.surface,
            onToggleFav: () async {
              final idx = _entries.indexWhere((e) => e.id == entry.id);
              setState(
                () => _entries[idx] = _entries[idx].copyWith(
                  isFav: !_entries[idx].isFav,
                ),
              );
              await saveEntries(_entries);
            },
            onShare: (rect) =>
                Share.share(entry.text, sharePositionOrigin: rect),
          ),
        );
      },
    );
  }
}
