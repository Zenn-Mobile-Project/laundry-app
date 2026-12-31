import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/laundry_illustration.dart';
import '../../../../core/widgets/service_image.dart';
import '../../data/models/booking_data.dart';
import 'delivery_address_screen.dart';

/// Step 3 - Schedule Pickup: calendar + time slots + Express Pickup toggle
class SchedulePickupScreen extends StatefulWidget {
  const SchedulePickupScreen({super.key, required this.booking});

  final BookingData booking;

  @override
  State<SchedulePickupScreen> createState() => _SchedulePickupScreenState();
}

class _SchedulePickupScreenState extends State<SchedulePickupScreen> {
  late DateTime _month;
  late DateTime _selectedDate;
  late String _selectedTime;
  late bool _express;

  static const _timeSlots = ['9:00 AM', '11:00 AM', '1:00 PM', '3:00 PM', '5:00 PM', '7:00 PM'];

  DateTime _slotDateTime(DateTime date, String slot) {
    final p = DateFormat('h:mm a').parse(slot);
    return DateTime(date.year, date.month, date.day, p.hour, p.minute);
  }

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    var date = widget.booking.date;
    var time = widget.booking.timeSlot;
    if (_isSameDay(date, now)) {
      // Avoid offering/keeping a slot that is already past today.
      String? firstFuture;
      for (final slot in _timeSlots) {
        if (_slotDateTime(date, slot).isAfter(now.add(const Duration(hours: 1)))) {
          firstFuture = slot;
          break;
        }
      }
      if (firstFuture == null) {
        date = DateTime(now.year, now.month, now.day + 1);
        time = _timeSlots.first;
      } else if (!_slotDateTime(date, time).isAfter(now)) {
        time = firstFuture;
      }
    }
    _selectedDate = date;
    _selectedTime = time;
    _month = DateTime(date.year, date.month);
    _express = widget.booking.expressPickup;
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday % 7; // Mon=1..Sun=7 -> Sun=0
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule Pickup', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const ServiceImage(icon: Icons.local_laundry_service, color: Color(0xFF7FB3C8), height: 128, borderRadius: 20, artKind: LaundryArtKind.basketTowels),
          const SizedBox(height: 20),
          const Text('Choose Date & Time', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 4),
          const Text('Select your preferred pickup time', style: TextStyle(color: AppColors.textGrey)),
          const SizedBox(height: 18),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  DateFormat('MMMM yyyy').format(_month),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Row(
            children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                .map((d) => Expanded(child: Center(child: Text(d, style: const TextStyle(color: AppColors.textGrey, fontSize: 13)))))
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.05,
            ),
            itemCount: leadingBlanks + daysInMonth,
            itemBuilder: (context, index) {
              if (index < leadingBlanks) return const SizedBox();
              final day = index - leadingBlanks + 1;
              final date = DateTime(_month.year, _month.month, day);
              final isPast = date.isBefore(DateTime(today.year, today.month, today.day));
              final selected = _isSameDay(date, _selectedDate);
              return InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: isPast ? null : () => setState(() => _selectedDate = date),
                child: Center(
                  child: CircleAvatar(
                    radius: 19,
                    backgroundColor: selected ? AppColors.primary : Colors.transparent,
                    child: Text(
                      '$day',
                      style: TextStyle(
                        color: selected ? Colors.white : (isPast ? Colors.grey.shade300 : AppColors.textDark),
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _timeSlots.map((slot) {
              final selected = slot == _selectedTime;
              final parsed = DateFormat('h:mm a').parse(slot);
              final slotDateTime = DateTime(
                _selectedDate.year,
                _selectedDate.month,
                _selectedDate.day,
                parsed.hour,
                parsed.minute,
              );
              final disabled = _isSameDay(_selectedDate, DateTime.now()) &&
                  slotDateTime.isBefore(DateTime.now());
              return ChoiceChip(
                label: Text(slot),
                selected: selected && !disabled,
                onSelected: disabled ? null : (_) => setState(() => _selectedTime = slot),
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: disabled
                      ? Colors.grey.shade400
                      : (selected ? Colors.white : AppColors.textDark),
                ),
                backgroundColor: Colors.white,
                side: BorderSide(color: selected ? AppColors.primary : Colors.grey.shade300),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F2F1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt, color: AppColors.primary),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Express Pickup', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark)),
                      Text('Within 1 Hour', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                    ],
                  ),
                ),
                const Text('+\$2.00', style: TextStyle(color: AppColors.textGrey)),
                const SizedBox(width: 6),
                Switch(
                  value: _express,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _express = v),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: PrimaryButton(
            text: 'Continue',
            onPressed: () {
              widget.booking.date = _selectedDate;
              widget.booking.timeSlot = _selectedTime;
              widget.booking.expressPickup = _express;
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => DeliveryAddressScreen(booking: widget.booking)),
              );
            },
          ),
        ),
      ),
    );
  }
}
