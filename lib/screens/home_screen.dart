import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'tasks_screen_clean.dart';
import 'timer_screen.dart';
import '../providers/task_provider.dart';
import '../services/preferences_service.dart';
import '../services/quote_service.dart';
import '../services/location_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PreferencesService _prefs = PreferencesService();
  final QuoteService _quoteService = QuoteService();
  final LocationService _locationService = LocationService();
  String _quote = '"Focus on being productive, not busy."';
  bool _loadingQuote = false;
  String? _currentLocation;

  @override
  void initState() {
    super.initState();
    _loadQuote();
  }

  Future<void> _loadQuote() async {
    setState(() => _loadingQuote = true);
    final quote = await _quoteService.fetchRandomQuote();
    setState(() {
      _quote = quote;
      _loadingQuote = false;
    });
  }

  Future<void> _getLocation() async {
    try {
      final locationString = await _locationService.getLocationString();
      if (mounted) {
        setState(() => _currentLocation = locationString);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location: $locationString'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location error: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  String _formatFocusTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final taskProvider = Provider.of<TaskProvider>(context);
    final todayTasks = taskProvider.todayTasksCount;
    final totalFocusTime = _prefs.getTotalFocusTime();
    final currentStreak = _prefs.getCurrentStreak();

    return Scaffold(
      backgroundColor: const Color(0xFFF4EFFE),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const SizedBox.shrink(),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadQuote,
            tooltip: 'Refresh quote',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.05,
              vertical: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: width * 0.10,
                  color: Colors.deepPurple,
                ),

                const SizedBox(height: 12),

                Text(
                  'Welcome to Tasky!',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Track your tasks and stay productive.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: width * 0.024,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _loadingQuote
                      ? const Center(
                          child: SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : Text(
                          _quote,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: width * 0.024,
                            fontStyle: FontStyle.italic,
                            color: Colors.deepPurple,
                          ),
                        ),
                ),

                const SizedBox(height: 20),

                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    _statCard('$todayTasks', 'Tasks Today'),
                    _statCard(_formatFocusTime(totalFocusTime), 'Focus Time'),
                    _statCard('$currentStreak', 'Streak'),
                  ],
                ),

                const SizedBox(height: 20),

                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: [
                    _quickAction(Icons.add, 'Add Task', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TasksScreen(openAdd: true),
                        ),
                      );
                    }),
                    _quickAction(Icons.timer, 'Start Timer', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TimerScreen()),
                      );
                    }),
                    _quickAction(Icons.list, 'View Tasks', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TasksScreen()),
                      );
                    }),
                    _quickAction(Icons.location_on, 'Get Location', () {
                      _getLocation();
                    }),
                  ],
                ),

                const SizedBox(height: 12),

                if (_currentLocation != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _currentLocation!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statCard(String number, String label) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _quickAction(IconData icon, String label, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.deepPurple,
            child: Icon(icon, size: 24, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
