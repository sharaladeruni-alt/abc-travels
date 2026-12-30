import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../widgets/state_views.dart';
import 'trip_form_screen.dart';

/// Lists the user's planned trips; supports edit (tap) and delete (swipe/icon).
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TripProvider>();
    final fmt = DateFormat('d MMM yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('New trip'),
        onPressed: () => Navigator.pushNamed(context, TripFormScreen.routeName),
      ),
      body: Builder(builder: (_) {
        if (p.isLoading) return const Center(child: CircularProgressIndicator());
        if (p.error != null && p.trips.isEmpty) {
          return ErrorView(message: p.error!, onRetry: p.load);
        }
        if (p.trips.isEmpty) {
          return const EmptyState(
            icon: Icons.luggage_outlined,
            message: 'No trips planned yet.\nTap "New trip" to start planning.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: p.trips.length,
          itemBuilder: (context, i) {
            final t = p.trips[i];
            return Dismissible(
              key: ValueKey('trip-${t.id}'),
              direction: DismissDirection.endToStart,
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              confirmDismiss: (_) => _confirmDelete(context),
              onDismissed: (_) => p.delete(t),
              child: Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.flight_takeoff)),
                  title: Text(t.title),
                  subtitle: Text(
                      '${t.destinationName}\n${fmt.format(t.startDate)} - ${fmt.format(t.endDate)} (${t.durationDays} days)'),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: 'Delete trip',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      if (await _confirmDelete(context) == true) p.delete(t);
                    },
                  ),
                  onTap: () => Navigator.pushNamed(
                    context,
                    TripFormScreen.routeName,
                    arguments: TripFormArgs(trip: t),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete trip?'),
          content: const Text('This cannot be undone.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
          ],
        ),
      );
}
