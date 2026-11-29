import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shared Drawer for Home and Favourites.
class AppDrawer extends StatelessWidget {
  final VoidCallback onLogout;
  final String? username;

  const AppDrawer({super.key, required this.onLogout, this.username});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            DrawerHeader(
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "MyAnime",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (username != null)
                      Text(
                        username!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Home"),
              onTap: () {
                Navigator.pop(context);
                context.go("/home");
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text("Favourites"),
              onTap: () {
                Navigator.pop(context);
                context.go("/fav");
              },
            ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Log out"),
              onTap: () {
                Navigator.pop(context);
                onLogout();
              },
            ),
          ],
        ),
      ),
    );
  }
}
