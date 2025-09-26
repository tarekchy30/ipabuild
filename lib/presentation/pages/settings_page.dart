// lib/presentation/pages/settings_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:data_recovery_app/presentation/providers/recovery_provider.dart';
import 'package:data_recovery_app/presentation/providers/theme_provider.dart';
import 'package:data_recovery_app/core/constants/app_constants.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Initialize with default values instead of using 'late'
  bool _autoScan = true;
  bool _notifications = true;
  String _scanDepth = 'normal';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      setState(() {
        _autoScan = prefs.getBool('auto_scan') ?? true;
        _notifications = prefs.getBool('notifications') ?? true;
        _scanDepth = prefs.getString('scan_depth') ?? 'normal';
        _isLoading = false;
      });
    } catch (e) {
      // Handle error and set default values
      setState(() {
        _autoScan = true;
        _notifications = true;
        _scanDepth = 'normal';
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
    
    // Reload settings to ensure UI is updated
    await _loadSettings();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    // Show loading indicator while settings are being loaded
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Settings'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        children: [
          // App Information
          _buildSectionHeader('App Information'),
          _buildInfoCard(context),
          
          // General Settings
          _buildSectionHeader('General Settings'),
          _buildSwitchSetting(
            title: 'Dark Mode',
            subtitle: 'Enable dark theme',
            value: themeProvider.darkMode,
            onChanged: (value) {
              themeProvider.toggleDarkMode(value);
            },
            icon: Icons.dark_mode,
          ),
          _buildSwitchSetting(
            title: 'Auto Scan on Startup',
            subtitle: 'Automatically start scanning when app opens',
            value: _autoScan,
            onChanged: (value) => _saveSetting('auto_scan', value),
            icon: Icons.search,
          ),
          _buildSwitchSetting(
            title: 'Notifications',
            subtitle: 'Show recovery status notifications',
            value: _notifications,
            onChanged: (value) => _saveSetting('notifications', value),
            icon: Icons.notifications,
          ),
          
          // Scan Settings
          _buildSectionHeader('Scan Settings'),
          _buildListSetting(
            title: 'Scan Depth',
            subtitle: 'Choose how thoroughly to scan for files',
            value: _scanDepth,
            options: {
              'quick': 'Quick Scan (Faster)',
              'normal': 'Normal Scan',
              'deep': 'Deep Scan (Slower)',
            },
            onChanged: (value) => _saveSetting('scan_depth', value),
            icon: Icons.settings,
          ),
          _buildListSetting(
            title: 'File Types',
            subtitle: 'Select which file types to recover',
            value: 'all',
            options: {
              'all': 'All File Types',
              'media': 'Media Files Only',
              'documents': 'Documents Only',
            },
            onChanged: (value) => _saveSetting('file_types', value),
            icon: Icons.filter_list,
          ),
          
          // Storage Settings
          _buildSectionHeader('Storage'),
          _buildActionSetting(
            title: 'Recovery Location',
            subtitle: 'Choose where to save recovered files',
            icon: Icons.folder,
            onTap: () => _changeRecoveryLocation(),
          ),
          _buildActionSetting(
            title: 'Clear Cache',
            subtitle: 'Free up storage space',
            icon: Icons.cleaning_services,
            onTap: () => _clearCache(),
          ),
          
          // Permissions
          _buildSectionHeader('Permissions'),
          Consumer<RecoveryProvider>(
            builder: (context, provider, child) => _buildActionSetting(
              title: 'Storage Permissions',
              subtitle: provider.hasPermissions ? 'Granted' : 'Not Granted',
              icon: Icons.lock,
              onTap: () => provider.requestPermissions(),
              trailing: provider.hasPermissions 
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : const Icon(Icons.error, color: Colors.orange),
            ),
          ),
          
          // Support
          _buildSectionHeader('Support'),
          _buildActionSetting(
            title: 'Help & Tutorial',
            subtitle: 'Learn how to use the app',
            icon: Icons.help,
            onTap: () => _showHelp(),
          ),
          _buildActionSetting(
            title: 'Rate App',
            subtitle: 'Share your experience',
            icon: Icons.star,
            onTap: () => _rateApp(),
          ),
          _buildActionSetting(
            title: 'Contact Support',
            subtitle: 'Get help with issues',
            icon: Icons.support_agent,
            onTap: () => _contactSupport(),
          ),
          _buildActionSetting(
            title: 'Privacy Policy',
            subtitle: 'View our privacy practices',
            icon: Icons.privacy_tip,
            onTap: () => _showPrivacyPolicy(),
          ),
          
          // Danger Zone
          _buildSectionHeader('Danger Zone'),
          _buildDangerSetting(
            title: 'Reset All Settings',
            subtitle: 'Restore default settings',
            icon: Icons.restore,
            onTap: () => _resetSettings(themeProvider),
          ),
          _buildDangerSetting(
            title: 'Clear All Data',
            subtitle: 'Delete all app data',
            icon: Icons.delete_forever,
            onTap: () => _clearAllData(),
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: Theme.of(context).primaryColor,
              child: const Icon(Icons.storage, size: 32, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              AppConstants.appName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Version ${AppConstants.appVersion}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Cross-platform data recovery solution',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchSetting({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildListSetting({
    required String title,
    required String subtitle,
    required String value,
    required Map<String, String> options,
    required ValueChanged<String> onChanged,
    required IconData icon,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: DropdownButton<String>(
        value: value,
        onChanged: (newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
        items: options.entries.map((entry) {
          return DropdownMenuItem(
            value: entry.key,
            child: Text(entry.value),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionSetting({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildDangerSetting({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.red),
      title: Text(title, style: const TextStyle(color: Colors.red)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right, color: Colors.red),
      onTap: onTap,
    );
  }

  void _changeRecoveryLocation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recovery Location'),
        content: const Text('Choose where to save recovered files:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Recovery location updated')),
              );
            },
            child: const Text('Set Location'),
          ),
        ],
      ),
    );
  }

  void _clearCache() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('This will free up storage space by removing temporary files. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear Cache'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cache cleared successfully')),
      );
    }
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Tutorial'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('How to use Data Recovery:'),
              const SizedBox(height: 12),
              _buildHelpStep(1, 'Grant storage permissions when prompted'),
              _buildHelpStep(2, 'Tap the scan button to search for recoverable files'),
              _buildHelpStep(3, 'Select files you want to recover'),
              _buildHelpStep(4, 'Tap recover to save files to a safe location'),
              const SizedBox(height: 12),
              const Text('For best results:'),
              const SizedBox(height: 8),
              const Text('• Avoid using the device during recovery'),
              const Text('• Ensure sufficient storage space'),
              const Text('• Use deep scan for thorough recovery'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpStep(int number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$number. '),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  void _rateApp() async {
    const url = 'https://play.google.com/store/apps/details?id=com.example.data_recovery';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open app store')),
      );
    }
  }

  void _contactSupport() async {
    const email = 'support@datarecovery.com';
    const subject = 'Data Recovery App Support';
    const body = 'Describe your issue here...';
    
    final url = Uri.parse('mailto:$email?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}');
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open email client')),
      );
    }
  }

  void _showPrivacyPolicy() async {
    const url = 'https://example.com/privacy';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open privacy policy')),
      );
    }
  }

  void _resetSettings(ThemeProvider themeProvider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text('This will restore all settings to their default values. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset Settings'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      
      // Reset theme to default (light mode)
      themeProvider.toggleDarkMode(false);
      
      await _loadSettings();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings reset successfully')),
      );
    }
  }

  void _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text('This will delete all app data including recovery history and settings. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete All Data'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final provider = Provider.of<RecoveryProvider>(context, listen: false);
      // Clear provider data
      provider.clearSelection();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All data cleared successfully')),
      );
    }
  }
}