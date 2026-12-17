import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'weather_data.dart';
import 'weather_service.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: AnimationHome(),
  ));
}

class AnimationHome extends StatefulWidget {
  const AnimationHome({super.key});

  @override
  State<AnimationHome> createState() => _AnimationHomeState();
}

class _AnimationHomeState extends State<AnimationHome> {
  int selectedPart = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animations & Weather API'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          const SizedBox(height: 15),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    selectedPart = 1;
                  });
                },
                child: const Text('Part A'),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    selectedPart = 2;
                  });
                },
                child: const Text('Part B'),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    selectedPart = 3;
                  });
                },
                child: const Text('Part C'),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    selectedPart = 4;
                  });
                },
                child: const Text('Weather'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: selectedPart == 1
                ? const ResizeBox()
                : selectedPart == 2
                    ? const SpinLogo()
                    : selectedPart == 3
                        ? const GalleryPage()
                        : const WeatherScreen(),
          ),
        ],
      ),
    );
  }
}

// PART A: IMPLICIT ANIMATION

class ResizeBox extends StatefulWidget {
  const ResizeBox({super.key});

  @override
  State<ResizeBox> createState() => _ResizeBoxState();
}

class _ResizeBoxState extends State<ResizeBox> {
  bool _big = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _big = !_big;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          width: _big ? 200 : 100,
          height: _big ? 200 : 100,
          decoration: BoxDecoration(
            color: _big ? Colors.orange : Colors.blue,
            borderRadius: BorderRadius.circular(_big ? 40 : 8),
          ),
        ),
      ),
    );
  }
}

// PART B: EXPLICIT ANIMATION

class SpinLogo extends StatefulWidget {
  const SpinLogo({super.key});

  @override
  State<SpinLogo> createState() => _SpinLogoState();
}

class _SpinLogoState extends State<SpinLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          return Transform.rotate(
            angle: _ctrl.value * 2 * math.pi,
            child: child,
          );
        },
        child: const FlutterLogo(size: 100),
      ),
    );
  }
}

// PART C: HERO TRANSITION

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gallery'),
      ),
      body: ListView.builder(
        itemCount: 5,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Hero(
              tag: 'item-' + index.toString(),
              child: CircleAvatar(
                backgroundColor: Colors.primaries[index],
                child: const Icon(
                  Icons.star,
                  color: Colors.white,
                ),
              ),
            ),
            title: Text('Item ' + (index + 1).toString()),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailPage(index: index),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final int index;

  const DetailPage({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Item ' + (index + 1).toString()),
      ),
      body: Center(
        child: Hero(
          tag: 'item-' + index.toString(),
          child: CircleAvatar(
            radius: 90,
            backgroundColor: Colors.primaries[index],
            child: const Icon(
              Icons.star,
              size: 90,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

// WEATHER API SCREEN

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController cityController =
      TextEditingController(text: 'Rawalpindi');

  final WeatherService weatherService = WeatherService();

  WeatherData? weather;
  bool isLoading = false;
  String? errorMessage;

  Future<void> searchWeather() async {
    final city = cityController.text.trim();

    if (city.isEmpty) {
      setState(() {
        errorMessage = 'Please enter a city name.';
        weather = null;
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      weather = null;
    });

    try {
      final result = await weatherService.getWeather(city);

      if (!mounted) return;

      setState(() {
        weather = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  String weatherDescription(int code) {
    if (code == 0) return 'Clear sky';
    if ([1, 2, 3].contains(code)) return 'Partly cloudy / overcast';
    if ([45, 48].contains(code)) return 'Fog';
    if ([51, 53, 55, 56, 57].contains(code)) return 'Drizzle';
    if ([61, 63, 65, 66, 67].contains(code)) return 'Rain';
    if ([71, 73, 75, 77].contains(code)) return 'Snow';
    if ([80, 81, 82].contains(code)) return 'Rain showers';
    if ([85, 86].contains(code)) return 'Snow showers';
    if ([95, 96, 99].contains(code)) return 'Thunderstorm';

    return 'Weather condition unavailable';
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Information'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: cityController,
              decoration: const InputDecoration(
                labelText: 'Enter city name',
                hintText: 'For example: Rawalpindi',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_city),
              ),
              onSubmitted: (_) => searchWeather(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : searchWeather,
                child: const Text('Get Weather'),
              ),
            ),
            const SizedBox(height: 20),
            if (isLoading)
              const CircularProgressIndicator(),
            if (errorMessage != null)
              Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            if (weather != null) ...[
              const Icon(
                Icons.wb_sunny,
                size: 65,
                color: Colors.orange,
              ),
              Text(
                weather!.city,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${weather!.temperature.toStringAsFixed(1)} °C',
                style: const TextStyle(fontSize: 35),
              ),
              Text(weatherDescription(weather!.weatherCode)),
              const Divider(height: 30),
              Text(
                'Feels like: ${weather!.feelsLike.toStringAsFixed(1)} °C',
              ),
              Text('Humidity: ${weather!.humidity}%'),
              Text(
                'Wind speed: ${weather!.windSpeed.toStringAsFixed(1)} km/h',
              ),
            ],
          ],
        ),
      ),
    );
  }
}
