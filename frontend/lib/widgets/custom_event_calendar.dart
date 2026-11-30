import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../core/theme/app_theme.dart';

class CustomEventCalendar extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final Set<DateTime> eventDates;
  final Color markerColor;

  const CustomEventCalendar({
    Key? key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.eventDates,
    this.markerColor = const Color(0xFFC9A84C), // Default gold marker
  }) : super(key: key);

  @override
  State<CustomEventCalendar> createState() => _CustomEventCalendarState();
}

class _CustomEventCalendarState extends State<CustomEventCalendar> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.initialDate;
    _selectedDay = widget.initialDate;
  }

  List<dynamic> _getEventsForDay(DateTime day) {
    if (widget.eventDates.any((d) => isSameDay(d, day))) {
      return ['Event'];
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFF1A3C34),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: Color(0xFFC9A84C)),
                  const SizedBox(width: 8),
                  Text('Select Date', style: AppTheme.titleMedium.copyWith(color: Colors.white)),
                ],
              ),
            ),
            
            // Calendar
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TableCalendar(
                firstDay: widget.firstDate,
                lastDay: widget.lastDate,
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                eventLoader: _getEventsForDay,
                calendarStyle: CalendarStyle(
                  selectedDecoration: const BoxDecoration(
                    color: Color(0xFF1A3C34),
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: const Color(0xFF1A3C34).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    color: widget.markerColor,
                    shape: BoxShape.circle,
                  ),
                  markersMaxCount: 1,
                  markerSize: 6.0,
                  markerMargin: const EdgeInsets.only(top: 6.0),
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                  leftChevronIcon: const Icon(Icons.chevron_left, color: Color(0xFF1A3C34)),
                  rightChevronIcon: const Icon(Icons.chevron_right, color: Color(0xFF1A3C34)),
                ),
              ),
            ),

            // Actions
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('CANCEL', style: AppTheme.bodyMedium.copyWith(color: const Color(0xFF888888))),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC9A84C),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () => Navigator.pop(context, _selectedDay),
                    child: const Text('CONFIRM', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
