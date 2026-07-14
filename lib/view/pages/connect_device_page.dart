import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial_plus/flutter_bluetooth_serial_plus.dart';
import 'package:permission_handler/permission_handler.dart'; 
import '../../data/notifier.dart';

class ConnectDevice extends StatefulWidget {
  const ConnectDevice({super.key});

  @override
  State<ConnectDevice> createState() => ConnectDeviceState();
}

class ConnectDeviceState extends State<ConnectDevice> {
  List<BluetoothDevice> devices = [];

  @override
  void initState() {
    super.initState();
    setupBluetooth();
  }

  Future<void> setupBluetooth() async {
    var status = await Permission.locationWhenInUse.request();
    
    if (status.isGranted) {
      await FlutterBluetoothSerial.instance.requestEnable();
      
      if (await FlutterBluetoothSerial.instance.isEnabled ?? false) {
        getPairedDevices();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Please enable Bluetooth to view devices.')),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location permission is required to list devices.')),
        );
      }
    }
  }

  void getPairedDevices() async {
    if (mounted) {
      setState(() {
        devices = []; 
      });
    }

    List<BluetoothDevice> pairedDevices = [];
    try {
      pairedDevices = await FlutterBluetoothSerial.instance.getBondedDevices();
    } catch (e) {
      print("Error retrieving paired devices: $e");
    }

    if (mounted) {
      setState(() {
        devices = pairedDevices;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Available Devices',
              style: TextStyle(
                fontSize: 20.0,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            IconButton(
              onPressed: () {
                setupBluetooth();
              }, 
              icon: Icon(Icons.refresh_rounded)
            ),
          ],
        ),
        Divider(),
        Expanded( 
          child: devices.isEmpty
            ? Center(child: Text('Scanning... Ensure Bluetooth is enabled and app has Location permission.')) 
            : ListView.builder(
                itemCount: devices.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(devices[index].name ?? "Unknown"),
                    subtitle: Text(devices[index].address),
                    onTap: () {
                      selectedDeviceNotifier.value = devices[index];
                      selectedPageNotifier.value = 1; 
                    },
                  );
                },
              ),
        ),
        Divider(),
        Text(
          'if your device is not shown please pair it first then scan again.',
          style: TextStyle(
            fontSize: 18.0,
            color: Theme.of(context).colorScheme.primary,
          ),
          )
      ],
    );
  }
}