import 'package:animeproject/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/api_exception.dart';
import '../models/anime.dart';
import '../services/anime_service.dart';
import '../services/favourites_service.dart';
import '../widgets/anime_card.dart';
import '../widgets/app_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _animeService = AnimeService();
  final _authService = AuthService();
  final _favouritesService = FavouritesService();

  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  final List<Anime> animes = [];
  Set<String> _favouriteIds = {};
  String? _username;

  bool hasNext = true;

  var offset = 0;

  bool _isLoading = false;
  bool _isFirstLoad = true;

  String? _errorMessage;
  String _searchText = "";

  Future<void> _bootstrap() async {
    final username = _authService.currentUser;
    setState(() => _username = username);

    if (username != null) {
      final favourites = await _favouritesService.getFavourites(username);
      if (!mounted) return;
      setState(() => _favouriteIds = favourites);
    }

    await _loadFirstPage();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final nearBottom = _scrollController.position.pixels + 300 >
        _scrollController.position.maxScrollExtent;
    if (nearBottom && !_isLoading && hasNext) {
      _loadNextPage();
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() {
      _isLoading = true;
      _isFirstLoad = true;
      _errorMessage = null;
      offset = 0;
      hasNext = true;
      animes.clear();
    });
    await _fetchPage(isFirstPage: true);
  }

  Future<void> _loadNextPage() async {
    if (_isLoading || !hasNext) return;
    setState(() => _isLoading = true);
    await _fetchPage(isFirstPage: false);
  }

  Future<void> _fetchPage({required bool isFirstPage}) async {
    try {
      final page = await _animeService.getAnime(
        offset: offset,
        searchText: _searchText.isEmpty ? null : _searchText,
      );
      if (!mounted) return;
      setState(() {
        animes.addAll(page.animes);
        hasNext = page.hasNext;
        offset += AnimeService.maxPageSize;
        _isLoading = false;
        _isFirstLoad = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isFirstLoad = false;
      });
      if (isFirstPage) {
        setState(() => _errorMessage = e.message);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _onRefresh() => _loadFirstPage();

  void _onSearchChanged(String text) {
    final trimmed = text.trim();
    if (trimmed == _searchText) return;
    setState(() => _searchText = trimmed);
    _loadFirstPage();
  }

  Future<void> _toggleFavourite(Anime anime) async {
    final username = _username;
    if (username == null) return;
    setState(() {
      if (_favouriteIds.contains(anime.id)) {
        _favouriteIds.remove(anime.id);
      } else {
        _favouriteIds.add(anime.id);
      }
    });
    await _favouritesService.toggleFavourite(username, anime.id);
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    context.go("/login");
  }

  @override
  void initState() {
    super.initState();
    debugPrint("Home: initState");

    _scrollController.addListener(_onScroll);
    _bootstrap();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("MyAnime")),
      drawer: AppDrawer(onLogout: _logout, username: _username),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: "Search anime...",
                border: const OutlineInputBorder(),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged("");
                  },
                ),
              ),
              onChanged: (text) {
                setState(() {});
                _onSearchChanged(text);
              },
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isFirstLoad && animes.isEmpty && _errorMessage == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && animes.isEmpty) {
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
              ElevatedButton(
                onPressed: _loadFirstPage,
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    if (animes.isEmpty) {
      return Center(
        child: Text(
          _searchText.isEmpty
              ? "No anime found"
              : 'No results for "$_searchText"',
          textAlign: TextAlign.center,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.62,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: animes.length + (_isLoading && !_isFirstLoad ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= animes.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }
          final anime = animes[index];
          return AnimeCard(
            anime: anime,
            isFavourite: _favouriteIds.contains(anime.id),
            onFavouriteTap: () => _toggleFavourite(anime),
          );
        },
      ),
    );
  }
}