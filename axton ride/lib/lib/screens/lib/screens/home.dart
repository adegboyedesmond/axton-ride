import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/socket_service.dart';

class RiderHome extends StatefulWidget {
  const RiderHome({super.key});

  @override
  State<RiderHome> createState() => _RiderHomeState();
}

class _RiderHomeState extends State<RiderHome> {
  GoogleMapController? mapController;
  Set<Marker> markers = {};
  LatLng riderPos = const LatLng(6.5244, 3.3792); // Lagos
  LatLng? driverPos;

  @override
  void initState() {
    super.initState();

    SocketService().connect();

    SocketService().listenDriverLocation((data) {
      setState(() {
        driverPos = LatLng(data['lat'], data['lng']);
        markers.add(
          Marker(
            markerId: const MarkerId("driver"),
            position: driverPos!,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueAzure,
            ),
          ),
        );
      });
    });

    SocketService().listenTripAccepted((trip) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Driver accepted your ride 🚗")),
      );
    });
  }

  void requestRide() {
    SocketService().requestTrip({
      "pickup": "Current Location",
      "dropoff": "Destination",
      "fare": 2500,
      "riderName": "Axton Rider",
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: riderPos,
              zoom: 14,
            ),
            myLocationEnabled: true,
            markers: markers,
            onMapCreated: (c) => mapController = c,
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                padding: const EdgeInsets.all(18),
              ),
              onPressed: requestRide,
              child: const Text("REQUEST RIDE"),
            ),
          )
        ],
      ),
    );
  }
}
