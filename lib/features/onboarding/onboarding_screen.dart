import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user_model.dart';
import '../../models/user_profile.dart';
import '../../providers/app_providers.dart';
import 'app_picker_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final List<String> _selectedApps = [];
  String _interventionMode = 'strict';

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final user = UserModel(
        name: _nameController.text,
        age: int.parse(_ageController.text),
        weight: double.parse(_weightController.text),
        goals: ['Quit Addiction', 'Fitness'],
        isOnboarded: true,
      );
      
      final profile = UserProfile(
        profileType: 'social_media',
        monitoredApps: _selectedApps,
        appLimits: { for (var app in _selectedApps) app : 30 },
        interventionMode: _interventionMode,
      );

      ref.read(userProvider.notifier).saveUser(user);
      ref.read(dbServiceProvider).saveProfile(profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MindLock Setup')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Protect your focus',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Apps to Monitor'),
                subtitle: Text('${_selectedApps.length} apps selected'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AppPickerScreen(
                        initialSelectedApps: _selectedApps,
                        onSelectionChanged: (apps) {
                          setState(() => _selectedApps.addAll(apps));
                        },
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _interventionMode,
                decoration: const InputDecoration(labelText: 'Intervention Mode', border: OutlineInputBorder()),
                items: ['gentle', 'strict', 'punishment'].map((m) => DropdownMenuItem(value: m, child: Text(m.toUpperCase()))).toList(),
                onChanged: (v) => setState(() => _interventionMode = v!),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: const Text('Start My Journey'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
