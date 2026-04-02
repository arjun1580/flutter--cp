import 'package:flutter/material.dart';
import 'package:device_apps/device_apps.dart';

class AppPickerScreen extends StatefulWidget {
  final List<String> initialSelectedApps;
  final Function(List<String>) onSelectionChanged;

  const AppPickerScreen({
    required this.initialSelectedApps,
    required this.onSelectionChanged,
    super.key,
  });

  @override
  State<AppPickerScreen> createState() => _AppPickerScreenState();
}

class _AppPickerScreenState extends State<AppPickerScreen> {
  List<Application> _apps = [];
  final List<String> _selectedApps = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedApps.addAll(widget.initialSelectedApps);
    _loadApps();
  }

  Future<void> _loadApps() async {
    List<Application> apps = await DeviceApps.getInstalledApplications(
      includeAppIcons: true,
      includeSystemApps: true,
      onlyAppsWithLaunchIntent: true,
    );
    
    // Filter out common system apps or MindLock itself
    apps = apps.where((app) => !app.packageName.contains('com.android.settings')).toList();
    
    setState(() {
      _apps = apps;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Apps to Monitor'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('DONE'),
          )
        ],
      ),
      body: ListView.builder(
        itemCount: _apps.length,
        itemBuilder: (context, index) {
          final app = _apps[index];
          final isSelected = _selectedApps.contains(app.packageName);

          return CheckboxListTile(
            secondary: app is ApplicationWithIcon 
                ? Image.memory(app.icon, width: 40) 
                : const Icon(Icons.android),
            title: Text(app.appName),
            subtitle: Text(app.packageName),
            value: isSelected,
            onChanged: (bool? value) {
              setState(() {
                if (value == true) {
                  _selectedApps.add(app.packageName);
                } else {
                  _selectedApps.remove(app.packageName);
                }
              });
              widget.onSelectionChanged(_selectedApps);
            },
          );
        },
      ),
    );
  }
}
