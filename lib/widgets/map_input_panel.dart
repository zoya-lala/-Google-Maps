import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapInputPanel extends StatefulWidget {
  final Function(LatLng) onStartSelected;
  final Function(LatLng) onEndSelected;
  final VoidCallback onRouteRequested;

  const MapInputPanel({
    super.key,
    required this.onStartSelected,
    required this.onEndSelected,
    required this.onRouteRequested,
  });

  @override
  State<MapInputPanel> createState() => _MapInputPanelState();
}

class _MapInputPanelState extends State<MapInputPanel> {
  final TextEditingController startLatController = TextEditingController();
  final TextEditingController startLngController = TextEditingController();
  final TextEditingController endLatController = TextEditingController();
  final TextEditingController endLngController = TextEditingController();

  LatLng? startPoint;
  LatLng? endPoint;

  void _updateStartPoint() {
    final lat = double.tryParse(startLatController.text);
    final lng = double.tryParse(startLngController.text);
    if (lat != null && lng != null) {
      startPoint = LatLng(lat, lng);
      widget.onStartSelected(startPoint!);
    }
  }

  void _updateEndPoint() {
    final lat = double.tryParse(endLatController.text);
    final lng = double.tryParse(endLngController.text);
    if (lat != null && lng != null) {
      endPoint = LatLng(lat, lng);
      widget.onEndSelected(endPoint!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: startLatController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: "Start Lat"),
                    onChanged: (_) => _updateStartPoint(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: startLngController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: "Start Lng"),
                    onChanged: (_) => _updateStartPoint(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: endLatController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: "End Lat"),
                    onChanged: (_) => _updateEndPoint(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: endLngController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: "End Lng"),
                    onChanged: (_) => _updateEndPoint(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                if (startPoint == null || endPoint == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Please set valid Start and End coordinates.",
                      ),
                    ),
                  );
                  return;
                }

                widget.onRouteRequested();
              },
              child: const Text("Show Route"),
            ),
          ],
        ),
      ),
    );
  }
}
