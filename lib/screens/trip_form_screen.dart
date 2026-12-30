import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/auth_provider.dart';
import '../providers/destination_provider.dart';
import '../providers/trip_provider.dart';
import '../utils/validators.dart';

/// Arguments for opening the form: edit an existing [trip], or pre-select a
/// [destinationId] when planning from a destination page.
class TripFormArgs {
  final Trip? trip;
  final int? destinationId;
  const TripFormArgs({this.trip, this.destinationId});
}

/// Create / edit trip form with input validation.
class TripFormScreen extends StatefulWidget {
  static const routeName = '/trip-form';
  final TripFormArgs? args;
  const TripFormScreen({super.key, this.args});

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  int? _destinationId;
  DateTime? _start;
  DateTime? _end;
  String? _dateError;
  bool _saving = false;

  bool get _isEdit => widget.args?.trip != null;

  @override
  void initState() {
    super.initState();
    final t = widget.args?.trip;
    if (t != null) {
      _titleCtrl.text = t.title;
      _notesCtrl.text = t.notes;
      _destinationId = t.destinationId;
      _start = t.startDate;
      _end = t.endDate;
    } else {
      _destinationId = widget.args?.destinationId;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = (isStart ? _start : _end) ?? _start ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
      _dateError = null;
    });
  }

  Future<void> _submit() async {
    final formOk = _formKey.currentState!.validate();
    final dateErr = Validators.dateRange(_start, _end);
    setState(() => _dateError = dateErr);
    if (!formOk || dateErr != null) return;

    final destination = context.read<DestinationProvider>().byId(_destinationId!);
    if (destination == null) return;

    setState(() => _saving = true);
    final userId = context.read<AuthProvider>().user!.id;
    final trip = Trip(
      id: widget.args?.trip?.id,
      userId: userId,
      title: _titleCtrl.text.trim(),
      destinationId: destination.id,
      destinationName: destination.name,
      startDate: _start!,
      endDate: _end!,
      notes: _notesCtrl.text.trim(),
    );
    final ok = await context.read<TripProvider>().save(trip);
    if (!mounted) return;
    setState(() => _saving = false);

    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEdit ? 'Trip updated' : 'Trip created')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the trip. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinations = context.watch<DestinationProvider>().all;
    final fmt = DateFormat('d MMM yyyy');

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit trip' : 'New trip')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                  labelText: 'Trip title', border: OutlineInputBorder()),
              validator: Validators.tripTitle,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _destinationId,
              isExpanded: true,
              decoration: const InputDecoration(
                  labelText: 'Destination', border: OutlineInputBorder()),
              items: [
                for (final d in destinations)
                  DropdownMenuItem(value: d.id, child: Text(d.name)),
              ],
              onChanged: (v) => setState(() => _destinationId = v),
              validator: (v) => v == null ? 'Please choose a destination' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_start == null ? 'Start date' : fmt.format(_start!)),
                    onPressed: () => _pickDate(isStart: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.event),
                    label: Text(_end == null ? 'End date' : fmt.format(_end!)),
                    onPressed: () => _pickDate(isStart: false),
                  ),
                ),
              ],
            ),
            if (_dateError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_dateError!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                  labelText: 'Notes (optional)', border: OutlineInputBorder()),
              validator: Validators.notes,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_isEdit ? 'Save changes' : 'Create trip'),
            ),
          ],
        ),
      ),
    );
  }
}
