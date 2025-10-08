import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tamil Calendar 2026',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const CalendarHomePage(title: 'Tamil Calendar 2026'),
    );
  }
}

class CalendarHomePage extends StatefulWidget {
  const CalendarHomePage({super.key, required this.title});

  final String title;

  @override
  State<CalendarHomePage> createState() => _CalendarHomePageState();
}

class _CalendarHomePageState extends State<CalendarHomePage> {
  Map<String, dynamic>? calendarData;
  bool isLoading = true;
  int currentMonthIndex = 0;

  @override
  void initState() {
    super.initState();
    loadCalendarData();
  }

  Future<void> loadCalendarData() async {
    try {
      final String response = await rootBundle.loadString('assets/calendar_data.json');
      final data = await json.decode(response);
      setState(() {
        calendarData = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error loading calendar data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange.shade600,
        foregroundColor: Colors.white,
        title: Text(widget.title),
        actions: [
          if (calendarData != null && calendarData!['months'] != null)
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: currentMonthIndex > 0
                      ? () {
                          setState(() {
                            currentMonthIndex--;
                          });
                        }
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: currentMonthIndex < calendarData!['months'].length - 1
                      ? () {
                          setState(() {
                            currentMonthIndex++;
                          });
                        }
                      : null,
                ),
              ],
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : calendarData == null
              ? const Center(child: Text('Error loading calendar data'))
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        // Year Header
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.orange.shade400, Colors.red.shade400],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${calendarData!['monthNameEn'] ?? calendarData!['months'][currentMonthIndex]['monthNameEn']} ${calendarData!['yearEn']}',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '${calendarData!['months'][currentMonthIndex]['monthNameTa']} ${calendarData!['yearNameTa']}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Month Navigation
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: currentMonthIndex > 0 ? () {
                                setState(() {
                                  currentMonthIndex--;
                                });
                              } : null,
                              icon: Icon(Icons.arrow_back, color: Colors.orange.shade700),
                            ),
                            Text(
                              'Month ${currentMonthIndex + 1} of ${calendarData!['months'].length}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade700,
                              ),
                            ),
                            IconButton(
                              onPressed: currentMonthIndex < calendarData!['months'].length - 1 ? () {
                                setState(() {
                                  currentMonthIndex++;
                                });
                              } : null,
                              icon: Icon(Icons.arrow_forward, color: Colors.orange.shade700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Calendar Grid
                        CalendarGrid(
                          monthData: calendarData!['months'][currentMonthIndex],
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}

class CalendarGrid extends StatelessWidget {
  final Map<String, dynamic> monthData;

  const CalendarGrid({super.key, required this.monthData});

  @override
  Widget build(BuildContext context) {
    final days = monthData['days'] as List<dynamic>;
    
    // Get the first day of the month to determine starting position
    final firstDay = days.isNotEmpty ? days[0] : null;
    final firstDayOfWeek = firstDay != null ? _getWeekdayNumber(firstDay['weekdayNameEn']) : 1;
    
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.orange.shade300, width: 2),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        children: [
          // Week header
          Container(
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10.0),
                topRight: Radius.circular(10.0),
              ),
            ),
            child: Row(
              children: [
                'Sun\nஞாயிறு',
                'Mon\nதிங்கள்',
                'Tue\nசெவ்வாய்',
                'Wed\nபுதன்',
                'Thu\nவியாழன்',
                'Fri\nவெள்ளி',
                'Sat\nசனி',
              ].map((day) => Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: Colors.orange.shade300),
                    ),
                  ),
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              )).toList(),
            ),
          ),
          // Calendar days
          ...List.generate(6, (weekIndex) {
            return Row(
              children: List.generate(7, (dayIndex) {
                final dayNumber = weekIndex * 7 + dayIndex + 1 - (firstDayOfWeek - 1);
                
                if (dayNumber <= 0 || dayNumber > days.length) {
                  return Expanded(
                    child: Container(
                      height: 80,
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(color: Colors.orange.shade300),
                          bottom: BorderSide(color: Colors.orange.shade300),
                        ),
                      ),
                    ),
                  );
                }
                
                final dayData = days[dayNumber - 1];
                return Expanded(
                  child: CalendarDayCell(dayData: dayData),
                );
              }),
            );
          }),
        ],
      ),
    );
  }

  int _getWeekdayNumber(String weekdayName) {
    switch (weekdayName.toLowerCase()) {
      case 'sunday': return 1;
      case 'monday': return 2;
      case 'tuesday': return 3;
      case 'wednesday': return 4;
      case 'thursday': return 5;
      case 'friday': return 6;
      case 'saturday': return 7;
      default: return 1;
    }
  }
}

class CalendarDayCell extends StatelessWidget {
  final Map<String, dynamic> dayData;

  const CalendarDayCell({super.key, required this.dayData});

  List<String> _getTamilEvents() {
    List<String> events = [];
    
    // Helper function to check if an event already exists (avoiding duplicates)
    bool _eventExists(String newEvent) {
      return events.any((existingEvent) => 
        existingEvent.contains(newEvent) || newEvent.contains(existingEvent));
    }
    
    // First, add explicit events from events array (these are higher priority)
    if (dayData['events'] != null && dayData['events'].isNotEmpty) {
      for (var event in dayData['events']) {
        if (event['nameTa'] != null && !_eventExists(event['nameTa'])) {
          events.add(event['nameTa']);
        }
      }
    }
    
    // Only add boolean flag events if they don't already exist
    if (dayData['isPournami'] == true && !_eventExists('பௌர்ணமி')) 
      events.add('பௌர்ணமி');
    if (dayData['isAmavasai'] == true && !_eventExists('அமாவாசை')) 
      events.add('அமாவாசை');
    if (dayData['isEkadasi'] == true && !_eventExists('ஏகாதசி')) 
      events.add('ஏகாதசி');
    if (dayData['isPradosham'] == true && !_eventExists('பிரதோஷம்')) 
      events.add('பிரதோஷம்');
    if (dayData['isKarthigai'] == true && !_eventExists('கார்த்திகை')) 
      events.add('கார்த்திகை');
    if (dayData['isShasti'] == true && !_eventExists('சஷ்டி')) 
      events.add('சஷ்டி');
    if (dayData['isSankataharaChaturthi'] == true && !_eventExists('சங்கடஹர சதுர்த்தி')) 
      events.add('சங்கடஹர சதுர்த்தி');
    if (dayData['isThiruvonam'] == true && !_eventExists('திருவோணம்')) 
      events.add('திருவோணம்');
    if (dayData['isKariNaal'] == true && !_eventExists('கரி நாள்')) 
      events.add('கரி நாள்');
    
    // Add notes if available and not already covered by existing events
    if (dayData['notesTa'] != null && 
        dayData['notesTa'].isNotEmpty && 
        dayData['notesTa'] != 'சாதாரண நாள்.' &&
        !_eventExists(dayData['notesTa'])) {
      events.add(dayData['notesTa']);
    }
    
    return events;
  }

  List<String> _getMuhurthamSlots() {
    List<String> slots = [];
    if (dayData['muhurthamSlots'] != null && dayData['muhurthamSlots'].isNotEmpty) {
      for (var slot in dayData['muhurthamSlots']) {
        if (slot['start'] != null && slot['end'] != null) {
          slots.add('${slot['start']}-${slot['end']}');
        }
      }
    }
    return slots;
  }

  bool _isHoliday() {
    // Check for Sundays
    if (dayData['weekdayNameEn'] == 'Sunday') {
      return true;
    }
    
    int englishDay = dayData['englishDay'] ?? 0;
    
    // Explicitly exclude days 13 and 14 (both normal days)
    if (englishDay == 13 || englishDay == 14) {
      return false;
    }
    
    // Check for government holidays only (not HinduFestival)
    if (dayData['events'] != null && dayData['events'].isNotEmpty) {
      for (var event in dayData['events']) {
        if (event['types'] != null && event['types'].contains('GovernmentHoliday')) {
          return true;
        }
      }
    }
    
    // Check for specific Pongal days (15, 16, 17 January only)
    if (englishDay >= 15 && englishDay <= 17) {
      return true;
    }
    
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final tamilEvents = _getTamilEvents();
    final hasEvents = tamilEvents.isNotEmpty;
    final isHoliday = _isHoliday(); // Check for all types of holidays
    final muhurthamSlots = _getMuhurthamSlots();
    
    return Container(
      height: 80,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: Colors.orange.shade300),
          bottom: BorderSide(color: Colors.orange.shade300),
        ),
        color: Colors.white, // Keep all backgrounds white like traditional calendar
      ),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // English and Tamil date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${dayData['englishDay']}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isHoliday ? Colors.red : Colors.black, // Red for all holidays (Sundays, Pongal, Government holidays)
                  ),
                ),
                Text(
                  '${dayData['tamilDay']}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
            // Tamil events
            if (hasEvents)
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < tamilEvents.length && i < 2; i++) // Reduced to 2 events max
                      Text(
                        tamilEvents[i],
                        style: TextStyle(
                          fontSize: 6,
                          color: Colors.red.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            // Show Muhurtham slots if available
            if (muhurthamSlots.isNotEmpty)
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < muhurthamSlots.length && i < 1; i++) // Show only 1 slot to save space
                      Text(
                        muhurthamSlots[i],
                        style: TextStyle(
                          fontSize: 5,
                          color: Colors.purple.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            // Show Thithi if available and no muhurtham slots
            if (muhurthamSlots.isEmpty && dayData['thithiTa'] != null)
              Text(
                dayData['thithiTa'].toString().split(' / ')[0], // Show first thithi only
                style: TextStyle(
                  fontSize: 6,
                  color: Colors.green.shade600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }
}
