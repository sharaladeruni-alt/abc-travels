import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/destination_provider.dart';
import '../widgets/destination_card.dart';
import '../widgets/state_views.dart';

/// Browse destinations with search, category chips and a budget slider.
class DestinationListScreen extends StatelessWidget {
  const DestinationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DestinationProvider>();
    final results = p.filtered;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo.jpg',
              height: 28,
              // Falls back to an icon if the file is missing.
              errorBuilder: (_, __, ___) => const Icon(Icons.travel_explore),
            ),
            const SizedBox(width: 8),
            const Text('ABC Travels'),
          ],
        ),
        actions: [
          // Account menu: shows who is signed in and offers Logout.
          Consumer<AuthProvider>(
            builder: (context, auth, _) => PopupMenuButton<String>(
              tooltip: 'Account',
              icon: const Icon(Icons.account_circle_outlined),
              onSelected: (value) {
                if (value == 'logout') auth.logout();
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  enabled: false,
                  child: Text(auth.user?.name ?? 'Guest'),
                ),
                const PopupMenuItem(
                  value: 'logout',
                  child: ListTile(
                    leading: Icon(Icons.logout),
                    title: Text('Log out'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // --- Search field ---
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name or location',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: p.setQuery,
            ),
          ),
          // --- Category filter chips ---
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                _chip('All', p.selectedCategory == null, () => p.setCategory(null)),
                for (final c in p.categories)
                  _chip(c, p.selectedCategory == c, () => p.setCategory(c)),
              ],
            ),
          ),
          // --- Budget slider ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Text('Budget: up to \$${p.maxBudget.round()}/day'),
                Expanded(
                  child: Slider(
                    min: 30,
                    max: 100,
                    divisions: 14,
                    value: p.maxBudget,
                    label: '\$${p.maxBudget.round()}',
                    onChanged: p.setMaxBudget,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(p, results)),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: ChoiceChip(
            label: Text(label), selected: selected, onSelected: (_) => onTap()),
      );

  Widget _buildBody(DestinationProvider p, List results) {
    if (p.isLoading) return const Center(child: CircularProgressIndicator());
    if (p.error != null && p.all.isEmpty) {
      return ErrorView(message: p.error!, onRetry: p.load);
    }
    if (results.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        message: 'No destinations match your search or filters.',
        actionLabel: 'Clear filters',
        onAction: p.clearFilters,
      );
    }
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (_, i) => DestinationCard(destination: results[i]),
    );
  }
}
