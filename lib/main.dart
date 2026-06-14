// main.dart - Complete Working Code for Wokwi ESP32

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IoT Control',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.cyan,
      ),
      home: const LoginScreen(),
    );
  }
}

// ==================== LOGIN SCREEN ====================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;

  // Demo users
  final Map<String, String> users = {
    'user@example.com': 'password123',
    'demo@iot.com': 'demo123',
  };

  void login() async {
    setState(() => isLoading = true);
    
    await Future.delayed(const Duration(seconds: 1));
    
    if (users[emailController.text] == passwordController.text) {
      // IMPORTANT: Use the EXACT credentials from your Wokwi ESP32
      String deviceId = "DEVICE_WSVUAH";  // From Wokwi
      String devicePass = "PASS_7Q9K3S";  // From Wokwi
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MainScreen(
              deviceId: deviceId,
              devicePass: devicePass,
              userEmail: emailController.text,
            ),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid email or password'), backgroundColor: Colors.red),
      );
    }
    
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi, size: 80, color: Colors.cyan),
            const SizedBox(height: 20),
            const Text('IoT Control', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 50),
            TextField(
              controller: emailController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passwordController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 30),
            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('LOGIN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {},
              child: const Text('Create Account', style: TextStyle(color: Colors.cyan)),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== MAIN CONTROL SCREEN ====================
class MainScreen extends StatefulWidget {
  final String deviceId;
  final String devicePass;
  final String userEmail;

  const MainScreen({super.key, required this.deviceId, required this.devicePass, required this.userEmail});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Map<String, dynamic> selectedDevice = {};
  double temperature = 0;
  double humidity = 0;
  bool ledState = false;
  bool isConnected = false;
  bool isScanning = true;
  String connectionError = "";
  
  Timer? scanTimer;
  Timer? dataTimer;

  @override
  void initState() {
    super.initState();
    print('🔍 Looking for device: ${widget.deviceId}');
    // Don't auto-scan, let user connect manually
    setState(() {
      isScanning = false;
    });
  }
Future<void> connectToESP32() async {
  setState(() {
    isScanning = true;
    connectionError = "";
  });
  
  // Your computer's IP from the Python simulator
  String computerIP = "192.168.0.167";
  
  List<String> ips = [
    'http://$computerIP:5000',  // This is your working simulator!
    'http://localhost:5000',
    'http://127.0.0.1:5000',
  ];
  
  for (String ip in ips) {
    if (isConnected) break;
    
    try {
      print('🔍 Trying: $ip/auth');
      final response = await http.get(
        Uri.parse('$ip/auth'),
      ).timeout(const Duration(seconds: 3));
      
      print('Response code: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ Found ESP32 at $ip');
        print('Device ID: ${data['id']}');
        print('Expected: ${widget.deviceId}');
        
        if (data['id'] == widget.deviceId && data['pass'] == widget.devicePass) {
          print('✅ CREDENTIALS MATCH! Connecting...');
          setState(() {
            selectedDevice = {'ip': ip, 'data': data};
            isConnected = true;
            isScanning = false;
            connectionError = "";
          });
          
          await fetchData();
          startDataPolling();
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('✅ Connected to ESP32 Simulator!'), backgroundColor: Colors.green),
            );
          }
          return;
        } else {
          print('❌ Credentials mismatch');
        }
      }
    } catch (e) {
      print('Failed at $ip: $e');
    }
  }
  
  if (mounted) {
    setState(() {
      connectionError = "Cannot reach ESP32. Make sure Python simulator is running at 192.168.0.167:5000";
      isScanning = false;
    });
    print('❌ Connection failed');
  }
}




  void startDataPolling() {
    dataTimer?.cancel();
    dataTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (isConnected) {
        fetchData();
      }
    });
  }

  Future<void> fetchData() async {
    if (selectedDevice.isEmpty) return;
    
    try {
      final response = await http.get(
        Uri.parse('${selectedDevice['ip']}/data')
      ).timeout(const Duration(seconds: 3));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          temperature = (data['temp'] ?? 0).toDouble();
          humidity = (data['humidity'] ?? 0).toDouble();
          ledState = data['led'] == 1;
        });
        print('📊 Data: ${temperature.toStringAsFixed(1)}°C, ${humidity.toStringAsFixed(1)}%');
      }
    } catch (e) {
      print('Failed to fetch data: $e');
      setState(() {
        isConnected = false;
      });
    }
  }

  Future<void> controlLED(bool turnOn) async {
    if (selectedDevice.isEmpty) return;
    
    try {
      String endpoint = turnOn ? '/led/on' : '/led/off';
      await http.get(Uri.parse('${selectedDevice['ip']}$endpoint'));
      setState(() => ledState = turnOn);
      print('💡 LED turned ${turnOn ? "ON" : "OFF"}');
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  void dispose() {
    scanTimer?.cancel();
    dataTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('ESP32 Control', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isConnected ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isConnected ? 'Connected' : 'Disconnected',
                  style: TextStyle(color: isConnected ? Colors.green : Colors.red),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Device Credentials Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.grey.shade900, Colors.grey.shade800]),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.cyan.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.vpn_key, color: Colors.cyan),
                      SizedBox(width: 8),
                      Text('Device Credentials', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Text('Device ID: ', style: TextStyle(color: Colors.grey)),
                            Expanded(
                              child: Text(widget.deviceId, 
                                style: const TextStyle(fontFamily: 'monospace', color: Colors.cyan, fontSize: 12),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy, size: 18),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Copied!'), duration: Duration(seconds: 1)),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text('Password: ', style: TextStyle(color: Colors.grey)),
                            Expanded(
                              child: Text(widget.devicePass,
                                style: const TextStyle(fontFamily: 'monospace', color: Colors.cyan, fontSize: 12),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy, size: 18),
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Connect Button
            if (!isConnected)
              ElevatedButton.icon(
                onPressed: isScanning ? null : connectToESP32,
                icon: isScanning 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.wifi),
                label: Text(isScanning ? 'Connecting...' : 'Connect to ESP32 (10.10.0.2)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),

            if (connectionError.isNotEmpty && !isConnected) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Text(connectionError, style: const TextStyle(color: Colors.red, fontSize: 12)),
              ),
            ],

            // Device Control (when connected)
            if (isConnected && selectedDevice.isNotEmpty) ...[
              const SizedBox(height: 20),
              
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Connected to ESP32', style: TextStyle(color: Colors.green)),
                          Text(
                            'IP: ${selectedDevice['ip']}',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // LED Control
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.grey.shade900, Colors.grey.shade800]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Text('LED Control', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: ledState ? Colors.yellow : Colors.grey.shade700,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Icon(Icons.lightbulb, size: 50, color: ledState ? Colors.black : Colors.grey.shade500),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () => controlLED(true),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          child: const Text('ON'),
                        ),
                        const SizedBox(width: 20),
                        ElevatedButton(
                          onPressed: () => controlLED(false),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          child: const Text('OFF'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Sensor Data
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.grey.shade900, Colors.grey.shade800]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Text('Live Sensor Data', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            const Icon(Icons.thermostat, size: 40, color: Colors.orange),
                            const SizedBox(height: 8),
                            Text('${temperature.toStringAsFixed(1)}°C', 
                                 style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.orange)),
                            const Text('Temperature', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                        Column(
                          children: [
                            const Icon(Icons.water_drop, size: 40, color: Colors.blue),
                            const SizedBox(height: 8),
                            Text('${humidity.toStringAsFixed(1)}%', 
                                 style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue)),
                            const Text('Humidity', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}