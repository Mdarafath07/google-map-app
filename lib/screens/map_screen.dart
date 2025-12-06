import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController _mapController;
  LatLng _currentLocation = const LatLng(0, 0);
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  final List<LatLng> _polylineCoordinates = [];
  StreamSubscription<Position>? _positionStreamSubscription;

  @override
  void initState() {
    super.initState();
    _startLocationTracking();
  }

  Future<void> _startLocationTracking() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
    }

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
    );
    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
          (Position position) {
        final newLatLng = LatLng(position.latitude, position.longitude);

        setState(() {
          _currentLocation = newLatLng;
          _updateMap(newLatLng);
          _updatePolyline(newLatLng);
        });
      },
    );
  }

  void _updateMap(LatLng newLocation) {
    if (_mapController != null) {
      _mapController.animateCamera(
        CameraUpdate.newLatLng(newLocation),
      );
    }


    final newMarker = Marker(
      markerId: const MarkerId('current_location_marker'),
      position: newLocation,
      infoWindow: InfoWindow(
        title: "My current location",
        snippet: "${newLocation.latitude.toStringAsFixed(6)}, ${newLocation.longitude.toStringAsFixed(6)}",
      ),
    );

    _markers
      ..clear()
      ..add(newMarker);
  }

  void _updatePolyline(LatLng newLocation) {

    _polylineCoordinates.add(newLocation);
    final newPolyline = Polyline(
      polylineId: const PolylineId('user_route'),
      color: Colors.blue,
      width: 25,
      points: _polylineCoordinates,
    );

    _polylines
      ..clear()
      ..add(newPolyline);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Real Time Location Tracker"),
        centerTitle: true,
      ),
      body: GoogleMap(
          mapType: MapType.normal,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          trafficEnabled: true,
          markers: _markers,
          polylines: _polylines,

          initialCameraPosition: CameraPosition(
            zoom: 17,
            target: _currentLocation,
          ),
          onMapCreated: (GoogleMapController controller){
            _mapController = controller;
            _updateMap(_currentLocation);
          }
      ),
    );
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }
}
