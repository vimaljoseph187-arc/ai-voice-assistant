import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../core/services/location_service.dart';
import 'package:url_launcher/url_launcher.dart'; // Add this for opening maps

class MapsController extends ChangeNotifier {
  GoogleMapController? _mapController;
  Position _currentPosition = Position(
    latitude: 37.7749,
    longitude: -122.4194,
    timestamp: DateTime.now(),
    accuracy: 0,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
  String? _currentAddress;
  bool _locationServicesDisabled = false;
  Set<Marker> _markers = {};
  List<Placemark> _searchResults = [];
  bool _isSearching = false;
  StreamSubscription<Position>? _positionStream;

  // Getters
  GoogleMapController? get mapController => _mapController;
  Position get currentPosition => _currentPosition;
  String? get currentAddress => _currentAddress;
  bool get locationServicesDisabled => _locationServicesDisabled;
  Set<Marker> get markers => _markers;
  List<Placemark> get searchResults => _searchResults;
  bool get isSearching => _isSearching;

  MapsController() {
    _initLocation();
  }

  Future<void> _initLocation() async {
    _locationServicesDisabled = await LocationService.isLocationDisabled();
    if (!_locationServicesDisabled) {
      await _updateCurrentLocation();
      _startLocationUpdates();
    }
    notifyListeners();
  }

  void _startLocationUpdates() {
    _positionStream = LocationService.getLocationStream().listen((position) {
      _currentPosition = position;
      _updateAddressFromCoordinates(position.latitude, position.longitude);
      notifyListeners();
    });
  }

  Future<void> _updateCurrentLocation() async {
    try {
      final position = await LocationService.getCurrentLocation();
      _currentPosition = position;
      await _updateAddressFromCoordinates(position.latitude, position.longitude);
      _addCurrentLocationMarker();
      notifyListeners();
    } catch (e) {
      print('❌ Location error: $e');
    }
  }

  Future<void> _updateAddressFromCoordinates(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        _currentAddress = '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
      }
    } catch (e) {
      print('❌ Address error: $e');
    }
  }

  void _addCurrentLocationMarker() {
    _markers.add(
      Marker(
        markerId: const MarkerId('current_location'),
        position: LatLng(_currentPosition.latitude, _currentPosition.longitude),
        infoWindow: const InfoWindow(title: 'You are here'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
    );
  }

  void addMarker(LatLng position, String title) {
    final marker = Marker(
      markerId: MarkerId('marker_${DateTime.now().millisecondsSinceEpoch}'),
      position: position,
      infoWindow: InfoWindow(title: title),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      draggable: true,
      onDragEnd: (newPosition) {
        print('Marker dragged to: $newPosition');
      },
    );
    _markers.add(marker);
    notifyListeners();
    print('✅ Marker added at ${position.latitude}, ${position.longitude}');
  }

  void onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  Future<void> goToCurrentLocation() async {
    if (_mapController != null) {
      await _updateCurrentLocation();
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(_currentPosition.latitude, _currentPosition.longitude),
            zoom: 17,
          ),
        ),
      );
    }
  }

  Future<void> searchLocation(String query) async {
    if (query.isEmpty) {
      _searchResults.clear();
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      final locations = await locationFromAddress(query);
      if (locations.isNotEmpty) {
        final placemarks = await placemarkFromCoordinates(
          locations.first.latitude,
          locations.first.longitude,
        );
        _searchResults = placemarks;
      }
    } catch (e) {
      print('❌ Search error: $e');
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  Future<void> goToLocation(Placemark place) async {
    try {
      final address = '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
      final locations = await locationFromAddress(address);
      
      if (locations.isNotEmpty) {
        final location = locations.first;
        final position = LatLng(location.latitude, location.longitude);
        
        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: position, zoom: 15),
          ),
        );

        // Add marker for searched location
        addMarker(position, place.street ?? 'Searched Location');
        
        _searchResults.clear();
        notifyListeners();
      }
    } catch (e) {
      print('❌ Error going to location: $e');
    }
  }

  // NEW: Navigate to destination method - This is what your ChatController is calling
  Future<void> navigateTo(String destination) async {
    try {
      print('📍 Navigating to: $destination');
      
      // First, try to get coordinates from the destination string
      final locations = await locationFromAddress(destination);
      
      if (locations.isNotEmpty) {
        final location = locations.first;
        final lat = location.latitude;
        final lng = location.longitude;
        
        // Move camera to the destination if map controller exists
        if (_mapController != null) {
          _mapController!.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: LatLng(lat, lng),
                zoom: 15,
              ),
            ),
          );
          
          // Add a marker for the destination
          addMarker(LatLng(lat, lng), destination);
        }
        
        // Open in Google Maps app
        await _openInGoogleMaps(lat, lng, destination);
        
        print('✅ Navigation completed');
      } else {
        print('❌ Could not find location: $destination');
      }
    } catch (e) {
      print('❌ Navigation error: $e');
    }
  }

  // Helper method to open in Google Maps app
  Future<void> _openInGoogleMaps(double lat, double lng, String destination) async {
    try {
      // Try to open in Google Maps app first
      final appUrl = Uri.parse('google.navigation:q=$lat,$lng');
      if (await canLaunchUrl(appUrl)) {
        await launchUrl(appUrl, mode: LaunchMode.externalApplication);
        print('📍 Opened Google Maps app');
        return;
      }
    } catch (e) {
      print('❌ Could not open Google Maps app: $e');
    }

    // Fallback to web URL
    try {
      final webUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
      if (await canLaunchUrl(webUrl)) {
        await launchUrl(webUrl, mode: LaunchMode.externalApplication);
        print('📍 Opened Google Maps web');
      }
    } catch (e) {
      print('❌ Could not open Google Maps web: $e');
    }
  }

  Future<void> requestPermission() async {
    final permission = await LocationService.requestPermission();
    if (permission) {
      _locationServicesDisabled = false;
      await _updateCurrentLocation();
      _startLocationUpdates();
      notifyListeners();
    }
  }

  void clearMarkers() {
    _markers.clear();
    _addCurrentLocationMarker();
    notifyListeners();
  }

  void removeMarker(String markerId) {
    _markers.removeWhere((marker) => marker.markerId.value == markerId);
    notifyListeners();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _mapController?.dispose();
    super.dispose();
  }
}