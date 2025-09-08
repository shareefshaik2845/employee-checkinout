import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

import '../models/attendance_record.dart';
import '../services/local_storage_service.dart';
import '../services/location_service.dart';
import '../utils/dialogs.dart';
import '../widgets/attendance_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<AttendanceRecord> _records = [];
  bool _isLoading = false;
  bool _isCheckedIn = false;
  final String _employeeName = "Shaik shareef";

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    final records = await LocalStorageService.getRecords();
    setState(() {
      _records = records;
      if (_records.isNotEmpty) {
        _isCheckedIn = _records.first.type == 'Check-In';
      } else {
        _isCheckedIn = false;
      }
    });
  }

  Future<void> _handleCheckInOut(String type) async {
    setState(() => _isLoading = true);

    try {
      Position? position = await LocationService.getCurrentLocation();
      if (position == null) {
        Dialogs.showError(context, 'Location Error',
            'Unable to get your current location.');
        return;
      }

      String address = await LocationService.getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final record = AttendanceRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: type,
        dateTime: DateTime.now(),
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
      );

      await LocalStorageService.saveRecord(record);
      await _loadRecords();

      Dialogs.showSuccess(context, 'Success', '$type recorded successfully!');
    } catch (e) {
      Dialogs.showError(context, 'Error', 'Failed to record $type. Try again.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearAllRecords() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear All Records'),
        content: const Text(
            'Are you sure you want to clear all attendance records?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await LocalStorageService.clearRecords();
              await _loadRecords();
              Navigator.of(context).pop();
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Check-In'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _clearAllRecords,
            icon: const Icon(Icons.clear_all),
            tooltip: 'Clear All Records',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  _employeeName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  DateFormat('EEEE, MMMM d, y').format(DateTime.now()),
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          // Buttons
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        _isLoading || _isCheckedIn ? null : () => _handleCheckInOut('Check-In'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isLoading && !_isCheckedIn
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Check-In', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        _isLoading || !_isCheckedIn ? null : () => _handleCheckInOut('Check-Out'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isLoading && _isCheckedIn
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Check-Out',
                            style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),

          // History
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Text(
                  'Attendance History',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  '${_records.length} records',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: _records.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history,
                            size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          'No attendance records yet',
                          style: TextStyle(
                              fontSize: 18, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _records.length,
                    itemBuilder: (_, index) {
                      return AttendanceCard(record: _records[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}