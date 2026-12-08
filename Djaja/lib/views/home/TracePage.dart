

import 'package:flutter/material.dart';

class TracePage extends StatefulWidget {
  const TracePage({super.key});

  @override
  State<TracePage> createState() => _HomePageState();
}

class _HomePageState extends State<TracePage> {
  String message = "مرحبا بك!";

  void changeMessage() {
    setState(() {
      message = "ضغطت على الزر!";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مثال Flutter بسيط'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: changeMessage,
              child: const Text('ضغط هنا'),
            ),
          ],
        ),
      ),
    );
  }
}


















// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:permission_handler/permission_handler.dart';

// class TracePage extends StatefulWidget {
//   final double destLatitude;
//   final double destLongitude;

//   TracePage({required this.destLatitude, required this.destLongitude});

//   @override
//   _TracePageState createState() => _TracePageState();
// }

// class _TracePageState extends State<TracePage> {
//   GoogleMapController? mapController;
//   LatLng? currentPosition;
//   Set<Polyline> polylines = {};

//   @override
//   void initState() {
//     super.initState();
//     _checkPermissionAndFetchLocation();
//   }

//   Future<void> _checkPermissionAndFetchLocation() async {
//     var status = await Permission.location.status;
//     if (!status.isGranted) {
//       status = await Permission.location.request();
//       if (!status.isGranted) {
//         // Permission refusée, avertir l'utilisateur
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Permission de localisation refusée')),
//         );
//         return;
//       }
//     }
//     await _getCurrentLocation();
//   }

//   Future<void> _getCurrentLocation() async {
//     try {
//       Position position = await Geolocator.getCurrentPosition(
//           desiredAccuracy: LocationAccuracy.high);
//       setState(() {
//         currentPosition = LatLng(position.latitude, position.longitude);
//       });
//       _createPolyline();
//     } catch (e) {
//       print('Erreur lors de la récupération de la position : $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Impossible de récupérer la position')),
//       );
//     }
//   }

//   void _createPolyline() {
//     if (currentPosition == null) return;

//     setState(() {
//       polylines = {
//         Polyline(
//           polylineId: PolylineId('route'),
//           visible: true,
//           points: [currentPosition!, LatLng(widget.destLatitude, widget.destLongitude)],
//           color: Colors.red,
//           width: 5,
//         ),
//       };
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Trace Chemin")),
//       body: currentPosition == null
//           ? Center(child: CircularProgressIndicator())
//           : GoogleMap(
//               initialCameraPosition: CameraPosition(
//                 target: currentPosition!,
//                 zoom: 12,
//               ),
//               polylines: polylines,
//               markers: {
//                 Marker(
//                   markerId: MarkerId("current"),
//                   position: currentPosition!,
//                   infoWindow: InfoWindow(title: "Ma position"),
//                 ),
//                 Marker(
//                   markerId: MarkerId("destination"),
//                   position: LatLng(widget.destLatitude, widget.destLongitude),
//                   infoWindow: InfoWindow(title: "Destination"),
//                 ),
//               },
//               onMapCreated: (controller) {
//                 mapController = controller;
//               },
//               myLocationEnabled: true,
//               myLocationButtonEnabled: true,
//             ),
//     );
//   }
// }
