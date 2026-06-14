// main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';

// Supabase Configuration - Replace with your credentials
const String supabaseUrl = 'https://cmdlfhbcemjxwubnfkwi.supabase.co'; // Replace with your Supabase URL
const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNtZGxmaGJjZW1qeHd1Ym5ma3dpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEyODY0OTgsImV4cCI6MjA5Njg2MjQ5OH0.pDggkP3HJj0Jk6L7XW-TV3t_OFM8VNPSmKWcctif-YI'; // Replace with your anon key

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  runApp(const MyApp());

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IoT Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.cyan,
        colorScheme: const ColorScheme.dark(primary: Colors.cyan),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

// ==================== MODELS ====================

class IoTModule {
  final String id;
  final String name;
  final String type;
  final String iconName;
  final String unit;
  final double value;
  final bool isOnline;
  final DateTime lastUpdate;

  IoTModule({
    required this.id,
    required this.name,
    required this.type,
    required this.iconName,
    required this.unit,
    required this.value,
    required this.isOnline,
    required this.lastUpdate,
  });

  IconData get icon {
    switch (iconName) {
      case 'thermostat':
        return Icons.thermostat;
      case 'water_drop':
        return Icons.water_drop;
      case 'water':
        return Icons.water;
      case 'sensors':
        return Icons.sensors;
      case 'flash_on':
        return Icons.flash_on;
      case 'electric_bolt':
        return Icons.electric_bolt;
      case 'speed':
        return Icons.speed;
      case 'touch_app':
        return Icons.touch_app;
      case 'gas_meter':
        return Icons.gas_meter;
      case 'lightbulb':
        return Icons.lightbulb;
      default:
        return Icons.devices;
    }
  }

  Color get color {
    switch (type) {
      case 'temperature':
        return Colors.orange;
      case 'humidity':
        return Colors.blue;
      case 'water':
        return Colors.cyan;
      case 'distance':
        return Colors.purple;
      case 'voltage':
        return const Color(0xFFFFD600);
      case 'current':
        return const Color(0xFFFF9800);
      case 'pressure':
        return Colors.teal;
      case 'motion':
        return Colors.red;
      case 'gas':
        return Colors.deepOrange;
      case 'light':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  double get progress {
    if (type == 'temperature') return value / 50;
    if (type == 'humidity' || type == 'water') return value / 100;
    if (type == 'voltage') return value / 300;
    if (type == 'current') return value / 10;
    if (type == 'distance') return value / 500;
    if (type == 'pressure') return value / 1200;
    if (type == 'light') return value / 1000;
    return value / 200;
  }

  factory IoTModule.fromJson(Map<String, dynamic> json) {
    return IoTModule(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      iconName: json['icon_name'],
      unit: json['unit'] ?? '',
      value: (json['last_value'] ?? 0).toDouble(),
      isOnline: json['is_online'] ?? false,
      lastUpdate: DateTime.parse(json['last_update']),
    );
  }
}

class DeviceReading {
  final String id;
  final String deviceId;
  final double value;
  final DateTime timestamp;

  DeviceReading({
    required this.id,
    required this.deviceId,
    required this.value,
    required this.timestamp,
  });

  factory DeviceReading.fromJson(Map<String, dynamic> json) {
    return DeviceReading(
      id: json['id'],
      deviceId: json['device_id'],
      value: (json['value']).toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class Alert {
  final String id;
  final String deviceId;
  final String message;
  final String type;
  final bool isRead;
  final DateTime createdAt;

  Alert({
    required this.id,
    required this.deviceId,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'],
      deviceId: json['device_id'],
      message: json['message'],
      type: json['type'],
      isRead: json['is_read'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

// ==================== MAIN NAVIGATION ====================

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        children: [
          const HomeDashboardScreen(),
          const DevicesScreen(),
          const AnalyticsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.grey.shade900, Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          boxShadow: [
            BoxShadow(color: Colors.cyan.withOpacity(0.1), blurRadius: 20),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() => _currentIndex = index);
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          selectedItemColor: Colors.cyan,
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.devices),
              label: 'Devices',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

// ==================== HOME DASHBOARD SCREEN ====================

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatController;
  int _selectedChartRange = 1;

  List<IoTModule> _allDevices = [];
  List<String> _dashboardModuleIds = [];
  List<DeviceReading> _chartReadings = [];
  List<Alert> _alerts = [];
  bool _isLoading = true;
  String? _error;

  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);
    _floatController.forward();

    _loadData();
    _loadDashboardModules();

    // Real-time subscription for device updates
    _supabase
        .channel('public:devices')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'devices',
          callback: (payload) {
            _loadData();
          },
        )
        .subscribe();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);

      final devicesResponse = await _supabase
          .from('devices')
          .select()
          .order('created_at');

      final alertsResponse = await _supabase
          .from('alerts')
          .select()
          .eq('is_read', false)
          .order('created_at', ascending: false);

      final readingsResponse = await _supabase
          .from('device_readings')
          .select()
          .order('timestamp', ascending: false)
          .limit(24);

      setState(() {
        _allDevices = (devicesResponse as List)
            .map((json) => IoTModule.fromJson(json))
            .toList();
        _alerts = (alertsResponse as List)
            .map((json) => Alert.fromJson(json))
            .toList();
        _chartReadings = (readingsResponse as List)
            .map((json) => DeviceReading.fromJson(json))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadDashboardModules() async {
    try {
      final response = await _supabase
          .from('user_settings')
          .select('dashboard_modules')
          .eq('user_id', 'nazmul@iotplatform.com')
          .single();

      if (response['dashboard_modules'] != null) {
        setState(() {
          _dashboardModuleIds = List<String>.from(
            response['dashboard_modules'],
          );
        });
      } else {
        // Default modules
        _dashboardModuleIds = _allDevices.take(6).map((d) => d.id).toList();
        await _saveDashboardModules();
      }
    } catch (e) {
      // If table doesn't have column yet, use default
      _dashboardModuleIds = _allDevices.take(6).map((d) => d.id).toList();
    }
  }

  Future<void> _saveDashboardModules() async {
    await _supabase
        .from('user_settings')
        .update({'dashboard_modules': _dashboardModuleIds})
        .eq('user_id', 'nazmul@iotplatform.com');
  }

  Future<void> _addModuleToDashboard(IoTModule module) async {
    if (!_dashboardModuleIds.contains(module.id)) {
      setState(() {
        _dashboardModuleIds.add(module.id);
      });
      await _saveDashboardModules();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${module.name} added to dashboard'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }
  }

  Future<void> _removeModuleFromDashboard(String moduleId) async {
    setState(() {
      _dashboardModuleIds.removeWhere((id) => id == moduleId);
    });
    await _saveDashboardModules();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Module removed from dashboard'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  List<IoTModule> get _dashboardModules {
    return _allDevices
        .where((device) => _dashboardModuleIds.contains(device.id))
        .toList();
  }

  List<IoTModule> get _availableModules {
    return _allDevices
        .where((device) => !_dashboardModuleIds.contains(device.id))
        .toList();
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = _getGreeting();

    final onlineCount = _allDevices.where((d) => d.isOnline).length;
    final alertCount = _alerts.length;

    return Scaffold(
      backgroundColor: Colors.black,
      floatingActionButton: AnimatedBuilder(
        animation: _floatController,
        builder: (context, child) => Transform.scale(
          scale: 1 + (sin(_floatController.value * pi) * 0.05),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.cyan, Colors.blue],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.cyan.withOpacity(0.5), blurRadius: 20),
              ],
            ),
            child: FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AddModuleScreen(availableModules: _availableModules),
                  ),
                );
                if (result != null && result is IoTModule) {
                  await _addModuleToDashboard(result);
                  setState(() {});
                }
              },
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: const Icon(Icons.add, size: 32),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 140,
              floating: true,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                title: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$greeting, Nazmul',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      DateFormat('EEEE, MMM d, yyyy • h:mm a').format(now),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildSummaryCards(
                      _allDevices.length,
                      onlineCount,
                      _allDevices.length,
                      alertCount,
                    ),
                    const SizedBox(height: 24),
                    _buildQuickMonitoringGrid(),
                    const SizedBox(height: 24),
                    _buildLiveChartSection(),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  Widget _buildSummaryCards(int total, int online, int sensors, int alerts) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 760;
        final columns = isWide ? 4 : 2;
        final spacing = 12.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: itemWidth,
              child: _SummaryCard(
                title: 'Total Devices',
                value: '$total',
                icon: Icons.devices,
                color: Colors.cyan,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _SummaryCard(
                title: 'Online Devices',
                value: '$online',
                icon: Icons.wifi,
                color: Colors.green,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _SummaryCard(
                title: 'Active Sensors',
                value: '$sensors',
                icon: Icons.sensors,
                color: Colors.orange,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _SummaryCard(
                title: 'Alerts',
                value: '$alerts',
                icon: Icons.notifications_active,
                color: Colors.red,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickMonitoringGrid() {
    final dashboardModules = _dashboardModules;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Quick Monitoring',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            if (dashboardModules.isNotEmpty)
              TextButton.icon(
                onPressed: () async {
                  for (var module in dashboardModules) {
                    await _removeModuleFromDashboard(module.id);
                  }
                  setState(() {});
                },
                icon: const Icon(Icons.delete_sweep, size: 18),
                label: const Text('Clear All'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(color: Colors.cyan),
            ),
          )
        else if (_error != null)
          GlassCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading data',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else if (dashboardModules.isEmpty)
          GlassCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(
                    Icons.add_circle_outline,
                    size: 64,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No modules on dashboard',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the + button to add sensors and devices',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                ],
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.9,
            ),
            itemCount: dashboardModules.length,
            itemBuilder: (context, index) {
              final module = dashboardModules[index];
              return _buildModuleWidget(module);
            },
          ),
      ],
    );
  }

  Widget _buildModuleWidget(IoTModule module) {
    return Dismissible(
      key: Key(module.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 0),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.8),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _removeModuleFromDashboard(module.id),
      child: GestureDetector(
        onLongPress: () => _showModuleOptions(module),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ModuleDetailScreen(module: module)),
        ),
        child: _buildModuleCard(module),
      ),
    );
  }

  Widget _buildModuleCard(IoTModule module) {
    switch (module.type) {
      case 'temperature':
        return TemperatureWidget(
          module: module,
          onRemove: () => _removeModuleFromDashboard(module.id),
        );
      case 'humidity':
        return HumidityWidget(
          module: module,
          onRemove: () => _removeModuleFromDashboard(module.id),
        );
      case 'water':
        return WaterTankWidget(
          module: module,
          onRemove: () => _removeModuleFromDashboard(module.id),
        );
      case 'distance':
        return DistanceWidget(
          module: module,
          onRemove: () => _removeModuleFromDashboard(module.id),
        );
      case 'voltage':
        return VoltageWidget(
          module: module,
          onRemove: () => _removeModuleFromDashboard(module.id),
        );
      case 'current':
        return CurrentWidget(
          module: module,
          onRemove: () => _removeModuleFromDashboard(module.id),
        );
      default:
        return GenericModuleWidget(
          module: module,
          onRemove: () => _removeModuleFromDashboard(module.id),
        );
    }
  }

  void _showModuleOptions(IoTModule module) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade600,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: module.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(module.icon, color: module.color, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${module.value.toStringAsFixed(1)} ${module.unit}',
                        style: TextStyle(fontSize: 14, color: module.color),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Remove from Dashboard'),
              onTap: () {
                Navigator.pop(context);
                _removeModuleFromDashboard(module.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('View Details'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ModuleDetailScreen(module: module),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveChartSection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Real-time Metrics',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildRangeButton('1H', 0),
                      _buildRangeButton('24H', 1),
                      _buildRangeButton('7D', 2),
                      _buildRangeButton('30D', 3),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(height: 220, child: _buildRealTimeChart()),
        ],
      ),
    );
  }

  Widget _buildRangeButton(String label, int index) {
    return GestureDetector(
      onTap: () => setState(() => _selectedChartRange = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _selectedChartRange == index
              ? Colors.cyan
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: _selectedChartRange == index ? Colors.black : Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildRealTimeChart() {
    if (_chartReadings.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    // Group readings by hour for better visualization
    final Map<int, List<DeviceReading>> readingsByHour = {};
    for (var reading in _chartReadings) {
      final hour = reading.timestamp.hour;
      if (!readingsByHour.containsKey(hour)) {
        readingsByHour[hour] = [];
      }
      readingsByHour[hour]!.add(reading);
    }

    final spots = <FlSpot>[];
    final now = DateTime.now();

    for (int i = 23; i >= 0; i--) {
      final hour = now.subtract(Duration(hours: i));
      final hourReadings = readingsByHour[hour.hour] ?? [];
      if (hourReadings.isNotEmpty) {
        final avgValue =
            hourReadings.map((r) => r.value).reduce((a, b) => a + b) /
            hourReadings.length;
        spots.add(FlSpot((23 - i).toDouble(), avgValue));
      } else {
        spots.add(FlSpot((23 - i).toDouble(), 0));
      }
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) =>
              FlLine(color: Colors.grey.shade800, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                final hour = now
                    .subtract(Duration(hours: (23 - value.toInt())))
                    .hour;
                return Text(
                  '$hour:00',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Colors.cyan,
            barWidth: 3,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.cyan.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== ADD MODULE SCREEN ====================

class AddModuleScreen extends StatelessWidget {
  final List<IoTModule> availableModules;

  const AddModuleScreen({super.key, required this.availableModules});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Add Module',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.cyan)),
          ),
        ],
      ),
      body: availableModules.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 80,
                    color: Colors.green.shade400,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'All modules added!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'All available modules are on your dashboard',
                    style: TextStyle(color: Colors.grey.shade400),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back to Dashboard'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      foregroundColor: Colors.black,
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.85,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: availableModules.length,
              itemBuilder: (context, index) {
                final module = availableModules[index];
                return GlassCard(
                  child: InkWell(
                    onTap: () => Navigator.pop(context, module),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: module.color.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              module.icon,
                              size: 36,
                              color: module.color,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Flexible(
                            child: Text(
                              module.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 35,
                            height: 2,
                            decoration: BoxDecoration(
                              color: module.color.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${module.value.toStringAsFixed(1)} ${module.unit}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade400,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: module.isOnline
                                  ? Colors.green.withOpacity(0.2)
                                  : Colors.red.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              module.isOnline ? 'Online' : 'Offline',
                              style: TextStyle(
                                fontSize: 9,
                                color: module.isOnline
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ==================== MODULE DETAIL SCREEN ====================

class ModuleDetailScreen extends StatefulWidget {
  final IoTModule module;

  const ModuleDetailScreen({super.key, required this.module});

  @override
  State<ModuleDetailScreen> createState() => _ModuleDetailScreenState();
}

class _ModuleDetailScreenState extends State<ModuleDetailScreen> {
  List<DeviceReading> _readings = [];
  bool _isLoading = true;
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _loadHistoricalData();
  }

  Future<void> _loadHistoricalData() async {
    try {
      setState(() => _isLoading = true);

      final response = await _supabase
          .from('device_readings')
          .select()
          .eq('device_id', widget.module.id)
          .order('timestamp', ascending: true)
          .limit(24);

      setState(() {
        _readings = (response as List)
            .map((json) => DeviceReading.fromJson(json))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          widget.module.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GlassCard(
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Live Value',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      Icon(Icons.circle, color: Colors.green, size: 12),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        widget.module.icon,
                        size: 40,
                        color: widget.module.color,
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '${widget.module.value.toStringAsFixed(1)} ${widget.module.unit}',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 4,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade800,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: FractionallySizedBox(
                      widthFactor: widget.module.progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: widget.module.color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Status: ${widget.module.isOnline ? "Online" : "Offline"}',
                        style: TextStyle(
                          color: widget.module.isOnline
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                      Text(
                        'Last update: ${DateFormat('HH:mm').format(widget.module.lastUpdate)}',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Historical Data',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('Last 24h', style: TextStyle(color: Colors.cyan)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (_isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(color: Colors.cyan),
                      ),
                    )
                  else if (_readings.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Text('No historical data available'),
                      ),
                    )
                  else
                    SizedBox(
                      height: 200,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: Colors.grey.shade800,
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  if (value.toInt() >= 0 &&
                                      value.toInt() < _readings.length) {
                                    return Text(
                                      DateFormat('HH:mm').format(
                                        _readings[value.toInt()].timestamp,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) => Text(
                                  '${value.toInt()}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: _readings
                                  .asMap()
                                  .entries
                                  .map(
                                    (e) =>
                                        FlSpot(e.key.toDouble(), e.value.value),
                                  )
                                  .toList(),
                              isCurved: true,
                              color: widget.module.color,
                              barWidth: 2,
                              dotData: FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: widget.module.color.withOpacity(0.1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                children: [
                  _buildSettingTile(
                    Icons.alarm,
                    'Automation',
                    'Set triggers and rules',
                    widget.module.color,
                  ),
                  const Divider(color: Colors.grey, height: 1),
                  _buildSettingTile(
                    Icons.notifications,
                    'Notifications',
                    'Alert preferences',
                    widget.module.color,
                  ),
                  const Divider(color: Colors.grey, height: 1),
                  _buildSettingTile(
                    Icons.info,
                    'Device Info',
                    'ID: ${widget.module.id.substring(0, 8)} • Version: 2.1.0',
                    widget.module.color,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) => ListTile(
    leading: Icon(icon, color: color),
    title: Text(title),
    subtitle: Text(
      subtitle,
      style: TextStyle(fontSize: 12, color: Colors.grey),
    ),
    trailing: const Icon(Icons.chevron_right),
  );
}

// ==================== DEVICES SCREEN ====================

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  List<IoTModule> _devices = [];
  List<IoTModule> _filteredDevices = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedFilter = 'All';
  final _supabase = Supabase.instance.client;

  final List<String> _filters = [
    'All',
    'Online',
    'Offline',
    'Sensors',
    'Controllers',
  ];

  @override
  void initState() {
    super.initState();
    _loadDevices();

    _supabase
        .channel('public:devices')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'devices',
          callback: (payload) => _loadDevices(),
        )
        .subscribe();
  }

  Future<void> _loadDevices() async {
    try {
      setState(() => _isLoading = true);
      final response = await _supabase
          .from('devices')
          .select()
          .order('created_at');
      setState(() {
        _devices = (response as List)
            .map((json) => IoTModule.fromJson(json))
            .toList();
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredDevices = _devices.where((device) {
        if (_searchQuery.isNotEmpty &&
            !device.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          return false;
        switch (_selectedFilter) {
          case 'Online':
            return device.isOnline;
          case 'Offline':
            return !device.isOnline;
          case 'Sensors':
            return device.type != 'voltage' && device.type != 'current';
          case 'Controllers':
            return device.type == 'voltage' || device.type == 'current';
          default:
            return true;
        }
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Devices',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadDevices),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              onChanged: (value) {
                _searchQuery = value;
                _applyFilters();
              },
              decoration: InputDecoration(
                hintText: 'Search devices...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey.shade900,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _filters
                  .map(
                    (filter) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(filter),
                        selected: _selectedFilter == filter,
                        onSelected: (_) {
                          setState(() => _selectedFilter = filter);
                          _applyFilters();
                        },
                        backgroundColor: Colors.grey.shade900,
                        selectedColor: Colors.cyan,
                        labelStyle: TextStyle(
                          color: _selectedFilter == filter
                              ? Colors.black
                              : Colors.white,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.cyan),
                  )
                : _filteredDevices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.power_off,
                          size: 64,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No devices found',
                          style: TextStyle(color: Colors.grey.shade400),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredDevices.length,
                    itemBuilder: (context, index) =>
                        _DeviceCard(device: _filteredDevices[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final IoTModule device;
  const _DeviceCard({required this.device});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: device.color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            device.icon,
            color: device.isOnline ? device.color : Colors.grey,
          ),
        ),
        title: Text(
          device.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Value: ${device.value.toStringAsFixed(1)} ${device.unit} • Last: ${DateFormat('HH:mm').format(device.lastUpdate)}',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: device.isOnline ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ModuleDetailScreen(module: device),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== ANALYTICS SCREEN ====================

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<IoTModule> _devices = [];
  List<DeviceReading> _readings = [];
  bool _isLoading = true;
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);

      final devicesResponse = await _supabase.from('devices').select();
      final readingsResponse = await _supabase
          .from('device_readings')
          .select()
          .order('timestamp', ascending: false)
          .limit(100);

      setState(() {
        _devices = (devicesResponse as List)
            .map((json) => IoTModule.fromJson(json))
            .toList();
        _readings = (readingsResponse as List)
            .map((json) => DeviceReading.fromJson(json))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Analytics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(icon: const Icon(Icons.download), onPressed: () {}),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyan))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GlassCard(
                    child: Column(
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Device Usage',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Weekly',
                              style: TextStyle(color: Colors.cyan),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(height: 200, child: _buildDeviceUsageChart()),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Column(
                      children: [
                        const Text(
                          'Sensor Activity Summary',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ..._buildActivityRows(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Column(
                      children: [
                        const Text(
                          'Real-time Sensor Readings',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 200,
                          child: _buildRealTimeSensorChart(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.file_download),
                      label: const Text(
                        'Export Report',
                        style: TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.cyan,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDeviceUsageChart() {
    // Count readings per device
    final Map<String, int> deviceCounts = {};
    for (var reading in _readings) {
      deviceCounts[reading.deviceId] =
          (deviceCounts[reading.deviceId] ?? 0) + 1;
    }

    final deviceNames = _devices
        .take(7)
        .map((d) => d.name.length > 8 ? d.name.substring(0, 6) : d.name)
        .toList();
    final counts = deviceNames.map((name) {
      final device = _devices.firstWhere(
        (d) => d.name.contains(name),
        orElse: () => _devices.first,
      );
      return deviceCounts[device.id]?.toDouble() ?? 0;
    }).toList();

    return BarChart(
      BarChartData(
        borderData: FlBorderData(show: false),
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) => Text(
                deviceNames[value.toInt()],
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ),
          ),
        ),
        barGroups: List.generate(
          deviceNames.length,
          (i) => BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(toY: counts[i], color: Colors.cyan, width: 20),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActivityRows() {
    final deviceTypes = ['temperature', 'humidity', 'motion', 'voltage'];
    final typeNames = ['Temperature', 'Humidity', 'Motion', 'Voltage'];
    final typeColors = [
      Colors.orange,
      Colors.blue,
      Colors.red,
      const Color(0xFFFFD600),
    ];

    // Calculate activity percentages
    final List<double> percentages = [];
    for (var type in deviceTypes) {
      final typeDevices = _devices.where((d) => d.type == type);
      if (typeDevices.isEmpty) {
        percentages.add(0);
      } else {
        final avgValue =
            typeDevices.map((d) => d.value).reduce((a, b) => a + b) /
            typeDevices.length;
        percentages.add(
          avgValue /
              (type == 'temperature'
                  ? 50
                  : type == 'voltage'
                  ? 300
                  : 100) *
              100,
        );
      }
    }

    return List.generate(
      deviceTypes.length,
      (i) => _buildActivityRow(
        typeNames[i],
        percentages[i].clamp(0, 100),
        typeColors[i],
      ),
    );
  }

  Widget _buildActivityRow(String label, double percent, Color color) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text('${percent.toInt()}%', style: TextStyle(color: color)),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: percent / 100,
              backgroundColor: Colors.grey.shade800,
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );

  Widget _buildRealTimeSensorChart() {
    final last24Readings = _readings.take(24).toList().reversed.toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) =>
              FlLine(color: Colors.grey.shade800, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}h',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: last24Readings
                .asMap()
                .entries
                .map((e) => FlSpot(e.key.toDouble(), e.value.value))
                .toList(),
            isCurved: true,
            color: Colors.cyan,
            barWidth: 2,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.cyan.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== PROFILE SCREEN ====================

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userSettings;
  List<IoTModule> _devices = [];
  bool _isLoading = true;
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);

      final settingsResponse = await _supabase
          .from('user_settings')
          .select()
          .eq('user_id', 'nazmul@iotplatform.com')
          .maybeSingle();

      final devicesResponse = await _supabase.from('devices').select();

      setState(() {
        _userSettings = settingsResponse;
        _devices = (devicesResponse as List)
            .map((json) => IoTModule.fromJson(json))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onlineCount = _devices.where((d) => d.isOnline).length;
    final sensorCount = _devices
        .where((d) => d.type != 'voltage' && d.type != 'current')
        .length;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyan))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GlassCard(
                    child: Column(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Colors.cyan, Colors.blue],
                            ),
                          ),
                          padding: const EdgeInsets.all(2),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey.shade800,
                            child: const Icon(
                              Icons.person,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _userSettings?['username'] ?? 'Nazmul Hasan',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _userSettings?['email'] ?? 'nazmul@iotplatform.com',
                          style: TextStyle(color: Colors.grey.shade400),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildStat('${_devices.length}', 'Devices'),
                            _buildStat('$onlineCount', 'Online'),
                            _buildStat('$sensorCount', 'Sensors'),
                            _buildStat('2.4GB', 'Storage'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Column(
                      children: [
                        _buildProfileTile(
                          Icons.settings,
                          'Account Settings',
                          () {},
                        ),
                        _buildProfileTile(
                          Icons.palette,
                          'Theme Settings',
                          () {},
                        ),
                        _buildProfileTile(
                          Icons.security,
                          'Privacy & Security',
                          () {},
                        ),
                        _buildProfileTile(Icons.help, 'Help Center', () {}),
                        const Divider(),
                        _buildProfileTile(
                          Icons.logout,
                          'Logout',
                          () {},
                          color: Colors.red,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStat(String value, String label) => Column(
    children: [
      Text(
        value,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
    ],
  );

  Widget _buildProfileTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color color = Colors.white,
  }) => ListTile(
    leading: Icon(icon, color: color),
    title: Text(title, style: TextStyle(color: color)),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

// ==================== CUSTOM WIDGETS ====================

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 20, color: color),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  const GlassCard({super.key, required this.child, this.margin});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.grey.shade900.withOpacity(0.7),
            Colors.grey.shade800.withOpacity(0.3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: child,
    );
  }
}

class TemperatureWidget extends StatelessWidget {
  final IoTModule module;
  final VoidCallback onRemove;
  const TemperatureWidget({
    super.key,
    required this.module,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                module.name,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: onRemove,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: 70,
              width: 70,
              child: CircularProgressIndicator(
                value: module.progress,
                strokeWidth: 5,
                backgroundColor: Colors.grey.shade800,
                valueColor: AlwaysStoppedAnimation(module.color),
              ),
            ),
            Text(
              '${module.value.toStringAsFixed(1)}${module.unit}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    ),
  );
}

class HumidityWidget extends StatelessWidget {
  final IoTModule module;
  final VoidCallback onRemove;
  const HumidityWidget({
    super.key,
    required this.module,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                module.name,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: onRemove,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 55,
          width: 55,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: module.color.withOpacity(0.2),
          ),
          child: Center(
            child: Text(
              '${module.value.toStringAsFixed(1)}${module.unit}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: module.progress,
          backgroundColor: Colors.grey.shade800,
          color: module.color,
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(4)),
        ),
      ],
      crossAxisAlignment: CrossAxisAlignment.start,
    ),
  );
}

class WaterTankWidget extends StatelessWidget {
  final IoTModule module;
  final VoidCallback onRemove;
  const WaterTankWidget({
    super.key,
    required this.module,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                module.name,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: onRemove,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 55,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey.shade800,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 55 * module.progress,
              width: double.infinity,
              decoration: BoxDecoration(
                color: module.color,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${module.value.toStringAsFixed(1)}${module.unit}',
          style: const TextStyle(fontSize: 11),
        ),
      ],
    ),
  );
}

class DistanceWidget extends StatelessWidget {
  final IoTModule module;
  final VoidCallback onRemove;
  const DistanceWidget({
    super.key,
    required this.module,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                module.name,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: onRemove,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Icon(module.icon, size: 35, color: module.color),
        const SizedBox(height: 4),
        Text(
          '${module.value.toStringAsFixed(1)} ${module.unit}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}

class VoltageWidget extends StatelessWidget {
  final IoTModule module;
  final VoidCallback onRemove;
  const VoltageWidget({
    super.key,
    required this.module,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                module.name,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: onRemove,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Icon(module.icon, size: 35, color: module.color),
        const SizedBox(height: 4),
        Text(
          '${module.value.toStringAsFixed(1)} ${module.unit}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}

class CurrentWidget extends StatelessWidget {
  final IoTModule module;
  final VoidCallback onRemove;
  const CurrentWidget({
    super.key,
    required this.module,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                module.name,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: onRemove,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Icon(module.icon, size: 35, color: module.color),
        const SizedBox(height: 4),
        Text(
          '${module.value.toStringAsFixed(1)} ${module.unit}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}

class GenericModuleWidget extends StatelessWidget {
  final IoTModule module;
  final VoidCallback onRemove;
  const GenericModuleWidget({
    super.key,
    required this.module,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                module.name,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: onRemove,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Icon(module.icon, size: 35, color: module.color),
        const SizedBox(height: 4),
        Text(
          '${module.value.toStringAsFixed(1)} ${module.unit}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}
