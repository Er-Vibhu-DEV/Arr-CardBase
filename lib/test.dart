// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:flutter_switch/flutter_switch.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../Cards_Insert_Box./Group_Insert_Box.dart';
// import '../../Cards_Insert_Box./Universal_Insert_Box.dart';
// import '../../MQTT_STRUCTURE/MQTT_SETUP.dart';
// import '../../Main_Screens/list_screen.dart';
// import '../../Spaces/Spaces_Screen.dart';
// import '../../Devices_Structure/Devices_Structure_Json.dart';
// import '../../tab_selector/Tab_selector.dart';
// import '../../utils/global_controller.dart';
// import '../On_Tap_Function/Handle_Tap.dart';
// import '../menu.dart';
//
// class CardRoomsAccess extends StatefulWidget {
//   final String roomName;
//   final String appBarTitle;
//   const CardRoomsAccess({
//     super.key,
//     required this.roomName,
//     required this.appBarTitle,
//   });
//
//   @override
//   State<CardRoomsAccess> createState() => _CardRoomsAccessState();
// }
//
// class _CardRoomsAccessState extends State<CardRoomsAccess> {
//   final Map<String, String> deviceIconSvgMapping = {
//     'Dimmer': 'assets/icons/Card_Icons/ListDimmer.svg',
//     'SubNode Supply': 'assets/icons/Card_Icons/ListSubnode.svg',
//     'Strip Light': 'assets/icons/Card_Icons/ListStrip.svg',
//     'Relay': 'assets/icons/Card_Icons/ListRelay.svg',
//     'Group Strip': 'assets/icons/Card_Icons/ListGroupStrip.svg',
//     'Group Light': 'assets/icons/Card_Icons/ListGroupLight.svg',
//     'SMPS' : 'assets/icons/Card_Icons/ListStrip.svg',
//
//   };
//   int getDefaultBrightness(String type) {
//     switch(type) {
//       case 'Dimmer': return 50;
//       case 'Exhaust': return 2;
//       case 'Fan': return 4;
//       case 'SubNode Supply':
//       case 'Strip Light': return 128;
//       default: return 100;
//     }
//   }
//   late List<Device> _devices = [];
//   late Map<String, bool> _deviceStates = {};
//   bool _showDevices = true;
//   String? _selectedCategory;
//   List<Device> get filteredDevices =>
//       _devices.where((d) => d.roomName == widget.roomName).toList();
//
//
//   @override
//   void initState() {
//     super.initState();
//     SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
//     _loadDevices();
//     deviceRefreshNotifier.addListener(() {
//       if (deviceRefreshNotifier.value) {
//         _loadDevices();
//         deviceRefreshNotifier.value = false;
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     SystemChrome.setPreferredOrientations([
//       DeviceOrientation.portraitUp,
//       DeviceOrientation.portraitDown,
//       DeviceOrientation.landscapeLeft,
//       DeviceOrientation.landscapeRight,
//     ]);
//     super.dispose();
//   }
//
//   Future<void> _refreshDevices() async {
//     print('🔄 Refreshing devices...');
//     await _loadDevices();
//     print('✅ Devices updated!');
//
//     for (var device in _devices) {
//       print(
//         '📱 Device Location: ${device.location}, Room: ${device.roomName}, Element: ${device.element}',
//       );
//     }
//   }
//
//   Future<void> _loadDevices() async {
//     final prefs = await SharedPreferences.getInstance();
//     final List<String>? savedDevices = prefs.getStringList('saved_devices');
//     final List<String> savedDeviceIDs = prefs.getStringList('deviceId') ?? [];
//
//     if (savedDevices == null || savedDevices.isEmpty) {
//       print("⚠️ No saved devices found.");
//       return;
//     }
//
//     List<Device> loaded = [];
//     Map<String, bool> loadedStates = {};
//
//     for (String item in savedDevices) {
//       try {
//         final Map<String, dynamic> json = jsonDecode(item);
//
//         // ✅ Get deviceId (from JSON or fallback list)
//         String deviceId = (json['deviceId'] ?? '').toString();
//         if (deviceId.isEmpty && savedDeviceIDs.isNotEmpty) {
//           // Try matching by device name in case it was stored separately
//           String? matchedId = savedDeviceIDs.firstWhere(
//                 (id) => id.contains(json['location'] ?? ''),
//             orElse: () => '',
//           );
//           deviceId = matchedId;
//         }
//
//         final String roomName = (json['roomName'] ?? '').toString();
//         final String topic = (json['topic'] ?? prefs.getString('saved_topic_$roomName') ?? '').toString();
//         final String subscribeTopic = (json['subscribeTopic'] ?? prefs.getString('saved_subscribeTopic_$roomName') ?? '').toString();
//
//         if (deviceId.isEmpty) {
//           print("⚠️ Skipping device '${json['name']}' → Missing deviceId");
//           continue;
//         }
//
//         final String icon = (json['icon'] ?? json['icon'] ?? 'default').toString();
//
//         bool storedIsOn = prefs.getBool('${deviceId}_isOn') ?? false;
//
//         if (json.containsKey('isOn')) {
//           storedIsOn = json['isOn'] == true;
//         }
//
//         final device = Device(
//           deviceId: deviceId,
//           location: json['location']?.toString() ?? '',
//           listItemName: json['listItemName']?.toString() ?? '',
//           element: json['element']?.toString() ?? '',
//           roomName: roomName,
//           icon: icon,
//           topic: topic,
//           subscribeTopic: subscribeTopic,
//           isOn: storedIsOn,   // <-- FIXED
//           brightness: json['brightness']?.toInt() ?? getDefaultBrightness(json['listItemName']?.toString() ?? ''),
//         );
//
//         loaded.add(device);
//         loadedStates[device.deviceId] = device.isOn;
//
//       } catch (e) {
//         print("❌ JSON error while loading device: $e");
//       }
//     }
//
//     // ✅ Update state
//     if (!mounted) return;
//     setState(() {
//       _devices = loaded;
//       _deviceStates = loadedStates;
//     });
//
//     print("📂 Loaded devices: ${loaded.length}");
//     for (var d in loaded) {
//       print("🔹Device ID: ${d.deviceId} | ${d.location} | topic: ${d.topic} | Room: ${d.roomName} | subscribe: ${d.subscribeTopic}");
//     }
//   }
//
//   void _saveDevices() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//
//     List<String> encoded =
//     _devices
//         .map(
//           (d) => jsonEncode({
//         'deviceId' : d.deviceId,
//         'location': d.location,
//         'listItemName': d.listItemName,
//         'topic': d.topic,
//         'isOn' : d.isOn,
//         'subscribeTopic': d.subscribeTopic,
//         'element': d.element,
//         'roomName': d.roomName,
//         'icon': d.icon,
//         'brightness' : d.brightness,
//       }),
//     )
//         .toSet()
//         .toList();
//
//     await prefs.setStringList('saved_devices', encoded);
//   }
//
//   Future<void> _saveStateForDevice(Device device, {int? brightness, bool? isOn}) async {
//     final prefs = await SharedPreferences.getInstance();
//     final savedDevices = prefs.getStringList('saved_devices') ?? [];
//
//     final updatedDevices = savedDevices.map((deviceStr) {
//       final jsonMap = jsonDecode(deviceStr);
//       if (jsonMap['deviceId'] == device.deviceId) {
//         if (brightness != null) jsonMap['brightness'] = brightness;
//         if (isOn != null) jsonMap['isOn'] = isOn;
//         jsonMap['location'] = device.location;
//         jsonMap['roomName'] = device.roomName;
//         jsonMap['element'] = device.element;
//       }
//       return jsonEncode(jsonMap);
//     }).toList();
//
//     await prefs.setStringList('saved_devices', updatedDevices);
//   }
//
//   Future<void> _deleteDevice(int index) async {
//     if (index < 0 || index >= _devices.length) return;
//
//     final deviceToDelete = _devices[index];
//
//     showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//         title: const Text("Delete Device"),
//         content: Text(
//           "Are you sure you want to delete ${deviceToDelete.deviceId}?",
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           TextButton(
//             onPressed: () async {
//               Navigator.pop(context); // Close the dialog first
//
//               SharedPreferences prefs =
//               await SharedPreferences.getInstance();
//
//               setState(() {
//                 _deviceStates.remove(deviceToDelete.deviceId);
//                 _devices.removeAt(index);
//               });
//
//               // Save updated devices list
//               _saveDevices(); // ✅ this will handle deduplication too
//
//               // Load current topic/room/subscribe lists
//               List<String> savedTopics =
//                   prefs.getStringList('saved_topics') ?? [];
//               List<String> savedSubscribeTopics =
//                   prefs.getStringList('saved_subscribeTopics') ?? [];
//               List<String> savedRooms =
//                   prefs.getStringList('saved_rooms') ?? [];
//
//               // If no other device uses this topic/room/subscribeTopic, remove it
//               bool topicStillUsed = _devices.any(
//                     (d) => d.topic == deviceToDelete.topic,
//               );
//               bool subscribeStillUsed = _devices.any(
//                     (d) => d.subscribeTopic == deviceToDelete.subscribeTopic,
//               );
//               bool roomStillUsed = _devices.any(
//                     (d) => d.roomName == deviceToDelete.roomName,
//               );
//
//               if (!topicStillUsed && deviceToDelete.topic.isNotEmpty) {
//                 savedTopics.remove(deviceToDelete.topic);
//                 await prefs.setStringList('saved_topics', savedTopics);
//               }
//
//               if (!subscribeStillUsed &&
//                   deviceToDelete.subscribeTopic.isNotEmpty) {
//                 savedSubscribeTopics.remove(deviceToDelete.subscribeTopic);
//                 await prefs.setStringList(
//                   'saved_subscribeTopics',
//                   savedSubscribeTopics,
//                 );
//               }
//
//               if (!roomStillUsed && deviceToDelete.roomName.isNotEmpty) {
//                 savedRooms.remove(deviceToDelete.roomName);
//                 await prefs.setStringList('saved_rooms', savedRooms);
//               }
//
//               // Remove saved state
//               await prefs.remove('${deviceToDelete.deviceId}_isOn');
//             },
//             child: const Text(
//               "Delete",
//               style: TextStyle(color: Colors.red),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showOptions() {
//     showModalBottomSheet(
//       context: context,
//       builder: (BuildContext bottomSheetContext) {
//         return ListScreen(
//           onItemSelected: (selectedOption) async {
//             Navigator.pop(bottomSheetContext);
//             await Future.delayed(const Duration(milliseconds: 100));
//
//             List<String> predefinedDevices = [
//               'SMPS',
//               'Dimmer',
//               'SubNode Supply',
//               'Strip Light',
//               'Fan',
//               'AC',
//               'Curtains',
//               'Exhaust',
//               'Relay',
//               'Sensor',
//             ];
//
//
//             if (['Group Strip', 'Group Light'].contains(selectedOption)) {
//               await showGroupDataDialog(
//                 context: context,
//                 selectedOption: selectedOption,
//                 roomName: widget.roomName,
//                 updateTopicsCallback: _updateTopics,
//                 updateGridCallback: _addDevice,
//               );
//             }
//
//             else if (predefinedDevices.contains(selectedOption)) {
//               await _addDeviceToRoom(selectedOption);
//             }
//
//           },
//         );
//       },
//     );
//   }
//
//   Future<void> _addDeviceToRoom(String selectedOption) async {
//     Device? newDevice = await universalInsertBox(
//       context: context,
//       selectedOption: selectedOption,
//       roomName: widget.roomName,
//       updateTopicsCallback: _updateTopics,
//       updateGridCallback: (Device device) {
//         _addDevice(device);
//       },
//     );
//
//     if (newDevice != null) {
//       setState(() {
//         _deviceStates[newDevice.deviceId] = false;
//       });
//     }
//   }
//
//   void _updateTopics(String newTopic) {}
//
//   void _addDevice(Device newDevice) {
//     setState(() {
//       bool exists = _devices.any(
//             (d) =>
//         d.deviceId == newDevice.deviceId &&
//             d.listItemName == newDevice.listItemName,
//       );
//       if (exists) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text("⚠️ Device '${newDevice.deviceId}' already exists!!"),
//             backgroundColor: Colors.red,
//           ),
//         );
//         return;
//       }
//
//       _devices.add(newDevice);
//       _saveDevices();
//     });
//   }
//
//   void _handleDeviceTap(BuildContext context, Device device, int index) {
//     handleDeviceTap(
//       context: context,
//       device: device,
//       index: index,
//       devices: _devices,
//       deviceStates: _deviceStates,
//       setState: setState,
//       saveDevices: _saveDevices,
//     );
//   }
//
//   Future<String?> getRoomTopic(String roomName) async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString('saved_topic_$roomName');
//   }
//
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     final mqttService = Provider.of<MQTTService>(context);
//
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         title: Text(
//           widget.appBarTitle,
//           style: const TextStyle(color: Colors.white),
//         ),
//         leading: IconButton(
//           onPressed: () => Navigator.pop(context),
//           icon: const Icon(
//             Icons.arrow_back_ios_new_rounded,
//             color: Colors.white,
//           ),
//         ),
//         backgroundColor: Colors.black,
//         centerTitle: true,
//
//         actions: [
//           if (_showDevices)
//             RotatingSettingsMenu(
//               isConnected: mqttService.isConnected,
//               onAdd: _showOptions,
//             ),
//         ],
//       ),
//
//       body: Stack(
//         children: [
//           // Main content
//           Column(
//             children: [
//               TabSelector(
//                 showDevices: _showDevices,
//                 onTabChanged: (bool isDevices) {
//                   setState(() {
//                     _showDevices = isDevices;
//                   });
//                 },
//               ),
//               Expanded(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(
//                     vertical: 10,
//                     horizontal: 4,
//                   ),
//                   child: AnimatedSwitcher(
//                     duration: const Duration(milliseconds: 300),
//                     transitionBuilder:
//                         (child, animation) =>
//                         FadeTransition(opacity: animation, child: child),
//                     child:
//                     _showDevices
//                         ? Column(
//                       children: [
//                         if (filteredDevices.isNotEmpty) ...[
//                           _buildFilterBar(),
//                           const SizedBox(height: 20),
//                         ],
//                         Expanded(
//                           child:
//                           filteredDevices.isEmpty
//                               ? const Center(
//                             child: Text(
//                               "No Devices Added",
//                               style: TextStyle(
//                                 color: Colors.white,
//                               ),
//                             ),
//                           )
//                               : RefreshIndicator(
//                             onRefresh: _refreshDevices,
//                             child: ListView(
//                               children:
//                               _buildGroupedDeviceSections(),
//                             ),
//                           ),
//                         ),
//                       ],
//                     )
//                         : Column(
//                       children: [Expanded(child: _buildSpacesBody())],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//
//           if (!mqttService.isConnected)
//             Container(
//               color: Colors.black.withOpacity(0.7),
//               child: const Center(
//                 child: Text(
//                   "Broker/Wi-Fi Is Out Of Service!!",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSpacesBody() {
//     return SpacesBody(roomName: widget.roomName);
//   }
//
//   Widget _buildFilterBar() {
//     final Map<String, bool Function(Device)> categoryConditions = {
//       "Subnode Supply": (d) => d.listItemName == "SubNode Supply",
//       "Strip Light": (d) => d.listItemName == "Strip Light",
//       "Group Strip": (d) => d.listItemName == "Group Strip",
//       "Group Light": (d) => d.listItemName == "Group Light",
//       "Relays": (d) => d.listItemName == "Relay" ,
//       "Dimmer": (d) => d.listItemName == "Dimmer",
//       "SMPS": (d) => d.listItemName == "SMPS",
//       "Others": (d) => false,
//     };
//
//     final Map<String, String> displayNames = {
//       "Subnode Supply": "Light",
//       "SMPS" : "SMPS",
//       "Strip Light": "Strip Light",
//       "Relays": "Relay",
//       "Dimmer": "Dimmer",
//       "Group Light": "Group Light",
//       "Group Strip": "Group Strip",
//       "Sensor": "Sensor",
//       "Others": "Others",
//     };
//
//     // Show only categories with devices
//     final List<String> activeCategories = [];
//     for (var entry in categoryConditions.entries) {
//       if (filteredDevices.any(entry.value)) {
//         activeCategories.add(entry.key);
//       }
//     }
//     activeCategories.insert(0, "All");
//
//     return SizedBox(
//       height: 40,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         padding: const EdgeInsets.symmetric(horizontal: 8),
//         itemCount: activeCategories.length,
//         itemBuilder: (context, index) {
//           final category = activeCategories[index];
//           final isSelected =
//               _selectedCategory == category ||
//                   (_selectedCategory == null && category == "All");
//
//           return Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 5),
//             child: ChoiceChip(
//               label: Text(
//                 category == "All"
//                     ? "All"
//                     : (displayNames[category] ?? category),
//                 style: const TextStyle(color: Colors.white),
//               ),
//               selected: isSelected,
//               selectedColor: Colors.blue[500],
//               side: BorderSide.none,
//               backgroundColor: const Color(0xFF1E1E1E),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               showCheckmark: false,
//               onSelected: (_) {
//                 setState(() {
//                   _selectedCategory = category == "All" ? null : category;
//                 });
//               },
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   List<Widget> _buildGroupedDeviceSections() {
//     // Display names (UI labels)
//     final Map<String, String> displayNames = {
//       "Subnode Supply": "Light",
//       "Strip Light": "Strip Light",
//       "Relays": "Relay",
//       "Dimmer": "Dimmer",
//       "SMPS": "SMPS",
//       "Group Light": "Group Light",
//       "Group Strip": "Group Strip",
//       "Others": "Others",
//     };
//
//     // Groups
//     final Map<String, List<Device>> groupedDevices = {
//       "Subnode Supply": [],
//       "Strip Light": [],
//       "Relays": [],
//       "Dimmer": [],
//       "SMPS": [],
//       "Group Light": [],
//       "Group Strip": [],
//       "Others": [],
//     };
//
//     bool isGroupDevice(String name) => name.toLowerCase().startsWith("group");
//
//     // --- GROUPING LOGIC ---
//     for (var device in filteredDevices) {
//       final type = device.listItemName;
//
//       if (type == "SubNode Supply") {
//         groupedDevices["Subnode Supply"]!.add(device);
//       } else if (type == "Strip Light") {
//         groupedDevices["Strip Light"]!.add(device);
//       } else if (type == "Relay") {
//         groupedDevices["Relays"]!.add(device);
//       } else if (type == "Dimmer") {
//         groupedDevices["Dimmer"]!.add(device);
//       } else if (type == "SMPS") {
//         groupedDevices["SMPS"]!.add(device);
//       } else if (isGroupDevice(type)) {
//         // auto map
//         if (type.contains("Strip")) {
//           groupedDevices["Group Strip"]!.add(device);
//         } else {
//           groupedDevices["Group Light"]!.add(device);
//         }
//       } else {
//         groupedDevices["Others"]!.add(device);
//       }
//     }
//
//     // --- FILTER CATEGORY SELECTED ---
//     if (_selectedCategory != null) {
//       groupedDevices.removeWhere((key, value) => key != _selectedCategory);
//     }
//
//     // --- BUILD UI SECTIONS ---
//     List<Widget> sections = [];
//
//     groupedDevices.forEach((category, devices) {
//       if (devices.isEmpty) return;
//
//       sections.add(
//         Padding(
//           padding: const EdgeInsets.only(bottom: 5),
//           child: Row(
//             children: [
//               Container(
//                 margin: const EdgeInsets.only(left: 3, bottom: 10),
//                 child: Text(
//                   displayNames[category] ?? category,
//                   style: const TextStyle(
//                     fontSize: 18,
//                     color: Colors.white,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//
//       sections.add(
//         Padding(
//           padding: const EdgeInsets.only(left: 8),
//           child: GridView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: devices.length,
//             gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 2,
//               crossAxisSpacing: 20,
//               mainAxisSpacing: 20,
//               childAspectRatio: 1.19,
//             ),
//             itemBuilder: (context, index) {
//               final device = devices[index];
//               final bool isOn = _deviceStates[device.deviceId] ?? false;
//
//               return TweenAnimationBuilder<Offset>(
//                 duration: const Duration(milliseconds: 400),
//                 tween: Tween<Offset>(
//                   begin: const Offset(0, 0.3),
//                   end: Offset.zero,
//                 ),
//                 builder: (context, offset, child) {
//                   return Transform.translate(
//                     offset: offset,
//                     child: AnimatedOpacity(
//                       duration: const Duration(milliseconds: 400),
//                       opacity: 1.0,
//                       child: Card(
//                         color: const Color(0xFF131313),
//                         elevation: 2,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: InkWell(
//                           onTap: () => _handleDeviceTap(
//                             context,
//                             device,
//                             _devices.indexOf(device),
//                           ),
//                           borderRadius: BorderRadius.circular(20),
//                           child: _devicesCardBuild(
//                             context: context,
//                             device: device,
//                             isOn: isOn,
//                             index: _devices.indexOf(device),
//                             deviceStates: _deviceStates,
//                             onDelete: _deleteDevice,
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               );
//             },
//           ),
//         ),
//       );
//
//       sections.add(const SizedBox(height: 30));
//     });
//
//     return sections;
//   }
//
//   Widget _devicesCardBuild({required BuildContext context, required Device device, required bool isOn, required int index, required Map<String, bool> deviceStates, required void Function(int) onDelete,}) {
//     return GestureDetector(
//       onLongPress: () => onDelete(index),
//       child: Material(
//         borderRadius: BorderRadius.circular(10),
//         color: Colors.transparent,
//         child: Padding(
//           padding: const EdgeInsets.only(left: 12, top: 12, bottom: 10, right: 8),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Builder(
//                 builder: (context) {
//                   final iconPath = deviceIconSvgMapping[device.listItemName];
//                   final bool isDeviceOn = deviceStates[device.deviceId] ?? false;
//                   final deviceType = device.listItemName;
//
//                   final String type = device.listItemName.toLowerCase();
//                   final bool hideSwitch =
//                       type.contains("relay") ||
//                           type.contains("subnode supply") ||
//                           type.contains("strip light");
//
//
//
//
//                   return Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       // DEVICE ICON
//                       iconPath != null
//                           ? SizedBox(
//                         width: 50,
//                         height: 40,
//                         child: FittedBox(
//                           fit: BoxFit.contain,
//                           child: SvgPicture.asset(
//                             !isDeviceOn && deviceType == 'Dimmer'
//                                 ? 'assets/icons/Off_State_Icons/Dimmer.svg'
//                                 : !isDeviceOn &&
//                                 deviceType == 'Relay'
//                                 ? 'assets/icons/Off_State_Icons/Relay.svg'
//                                 : iconPath,
//                             width: 24,
//                             height: 24,
//                             colorFilter: (!isDeviceOn &&
//                                 deviceType != 'Dimmer' &&
//                                 deviceType != 'Relay')
//                                 ? const ColorFilter.mode(
//                               Color(0xFF666666),
//                               BlendMode.srcIn,
//                             )
//                                 : null,
//                           ),
//                         ),
//                       )
//                           : Icon(
//                         Icons.device_unknown,
//                         size: 30,
//                         color: isDeviceOn ? null : Colors.grey,
//                       ),
//
//                       const SizedBox(width: 7),
//
//
//
//
//
//                       if(hideSwitch )
//                         Flexible(
//                           child: Padding(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 8,
//                               vertical: 5,
//                             ),
//                             child: Container(
//                               width: 50.0,
//                               height: 30.0,
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                   color: isOn
//                                       ? Colors.blue
//                                       : const Color(0xFF666666),
//                                   width: 2,
//                                 ),
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: ClipRRect(
//                                 borderRadius: BorderRadius.circular(20),
//                                 child: FlutterSwitch(
//                                   width: 50.0,
//                                   height: 30.0,
//                                   toggleSize: 26.0,
//                                   value:
//                                   _deviceStates[device.deviceId] ?? false,
//                                   borderRadius: 20.0,
//                                   padding: 0.0,
//                                   activeColor: const Color(0xFF00A1F1),
//                                   inactiveColor: Colors.white,
//                                   activeToggleColor: Colors.white,
//                                   inactiveToggleColor:
//                                   const Color(0xFF444444),
//                                   onToggle: (bool value) {
//                                     // 1️⃣ FAST UI UPDATE — no waiting
//                                     setState(() {
//                                       _deviceStates[device.deviceId] = value;
//                                     });
//
//                                     // 2️⃣ Run the heavy code AFTER UI frame — prevents lag
//                                     Future.microtask(() async {
//                                       final prefs = await SharedPreferences.getInstance();
//
//                                       // Save ON/OFF state quickly
//                                       await prefs.setBool('${device.deviceId}_isOn', value);
//
//                                       // Load JSON of this device (lightweight)
//                                       final saved = prefs.getStringList('saved_devices') ?? [];
//                                       final jsonStr = saved.firstWhere(
//                                             (d) => jsonDecode(d)['deviceId'] == device.deviceId,
//                                         orElse: () => '{}',
//                                       );
//                                       final json = jsonDecode(jsonStr);
//
//                                       int brightness = json['brightness'] ?? 128;
//                                       String elementId = device.element;
//                                       final mqtt = Provider.of<MQTTService>(context, listen: false);
//                                       final listItem = device.listItemName.toLowerCase();
//
//                                       // 3️⃣ DEVICE TYPE HANDLING (ASYNC, NON-BLOCKING)
//
//                                       // RELAY
//                                       if (listItem == "relay") {
//                                         final ids = elementId
//                                             .split(',')
//                                             .map((e) => e.trim())
//                                             .where((e) => e.isNotEmpty)
//                                             .toList();
//
//                                         for (final id in ids) {
//                                           final msg = value
//                                               ? '#*2*$id*2*1*#'
//                                               : '#*2*$id*2*0*#';
//
//                                           if (mqtt.isConnected) {
//                                             mqtt.publish(device.topic, msg);
//                                           }
//                                           await Future.delayed(const Duration(milliseconds: 10));
//                                         }
//                                       }
//
//                                       // SMPS
//                                       else if (listItem == 'smps') {
//                                         final ids = elementId.split(',');
//                                         if (ids.length >= 2) {
//                                           final relayId = ids[0].trim();
//                                           final stripId = ids[1].trim();
//
//                                           final relay = '#*2*$relayId*2*${value ? 1 : 0}*#';
//                                           final strip = '#*2*$stripId*2*${value ? brightness : 0}*#';
//
//                                           if (mqtt.isConnected) {
//                                             if (value) {
//                                               mqtt.publish(device.topic, relay);
//                                               await Future.delayed(const Duration(seconds: 2));
//                                               mqtt.publish(device.topic, strip);
//                                             } else {
//                                               mqtt.publish(device.topic, strip);
//                                               await Future.delayed(const Duration(seconds: 2));
//                                               mqtt.publish(device.topic, relay);
//                                             }
//                                           }
//                                         }
//                                       }
//
//                                       // DIMMER / STRIP / SUBNODE / GROUP
//                                       else {
//                                         final msg = value
//                                             ? '#*2*$elementId*2*$brightness*#'
//                                             : '#*2*$elementId*2*0*#';
//
//                                         if (mqtt.isConnected) {
//                                           mqtt.publish(device.topic, msg);
//                                         }
//                                       }
//
//                                       // 4️⃣ Notify listeners
//                                       deviceRefreshNotifier.value = !deviceRefreshNotifier.value;
//
//                                       // 5️⃣ Save updated JSON
//                                       await _saveStateForDevice(device, brightness: brightness, isOn: value);
//                                     });
//                                   },
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                     ],
//                   );
//                 },
//               ),
//
//               const SizedBox(height: 5),
//
//               Column(
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Text(
//                           device.location,
//                           style: const TextStyle(
//                             fontSize: 18,
//                             color: Colors.white,
//                             fontWeight: FontWeight.w700,
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                           maxLines: 1,
//                         ),
//                       ),
//                     ],
//                   ),
//
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         isOn ? "On" : "Off",
//                         style: TextStyle(
//                           fontSize: 16,
//                           color: isOn ? Colors.blue : Colors.grey[600],
//                         ),
//                       ),
//
//                       // BRIGHTNESS DISPLAY
//                       if (isOn)
//                         FutureBuilder<List<String>>(
//                           future: SharedPreferences.getInstance().then(
//                                   (p) => p.getStringList('saved_devices') ?? []),
//                           builder: (context, snapshot) {
//                             if (!snapshot.hasData) {
//                               return const SizedBox.shrink();
//                             }
//
//                             final jsonStr = snapshot.data!.firstWhere(
//                                   (d) =>
//                               jsonDecode(d)['deviceId'] == device.deviceId,
//                               orElse: () => '{}',
//                             );
//                             final json = jsonDecode(jsonStr);
//
//                             int brightness = json['brightness'] ?? 0;
//                             final type = device.listItemName;
//
//                             // Relay → no brightness
//                             if (type == "Relay") return const SizedBox.shrink();
//
//                             // Dimmer → %
//                             if (type == "Dimmer") {
//                               return _brightnessWidget(brightness);
//                             }
//
//                             // Light types → %
//                             if (["SubNode Supply", "Strip Light", "SMPS"]
//                                 .contains(type)) {
//                               final percent =
//                               ((brightness / 255) * 100).clamp(1, 100).round();
//                               return _brightnessWidget(percent);
//                             }
//
//                             // GROUP LIGHT / GROUP STRIP
//                             if (type.toLowerCase().contains("group")) {
//                               final percent =
//                               ((brightness / 255) * 100).clamp(1, 100).round();
//                               return _brightnessWidget(percent);
//                             }
//
//                             return const SizedBox.shrink();
//                           },
//                         ),
//                     ],
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _brightnessWidget(int value) {
//     return Padding(
//       padding: const EdgeInsets.only(right: 9.0),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           SvgPicture.asset(
//             'assets/icons/Devices_Cards_Icons/Device_Brightness.svg',
//             width: 18,
//             height: 18,
//             color: Colors.grey[500],
//           ),
//           const SizedBox(width: 4),
//           Text(
//             '$value%',
//             style: TextStyle(
//               fontSize: 16,
//               color: Colors.grey[500],
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
// }
