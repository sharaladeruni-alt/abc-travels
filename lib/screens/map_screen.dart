import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/destination.dart';
import '../providers/destination_provider.dart';
import '../widgets/destination_image.dart';
import '../widgets/destination_map.dart';
import 'destination_detail_screen.dart';

/// Map of all destinations. Tap a pin to see a summary card, then open the
/// full details.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _sriLankaCentre = LatLng(7.8731, 80.7718);

  final MapController _controller = MapController();
  int? _selectedId;

  void _select(Destination d) {
    setState(() => _selectedId = d.id);
    final zoom = _controller.camera.zoom;
    _controller.move(LatLng(d.latitude!, d.longitude!), zoom < 9 ? 9 : zoom);
  }

  void _showAll(List<Destination> list) {
    final points = [for (final d in list) LatLng(d.latitude!, d.longitude!)];
    if (points.isEmpty) return;
    if (points.length == 1) {
      _controller.move(points.first, 10);
      return;
    }
    _controller.fitCamera(CameraFit.bounds(
      bounds: LatLngBounds.fromPoints(points),
      padding: const EdgeInsets.all(48),
    ));
    setState(() => _selectedId = null);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DestinationProvider>();
    final scheme = Theme.of(context).colorScheme;
    final mappable = provider.all.where((d) => d.hasCoordinates).toList();

    Destination? selected;
    for (final d in mappable) {
      if (d.id == _selectedId) selected = d;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map'),
        actions: [
          IconButton(
            tooltip: 'Show all destinations',
            icon: const Icon(Icons.zoom_out_map),
            onPressed: mappable.isEmpty ? null : () => _showAll(mappable),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: _sriLankaCentre,
              initialZoom: 7.3,
              onTap: (_, __) => setState(() => _selectedId = null),
            ),
            children: [
              buildTileLayer(),
              MarkerLayer(
                markers: [
                  for (final d in mappable)
                    Marker(
                      point: LatLng(d.latitude!, d.longitude!),
                      width: 48,
                      height: 48,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: () => _select(d),
                        child: Icon(
                          Icons.location_on,
                          size: d.id == _selectedId ? 48 : 38,
                          color: d.id == _selectedId ? scheme.error : scheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
              buildAttribution(),
            ],
          ),
          if (provider.isLoading)
            const Align(
                alignment: Alignment.topCenter, child: LinearProgressIndicator()),
          if (!provider.isLoading && mappable.isEmpty)
            const Align(
              alignment: Alignment.topCenter,
              child: Card(
                margin: EdgeInsets.all(12),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('No destinations have map coordinates yet.'),
                ),
              ),
            ),
          if (selected != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: _SummaryCard(destination: selected),
            ),
        ],
      ),
    );
  }
}

/// Bottom card shown for the selected pin.
class _SummaryCard extends StatelessWidget {
  final Destination destination;
  const _SummaryCard({required this.destination});

  @override
  Widget build(BuildContext context) {
    final d = destination;
    return Card(
      elevation: 4,
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
              width: 64, height: 64, child: DestinationImage(url: d.imageUrl, height: 64)),
        ),
        title: Text(d.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${d.location} • ${d.category}\n★ ${d.rating}  •  ~\$${d.pricePerDay.toStringAsFixed(0)}/day'),
        isThreeLine: true,
        trailing: FilledButton.tonal(
          onPressed: () => Navigator.pushNamed(
              context, DestinationDetailScreen.routeName,
              arguments: d),
          child: const Text('Details'),
        ),
      ),
    );
  }
}
