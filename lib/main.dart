import 'package:flutter/material.dart';

void main() {
  runApp(const UnitConverterApp());
}

class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yordanos - Unit Converter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E676),
          surface: Color(0xFF1E1E1E),
        ),
      ),
      home: const EmojiBackgroundWrapper(
        child: UnitConverterScreen(),
      ),
    );
  }
}

/// Full-Page Happy Emoji Background Pattern
class EmojiBackgroundWrapper extends StatelessWidget {
  final Widget child;

  const EmojiBackgroundWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Full screen dark background color
          Positioned.fill(
            child: Container(color: const Color(0xFF101410)),
          ),

          // 2. Full screen repeating Happy Emoji Grid
          Positioned.fill(
            child: Opacity(
              opacity: 0.12, // Subtle transparency for readability
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                ),
                itemBuilder: (context, index) {
                  return const Center(
                    child: Text(
                      '😊',
                      style: TextStyle(fontSize: 28),
                    ),
                  );
                },
              ),
            ),
          ),

          // 3. Foreground App Content
          Positioned.fill(
            child: SafeArea(child: child),
          ),
        ],
      ),
    );
  }
}

enum ConversionCategory { weight, area, length, temperature }

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  ConversionCategory _selectedCategory = ConversionCategory.weight;

  double _inputValue = 1.0;
  String _fromUnit = 'Feresula (ፈረሱላ)';
  String _toUnit = 'Kilograms (kg)';

  final Map<ConversionCategory, Map<String, double>> _unitConversionRates = {
    ConversionCategory.weight: {
      'Feresula (ፈረሱላ)': 17.0,
      'Quintal (ክንታል)': 100.0,
      'Kilograms (kg)': 1.0,
      'Grams (g)': 0.001,
      'Pounds (lbs)': 0.45359237,
    },
    ConversionCategory.area: {
      'Timad (ጢማድ)': 2500.0,
      'Gasha (ጋሻ)': 400000.0,
      'Square Meters (m²)': 1.0,
      'Hectares (ha)': 10000.0,
      'Acres': 4046.85642,
    },
    ConversionCategory.length: {
      'Meters (m)': 1.0,
      'Kilometers (km)': 1000.0,
      'Centimeters (cm)': 0.01,
      'Feet (ft)': 0.3048,
      'Inches (in)': 0.0254,
    },
  };

  void _onCategoryChanged(ConversionCategory category) {
    setState(() {
      _selectedCategory = category;
      if (category == ConversionCategory.temperature) {
        _fromUnit = 'Celsius (°C)';
        _toUnit = 'Fahrenheit (°F)';
      } else {
        final units = _unitConversionRates[category]!.keys.toList();
        _fromUnit = units[0];
        _toUnit = units[1];
      }
    });
  }

  double get _convertedValue {
    if (_selectedCategory == ConversionCategory.temperature) {
      return _convertTemperature(_inputValue, _fromUnit, _toUnit);
    }

    final rates = _unitConversionRates[_selectedCategory]!;
    final fromRate = rates[_fromUnit] ?? 1.0;
    final toRate = rates[_toUnit] ?? 1.0;

    final valueInBase = _inputValue * fromRate;
    return valueInBase / toRate;
  }

  double _convertTemperature(double value, String from, String to) {
    if (from == to) return value;

    double celsius = value;
    if (from == 'Fahrenheit (°F)') {
      celsius = (value - 32) * 5 / 9;
    } else if (from == 'Kelvin (K)') {
      celsius = value - 273.15;
    }

    if (to == 'Fahrenheit (°F)') {
      return (celsius * 9 / 5) + 32;
    } else if (to == 'Kelvin (K)') {
      return celsius + 273.15;
    }
    return celsius;
  }

  void _swapUnits() {
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
    });
  }

  List<String> get _currentUnits {
    if (_selectedCategory == ConversionCategory.temperature) {
      return ['Celsius (°C)', 'Fahrenheit (°F)', 'Kelvin (K)'];
    }
    return _unitConversionRates[_selectedCategory]!.keys.toList();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        children: [
          // Yordanos Home Header with Happy Emojis
          Column(
            children: const [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('😊 ', style: TextStyle(fontSize: 26)),
                  Text(
                    'YORDANOS',
                    style: TextStyle(
                      fontSize: 28,
                      // ✅ Correct
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                      color: Color(0xFF00E676),
                    ),
                  ),
                  Text(' 😊', style: TextStyle(fontSize: 26)),
                ],
              ),
              SizedBox(height: 4),
              Text(
                'Unit Converter',
                style: TextStyle(fontSize: 14, color: Colors.grey, letterSpacing: 1.2),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Category Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ConversionCategory.values.map((cat) {
                final isSelected = cat == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(
                      cat.name.toUpperCase(),
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: const Color(0xFF00E676),
                    backgroundColor: const Color(0xFF1E1E1E).withOpacity(0.9),
                    onSelected: (_) => _onCategoryChanged(cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),

          // Input Value Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E).withOpacity(0.92),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Value', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 8),
                TextField(
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Enter value',
                  ),
                  controller: TextEditingController(text: _inputValue.toString())
                    ..selection = TextSelection.collapsed(offset: _inputValue.toString().length),
                  onChanged: (val) {
                    setState(() {
                      _inputValue = double.tryParse(val) ?? 0.0;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Dropdowns & Swap Button
          Row(
            children: [
              Expanded(
                child: _buildUnitDropdown(_fromUnit, (val) {
                  if (val != null) setState(() => _fromUnit = val);
                }),
              ),
              IconButton(
                icon: const Icon(Icons.swap_horiz, color: Color(0xFF00E676), size: 32),
                onPressed: _swapUnits,
              ),
              Expanded(
                child: _buildUnitDropdown(_toUnit, (val) {
                  if (val != null) setState(() => _toUnit = val);
                }),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Result Display Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: const Color(0xFF222B22).withOpacity(0.95),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF00E676).withOpacity(0.4)),
            ),
            child: Column(
              children: [
                const Text('RESULT 😊', style: TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 1.2)),
                const SizedBox(height: 12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _convertedValue.toStringAsFixed(4).replaceAll(RegExp(r'([.]*0)(?!.*\d)'), ''),
                    style: const TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: Color(0xFF00E676)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(_toUnit, style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitDropdown(String selectedValue, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E).withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _currentUnits.contains(selectedValue) ? selectedValue : _currentUnits.first,
          isExpanded: true,
          dropdownColor: const Color(0xFF1E1E1E),
          items: _currentUnits.map((unit) {
            return DropdownMenuItem(
              value: unit,
              child: Text(unit, style: const TextStyle(fontSize: 13, color: Colors.white)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}