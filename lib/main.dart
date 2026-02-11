import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  GoogleMapController? googleMapController;
  double cameraZoom = 18;
  Set<Marker> marker = {};

  List<LatLng> point = [];

  late Set<Polyline> polyline = {
    Polyline(polylineId: PolylineId("value"), points: point, color:Colors.blue.shade400),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: Text("RealTime Location Tracker"),

      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _getCurrentLocation();
        },
        child: Icon(Icons.gps_fixed),
      ),
      body: GoogleMap(
        zoomControlsEnabled: true,
        onCameraMove: (CameraPosition c) {
          cameraZoom = c.zoom;
          setState(() {});
        },
        polylines: polyline,
        markers: marker,
        onMapCreated: (GoogleMapController controller) {
          googleMapController = controller;
        },
        initialCameraPosition: CameraPosition(
          target: LatLng(24.532068, 88.313164),
          zoom: cameraZoom,
        ),
      ),
    );
  }

  @override
  void initState() {
    _getCurrentLocation();
    Timer.periodic(Duration(seconds: 10), (t) {
      _getCurrentLocation();
    });
    super.initState();
  }

  _getCurrentLocation() async {
    LocationPermission locationPermission = await Geolocator.checkPermission();
    if (locationPermission == LocationPermission.always ||
        locationPermission == LocationPermission.whileInUse) {
      bool gpsEnable = await Geolocator.isLocationServiceEnabled();
      if (gpsEnable) {
        Position position = await Geolocator.getCurrentPosition();

        LatLng latLng = LatLng(position.latitude, position.longitude);

        Marker mark = Marker(
          position: latLng,
          infoWindow: InfoWindow(
            title: "My current Location",
            snippet: "lat:${position.latitude},long:${position.longitude},",
          ),
          markerId: MarkerId(latLng.toString()),
        );
        marker.clear();
        marker.add(mark);
        point.add(latLng);
        setState(() {});
        googleMapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(zoom: cameraZoom, target: latLng),
          ),
        );
      } else {
        await Geolocator.openLocationSettings();
      }
    } else {
      LocationPermission requestPermission =
          await Geolocator.requestPermission();
      if (requestPermission == LocationPermission.always ||
          requestPermission == LocationPermission.whileInUse) {
        _getCurrentLocation();
      }
    }
  }
}
