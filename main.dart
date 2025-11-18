import 'package:flutter/material.dart';

void main() {
  runApp(const SmartHomeApp());
}

class SmartHomeApp extends StatelessWidget {
  const SmartHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Smart Home Dashboard",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        cardColor: Colors.white,
        brightness: Brightness.light,
        useMaterial3: true,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 16),
          titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}

// *********************************************************************
// MODEL
// *********************************************************************

class SmartDevice {
  String name;
  String type;
  String room;
  bool isOn;
  double value; // brightness or speed

  SmartDevice({
    required this.name,
    required this.type,
    required this.room,
    this.isOn = false,
    this.value = 50,
  });
}

// *********************************************************************
// DASHBOARD SCREEN
// *********************************************************************

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<SmartDevice> devices = [
    SmartDevice(name: "Living Room Light", type: "Light", room: "Living Room"),
    SmartDevice(name: "Bedroom Fan", type: "Fan", room: "Bedroom"),
    SmartDevice(name: "Air Conditioner", type: "AC", room: "Living Room"),
    SmartDevice(name: "Security Camera", type: "Camera", room: "Garage"),
  ];

  IconData getDeviceIcon(String type) {
    switch (type) {
      case "Light":
        return Icons.lightbulb_outline;
      case "Fan":
        return Icons.toys;
      case "AC":
        return Icons.ac_unit;
      case "Camera":
        return Icons.video_camera_front_outlined;
      default:
        return Icons.devices_other;
    }
  }

  // *********************************************************
  // ADD DEVICE DIALOG
  // *********************************************************
  void showAddDeviceDialog() {
    final nameController = TextEditingController();
    final roomController = TextEditingController();
    String selectedType = "Light";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add New Device"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Device Name"),
            ),
            DropdownButtonFormField<String>(
              value: selectedType,
              items: const [
                DropdownMenuItem(value: "Light", child: Text("Light")),
                DropdownMenuItem(value: "Fan", child: Text("Fan")),
                DropdownMenuItem(value: "AC", child: Text("Air Conditioner")),
                DropdownMenuItem(value: "Camera", child: Text("Security Camera")),
              ],
              onChanged: (val) => selectedType = val!,
              decoration: const InputDecoration(labelText: "Device Type"),
            ),
            TextField(
              controller: roomController,
              decoration: const InputDecoration(labelText: "Room Name"),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  roomController.text.isNotEmpty) {
                setState(() {
                  devices.add(SmartDevice(
                      name: nameController.text,
                      type: selectedType,
                      room: roomController.text));
                });
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          )
        ],
      ),
    );
  }

  // *********************************************************
  // UI
  // *********************************************************
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.menu),
        title: const Text("Smart Home Dashboard"),
        actions: const [
          CircleAvatar(
            backgroundImage: AssetImage("assets/profile.jpg"),
            radius: 18,
          ),
          SizedBox(width: 12)
        ],
      ),

      // **************************** GRID VIEW ****************************
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          itemCount: devices.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: screenWidth < 600 ? 2 : 4, // responsive
            childAspectRatio: 0.9,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final device = devices[index];

            return GestureDetector(
              onTapDown: (_) => setState(() {}),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DeviceDetailsScreen(
                      device: device,
                      icon: getDeviceIcon(device.type),
                      onUpdate: () => setState(() {}),
                    ),
                  ),
                );
              },
              child: AnimatedScale(
                scale: 1.0,
                duration: const Duration(milliseconds: 150),
                child: Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Icon(getDeviceIcon(device.type), size: 40),
                        Text(device.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold)),
                        Switch(
                          value: device.isOn,
                          onChanged: (val) {
                            setState(() => device.isOn = val);
                          },
                        ),
                        Text(
                          device.isOn ? "${device.type} is ON" : "${device.type} is OFF",
                          style: const TextStyle(fontSize: 14),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),

      // **************************** FAB ****************************
      floatingActionButton: FloatingActionButton(
        onPressed: showAddDeviceDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// *********************************************************************
// DEVICE DETAILS SCREEN
// *********************************************************************

class DeviceDetailsScreen extends StatefulWidget {
  final SmartDevice device;
  final IconData icon;
  final VoidCallback onUpdate;

  const DeviceDetailsScreen({
    super.key,
    required this.device,
    required this.icon,
    required this.onUpdate,
  });

  @override
  State<DeviceDetailsScreen> createState() => _DeviceDetailsScreenState();
}

class _DeviceDetailsScreenState extends State<DeviceDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.device.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            widget.onUpdate();
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(widget.icon, size: 120),
            const SizedBox(height: 20),
            Text(
              widget.device.isOn ? "Status: ON" : "Status: OFF",
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),

            // slider for brightness/speed
            Slider(
              value: widget.device.value,
              min: 0,
              max: 100,
              onChanged: widget.device.isOn
                  ? (val) => setState(() => widget.device.value = val)
                  : null,
            ),

            Text(
              "Value: ${widget.device.value.toInt()}",
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 20),

            SwitchListTile(
              value: widget.device.isOn,
              title: const Text("Power"),
              onChanged: (val) {
                setState(() => widget.device.isOn = val);
              },
            )
          ],
        ),
      ),
    );
  }
}
