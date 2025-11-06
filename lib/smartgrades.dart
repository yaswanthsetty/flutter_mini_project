import 'package:flutter/material.dart';

void main() {
  runApp(const SmartGradesApp());
}

class SmartGradesApp extends StatelessWidget {
  const SmartGradesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartGrades',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const InputScreen(),
    );
  }
}

//-----------------------------------
// SCREEN 1: Input Screen
//-----------------------------------
class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  // Controllers for the text fields
  final _engController = TextEditingController();
  final _mathController = TextEditingController();
  final _sciController = TextEditingController();
  final _compController = TextEditingController();

  // Logic for "RESET" button
  void _resetFields() {
    setState(() {
      _engController.clear();
      _mathController.clear();
      _sciController.clear();
      _compController.clear();
    });
  }

  // Logic for "CALCULATE" button
  void _calculateAverage() {
    // Parse marks from text fields
    final double? eng = double.tryParse(_engController.text);
    final double? math = double.tryParse(_mathController.text);
    final double? sci = double.tryParse(_sciController.text);
    final double? comp = double.tryParse(_compController.text);

    // Validate that all fields have valid numbers
    if (eng == null || math == null || sci == null || comp == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid marks for all subjects')),
      );
      return;
    }

    // Create a list of marks and navigate to ResultScreen
    final List<double> marks = [eng, math, sci, comp];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(marks: marks),
      ),
    );
  }

  @override
  void dispose() {
    _engController.dispose();
    _mathController.dispose();
    _sciController.dispose();
    _compController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartGrades'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _engController,
              decoration: const InputDecoration(
                labelText: 'English',
                hintText: 'Enter mark',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _mathController,
              decoration: const InputDecoration(
                labelText: 'Maths',
                hintText: 'Enter mark',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _sciController,
              decoration: const InputDecoration(
                labelText: 'Science',
                hintText: 'Enter mark',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _compController,
              decoration: const InputDecoration(
                labelText: 'Computer',
                hintText: 'Enter mark',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _calculateAverage,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('CALCULATE'),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _resetFields,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.grey,
                    ),
                    child: const Text('RESET'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

//-----------------------------------
// SCREEN 2: Result Screen
//-----------------------------------
class ResultScreen extends StatefulWidget {
  final List<double> marks;

  const ResultScreen({super.key, required this.marks});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate total using reduce: marks.reduce((a, b) => a + b)
    // This adds all marks together: first + second + third + fourth
    final double total = widget.marks.reduce((a, b) => a + b);
    
    // Calculate average by dividing total by number of subjects
    final double average = total / widget.marks.length;

    // Determine remark and color based on average
    String remark;
    Color cardColor;

    if (average >= 90) {
      remark = 'Excellent!';
      cardColor = Colors.green;
    } else if (average >= 75) {
      remark = 'Good Job!';
      cardColor = Colors.blue;
    } else if (average >= 50) {
      remark = 'Keep Trying!';
      cardColor = Colors.orange;
    } else {
      remark = 'Need Improvement';
      cardColor = Colors.red;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Result'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Average Score:',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '${average.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 40),
                Card(
                  color: cardColor,
                  elevation: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Text(
                      remark,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Total: ${total.toStringAsFixed(1)} / ${widget.marks.length * 100}',
                  style: const TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
