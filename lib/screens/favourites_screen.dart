import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/destination_provider.dart';
import '../widgets/destination_card.dart';
import '../widgets/state_views.dart';

/// Saved places. Works offline because favourites live in SQLite.
class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favourites = context.watch<DestinationProvider>().favourites;
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: favourites.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border,
              message: 'No favourites yet.\nTap the heart on a destination to save it.',
            )
          : ListView.builder(
              itemCount: favourites.length,
              itemBuilder: (_, i) => DestinationCard(destination: favourites[i]),
            ),
    );
  }
}
