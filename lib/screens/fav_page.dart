import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/api_exception.dart';
import '../models/anime.dart';
import '../services/anime_service.dart';
import '../services/auth_service.dart';
import '../services/favourites_service.dart';
import '../widgets/anime_card.dart';
import '../widgets/app_drawer.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  final _animeService = AnimeService();
  final _authService = AuthService();
  final _favouritesService = FavouritesService();

  String? _username;
  List<Anime> _animes = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    debugPrint("Fav: initState");
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final username = _authService.currentUser;

    if (username == null) {
      setState(() {
        _username = null;
        _animes = [];
        _isLoading = false;
      });
      return;
    }
    _username = username;

    try {
      final ids = await _favouritesService.getFavourites(username);
      if (!mounted) return;

      final animes = await _animeService.getAnimeByIds(ids.toList());
      if (!mounted) return;
      setState(() {
        _animes = animes;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    }
  }


  Future<void> _remove(Anime anime) async {
    final username = _username;
    if (username == null) return;
    setState(() => _animes.removeWhere((a) => a.id == anime.id));
    await _favouritesService.removeFavourite(username, anime.id);
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    context.go("/login");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Favourites")),
      drawer: AppDrawer(onLogout: _logout, username: _username),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _load, child: const Text("Retry")),
            ],
          ),
        ),
      );
    }

    if (_animes.isEmpty) {
      return const Center(child: Text("No favourites yet"));
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.62,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: _animes.length,
        itemBuilder: (context, index) {
          final anime = _animes[index];
          return AnimeCard(
            anime: anime,
            isFavourite: true,
            onFavouriteTap: () => _remove(anime),
          );
        },
      ),
    );
  }
}
