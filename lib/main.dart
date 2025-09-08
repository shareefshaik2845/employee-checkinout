// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:intl/intl.dart';
// import 'dart:convert';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'dart:async';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Employee Check-In App',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//       ),
//       home: const HomeScreen(),
//       debugShowCheckedModeBanner: false,
//     );
//   }
// }

// // Model class for Check-In/Check-Out records
// class AttendanceRecord {
//   final String id;
//   final String type; // 'check-in' or 'check-out'
//   final DateTime dateTime;
//   final double latitude;
//   final double longitude;
//   final String address;

//   AttendanceRecord({
//     required this.id,
//     required this.type,
//     required this.dateTime,
//     required this.latitude,
//     required this.longitude,
//     required this.address,
//   });

//   // Convert to JSON
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'type': type,
//       'dateTime': dateTime.toIso8601String(),
//       'latitude': latitude,
//       'longitude': longitude,
//       'address': address,
//     };
//   }

//   // Create from JSON
//   factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
//     return AttendanceRecord(
//       id: json['id'],
//       type: json['type'],
//       dateTime: DateTime.parse(json['dateTime']),
//       latitude: json['latitude'],
//       longitude: json['longitude'],
//       address: json['address'],
//     );
//   }
// }

// // Local Storage Service
// class LocalStorageService {
//   static const String _key = 'attendance_records';

//   // Save records to SharedPreferences
//   static Future<void> saveRecord(AttendanceRecord record) async {
//     final prefs = await SharedPreferences.getInstance();
//     List<String> records = prefs.getStringList(_key) ?? [];
    
//     records.add(jsonEncode(record.toJson()));
//     await prefs.setStringList(_key, records);
//   }

//   // Get all records from SharedPreferences
//   static Future<List<AttendanceRecord>> getRecords() async {
//     final prefs = await SharedPreferences.getInstance();
//     List<String> records = prefs.getStringList(_key) ?? [];
    
//     return records
//         .map((record) => AttendanceRecord.fromJson(jsonDecode(record)))
//         .toList()
//         ..sort((a, b) => b.dateTime.compareTo(a.dateTime)); // Sort by latest first
//   }

//   // Clear all records
//   static Future<void> clearRecords() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_key);
//   }
// }

// // Location Service
// class LocationService {
//   // Check and request location permissions
//   static Future<bool> checkLocationPermission() async {
//     LocationPermission permission = await Geolocator.checkPermission();
    
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//     }
    
//     if (permission == LocationPermission.deniedForever) {
//       return false;
//     }
    
//     return permission == LocationPermission.whileInUse ||
//            permission == LocationPermission.always;
//   }

//   // Get current location
//   static Future<Position?> getCurrentLocation() async {
//     try {
//       bool hasPermission = await checkLocationPermission();
//       if (!hasPermission) return null;

//       bool isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!isLocationServiceEnabled) return null;

//       return await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//         timeLimit: const Duration(seconds: 10),
//       );
//     } catch (e) {
//       print('Error getting location: $e');
//       return null;
//     }
//   }

//   // Get address from coordinates
//   static Future<String> getAddressFromCoordinates(double latitude, double longitude) async {
//     try {
//       List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
//       if (placemarks.isNotEmpty) {
//         Placemark place = placemarks[0];
//         return '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
//       }
//     } catch (e) {
//       print('Error getting address: $e');
//     }
//     return 'Address not available';
//   }
// }

// // Home Screen
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   List<AttendanceRecord> _records = [];
//   bool _isLoading = false;
//   final String _employeeName = "John Doe"; // You can make this dynamic

//   final Completer<GoogleMapController> _controller = Completer();

//   static const CameraPosition _initialCameraPosition = CameraPosition(
//     target: LatLng(37.42796133580664, -122.085749655962),
//     zoom: 14.4746,
//   );

//   @override
//   void initState() {
//     super.initState();
//     _loadRecords();
//   }

//   // Load saved records
//   Future<void> _loadRecords() async {
//     final records = await LocalStorageService.getRecords();
//     setState(() {
//       _records = records;
//     });
//   }

//   // Handle Check-In or Check-Out
//   Future<void> _handleCheckInOut(String type) async {
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       // Get current location
//       Position? position = await LocationService.getCurrentLocation();
      
//       if (position == null) {
//         _showErrorDialog('Location Error', 'Unable to get your current location. Please check your location settings and permissions.');
//         return;
//       }

//       // Get address from coordinates
//       String address = await LocationService.getAddressFromCoordinates(
//         position.latitude, 
//         position.longitude
//       );

//       // Create record
//       AttendanceRecord record = AttendanceRecord(
//         id: DateTime.now().millisecondsSinceEpoch.toString(),
//         type: type,
//         dateTime: DateTime.now(),
//         latitude: position.latitude,
//         longitude: position.longitude,
//         address: address,
//       );

//       // Save record
//       await LocalStorageService.saveRecord(record);

//       // Reload records
//       await _loadRecords();

//       // Show success message
//       _showSuccessDialog('Success', '$type recorded successfully!');

//     } catch (e) {
//       _showErrorDialog('Error', 'Failed to record $type. Please try again.');
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   // Show success dialog
//   void _showSuccessDialog(String title, String message) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text(title),
//           content: Text(message),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('OK'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   // Show error dialog
//   void _showErrorDialog(String title, String message) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text(title),
//           content: Text(message),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('OK'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   // Clear all records
//   void _clearAllRecords() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('Clear All Records'),
//           content: const Text('Are you sure you want to clear all attendance records?'),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('Cancel'),
//             ),
//             TextButton(
//               onPressed: () async {
//                 await LocalStorageService.clearRecords();
//                 await _loadRecords();
//                 Navigator.of(context).pop();
//               },
//               child: const Text('Clear', style: TextStyle(color: Colors.red)),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Employee Check-In'),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             onPressed: _clearAllRecords,
//             icon: const Icon(Icons.clear_all),
//             tooltip: 'Clear All Records',
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           // Header with employee name
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: Colors.blue.shade50,
//               border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
//             ),
//             child: Column(
//               children: [
//                 const CircleAvatar(
//                   radius: 40,
//                   backgroundColor: Colors.blue,
//                   child: Icon(Icons.person, size: 40, color: Colors.white),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(
//                   _employeeName,
//                   style: const TextStyle(
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.blue,
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Text(
//                   DateFormat('EEEE, MMMM d, y').format(DateTime.now()),
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.grey.shade600,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Check-In and Check-Out buttons
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: _isLoading ? null : () => _handleCheckInOut('Check-In'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(vertical: 15),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                     child: _isLoading
//                         ? const SizedBox(
//                             width: 20,
//                             height: 20,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                             ),
//                           )
//                         : const Text('Check-In', style: TextStyle(fontSize: 18)),
//                   ),
//                 ),
//                 const SizedBox(width: 15),
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: _isLoading ? null : () => _handleCheckInOut('Check-Out'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red,
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(vertical: 15),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                     child: _isLoading
//                         ? const SizedBox(
//                             width: 20,
//                             height: 20,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                             ),
//                           )
//                         : const Text('Check-Out', style: TextStyle(fontSize: 18)),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Map
//           Expanded(
//             child: GoogleMap(
//               initialCameraPosition: _initialCameraPosition,
//               onMapCreated: (GoogleMapController controller) {
//                 _controller.complete(controller);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Employee Check-In App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
