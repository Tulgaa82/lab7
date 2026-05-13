import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_tulgaa_lab/model.dart';
import 'package:flutter_tulgaa_lab/icondata.dart';

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage>
    with SingleTickerProviderStateMixin {
  // ⚠️  ЭНД ӨӨРИЙН OpenWeatherMap API KEY-г оруулна уу
  static const String _apiKey = '250bfabe88fcedb79afa4a18c18558bc';

  final List<Map<String, String>> _cities = [
    {'name': 'Ulaanbaatar', 'label': 'Улаанбаатар'},
    {'name': 'Erdenet',      'label': 'Эрдэнэт'},
    {'name': 'Darkhan',      'label': 'Дархан'},
    {'name': 'Dalanzadgad', 'label': 'Даланзадгад'},
    {'name': 'Choibalsan',   'label': 'Чойбалсан'},
    {'name': 'Khovd',        'label': 'Ховд'},
  ];

  String _selectedCity = 'Ulaanbaatar';
  WeatherData? _weatherData;
  bool _isLoading = false;
  String? _errorMessage;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _fetchWeather(_selectedCity);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // OpenWeatherMap API-с цаг агаарын мэдээлэл авах асинхрон функц
  Future<void> _fetchWeather(String city) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    _animController.reset();

    try {
      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather'
        '?q=$city&appid=$_apiKey&units=metric',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          _weatherData = WeatherData.fromJson(json);
          _isLoading = false;
        });
        _animController.forward();
      } else {
        setState(() {
          _errorMessage = 'Алдаа гарлаа: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Интернэт холболт шалгана уу.\n$e';
        _isLoading = false;
      });
    }
  }
  // Огноо форматлах
  String _formatDate(DateTime dt) {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${days[dt.weekday % 7]} $h:$m';
  }

  // Хотын монгол нэрийг буцаах
  String _getCityLabel(String name) {
    return _cities.firstWhere(
      (c) => c['name'] == name,
      orElse: () => {'label': name},
    )['label']!;
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _weatherData != null
        ? getGradientColors(_weatherData!.iconCode)
        : [const Color(0xFF29B6F6), const Color(0xFF0288D1)];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  // AppBar
  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Цаг Агаар',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          PopupMenuButton<String>(
            icon: const Row(
              children: [
                Icon(Icons.location_on, color: Colors.white),
                SizedBox(width: 4),
                Icon(Icons.arrow_drop_down, color: Colors.white),
              ],
            ),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onSelected: (city) {
              setState(() => _selectedCity = city);
              _fetchWeather(city);
            },
            itemBuilder: (context) => _cities
                .map(
                  (c) => PopupMenuItem<String>(
                    value: c['name'],
                    child: Row(
                      children: [
                        const Icon(Icons.location_city,
                            color: Color(0xFF29B6F6), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          c['label']!,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  // Үндсэн агуулга
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, color: Colors.white70, size: 64),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _fetchWeather(_selectedCity),
                icon: const Icon(Icons.refresh),
                label: const Text('Дахин оролдох'),
              ),
            ],
          ),
        ),
      );
    }
    if (_weatherData == null) return const SizedBox();

    return FadeTransition(
      opacity: _fadeAnim,
      child: _buildWeatherCard(_weatherData!),
    );
  }

  // Цаг агаарын мэдээллийн карт
  Widget _buildWeatherCard(WeatherData data) {
    final icon = getWeatherIcon(data.iconCode);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),

            // Хотын нэр
            Text(
              _getCityLabel(_selectedCity),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),

            // Шинэчлэгдсэн огноо
            Text(
              _formatDate(data.updatedAt),
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 20),

            // Температур
            Text(
              '${data.temperature.toStringAsFixed(1)}°',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 90,
                fontWeight: FontWeight.w200,
                height: 1,
              ),
            ),

            const SizedBox(height: 20),

            // Цаг агаарын icon (OpenWeatherMap icon эсвэл Material icon)
            _buildWeatherIcon(data.iconCode, icon),

            const SizedBox(height: 20),

            // Weather description
            Text(
              _capitalize(data.description),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),

            const SizedBox(height: 6),

            // Салхины хурд
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.air, color: Colors.white70, size: 18),
                const SizedBox(width: 4),
                Text(
                  'Wind: ${data.windSpeed.toStringAsFixed(1)} km/h',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // Tomorrow товч
            _buildNavButton(
              label: 'Tomorrow',
              onTap: () => _showComingSoon('Маргааш'),
            ),

            const SizedBox(height: 12),

            // Week товч
            _buildNavButton(
              label: 'Week',
              onTap: () => _showComingSoon('7 хоног'),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // OpenWeatherMap icon зураг эсвэл Material icon
  Widget _buildWeatherIcon(String iconCode, IconData fallbackIcon) {
    final iconUrl =
        'https://openweathermap.org/img/wn/${iconCode}@4x.png';
    return Column(
      children: [
        const SizedBox(height: 20),
        Image.network(
          iconUrl,
          width: 200,
          height: 200,
          errorBuilder: (_, __, ___) => Icon(
            fallbackIcon,
            size: 200,
            color: Colors.white,
          ),
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return Icon(fallbackIcon, size: 200, color: Colors.white70);
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // Навигацийн товч
  Widget _buildNavButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.25),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white38, width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  void _showComingSoon(String period) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$period-ийн мэдээлэл удахгүй нэмэгдэнэ!'),
        backgroundColor: Colors.black54,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}