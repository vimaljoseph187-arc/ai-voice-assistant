import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../controllers/maps_controller.dart';

class MapsView extends StatefulWidget {  // Note: Class name is MapsView, not MapsPage
  const MapsView({super.key});

  @override
  State<MapsView> createState() => _MapsViewState();
}

class _MapsViewState extends State<MapsView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maps & Location'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () => context.read<MapsController>().goToCurrentLocation(),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: () => context.read<MapsController>().clearMarkers(),
            tooltip: 'Clear markers',
          ),
        ],
      ),
      body: Consumer<MapsController>(
        builder: (context, controller, child) {
          if (controller.locationServicesDisabled) {
            return _buildPermissionDenied(controller);
          }

          final cameraPosition = CameraPosition(
            target: LatLng(
              controller.currentPosition.latitude,
              controller.currentPosition.longitude,
            ),
            zoom: 15,
          );

          return Stack(
            children: [
              GoogleMap(
                initialCameraPosition: cameraPosition,
                onMapCreated: controller.onMapCreated,
                markers: controller.markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                compassEnabled: true,
                onTap: (latLng) => _showAddMarkerDialog(context, controller, latLng),
                mapType: MapType.normal,
                trafficEnabled: false,
                buildingsEnabled: true,
              ),
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: _buildSearchBar(controller),
              ),
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: _buildLocationCard(controller),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar(MapsController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search location...',
                border: InputBorder.none,
              ),
              onSubmitted: (query) => controller.searchLocation(query),
            ),
          ),
          if (controller.isSearching)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }

  Widget _buildPermissionDenied(MapsController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_off, size: 80, color: Colors.red),
          const SizedBox(height: 20),
          const Text(
            'Location services disabled',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Please enable location services to use maps',
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => controller.requestPermission(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text('Enable Location'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Go Back'),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(MapsController controller) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.location_on, color: Colors.green.shade700),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Current Location',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20),
                  onPressed: () => controller.goToCurrentLocation(),
                  tooltip: 'Refresh location',
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              'Latitude',
              controller.currentPosition.latitude.toStringAsFixed(6),
              Icons.pin_drop,
            ),
            _buildInfoRow(
              'Longitude',
              controller.currentPosition.longitude.toStringAsFixed(6),
              Icons.pin_drop,
            ),
            if (controller.currentAddress != null) ...[
              const Divider(height: 16),
              _buildInfoRow(
                'Address',
                controller.currentAddress!,
                Icons.home,
                maxLines: 2,
              ),
            ],
            if (controller.markers.length > 1) ...[
              const Divider(height: 16),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(Icons.place, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(
                      '${controller.markers.length - 1} custom marker(s)',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    final controller = context.read<MapsController>();
    final searchController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Location'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  hintText: 'Enter address or place name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.search),
                ),
                onSubmitted: (value) {
                  Navigator.pop(context);
                  controller.searchLocation(value);
                },
              ),
              const SizedBox(height: 16),
              if (controller.searchResults.isNotEmpty)
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: controller.searchResults.length,
                    itemBuilder: (context, index) {
                      final place = controller.searchResults[index];
                      return ListTile(
                        leading: const Icon(Icons.location_on, color: Colors.green),
                        title: Text(place.street ?? 'Unknown street'),
                        subtitle: Text('${place.locality ?? ''}, ${place.country ?? ''}'),
                        onTap: () {
                          Navigator.pop(context);
                          controller.goToLocation(place);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              controller.searchLocation(searchController.text);
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _showAddMarkerDialog(BuildContext context, MapsController controller, LatLng position) {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Marker'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Position: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: 'Enter location name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.place),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (nameController.text.isNotEmpty) {
                controller.addMarker(position, nameController.text);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Marker added: ${nameController.text}'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
