import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../models/booking.dart';
import '../models/trek.dart';
import '../providers/bookings_provider.dart';
import '../providers/treks_provider.dart';
import '../screens/booking_details_screen.dart';

class BookingItem extends StatefulWidget {
  final Booking booking;

  const BookingItem({super.key, required this.booking});

  @override
  State<BookingItem> createState() => _BookingItemState();
}

class _BookingItemState extends State<BookingItem> {
  bool _expanded = false;
  FetchedTrek? _trek;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTrek();
  }

  Future<void> _loadTrek() async {
    final treksProvider = Provider.of<TreksProvider>(context, listen: false);
    try {
      final fetchedTrek = await treksProvider.fetchTrekById(
        widget.booking.trekId,
      );
      setState(() {
        _trek = fetchedTrek;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _trek = null;
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: const Text(
          'Cancel Booking',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to cancel this booking?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('No', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Yes', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldCancel == true) {
      try {
        await Provider.of<BookingsProvider>(
          context,
          listen: false,
        ).cancelBooking(widget.booking.id);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Booking canceled')));
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Widget _buildGlassShimmerPlaceholder() {
    return Card(
      color: Colors.grey.shade900,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade800.withValues(alpha: 0.5),
        highlightColor: Colors.grey.shade700.withValues(alpha: 0.3),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(
              height: 100,
              color: Colors.black.withValues(alpha: 0.2),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return _buildGlassShimmerPlaceholder();
    if (_trek == null) {
      return const ListTile(
        title: Text('Trek not found', style: TextStyle(color: Colors.white)),
      );
    }

    final trek = _trek!;

    return Card(
      color: Colors.grey.shade900,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Column(
        children: [
          // Header
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade800,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trek.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Booked on: ${DateFormat.yMMMd().format(widget.booking.bookedAt)}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: const Color(0xFF2E7D32), // trekking green
                  ),
                ],
              ),
            ),
          ),

          // Expanded section
          if (_expanded)
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.grey.shade800,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Payment Status: ${widget.booking.paid ? "Paid" : "Unpaid"}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: widget.booking.paid
                              ? const Color(0xFF2E7D32) // green for paid
                              : Colors.red.shade400, // red for unpaid
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => _confirmCancel(context),
                        tooltip: 'Cancel Booking',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Trek Difficulty: ${trek.difficulty}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Distance: ${trek.distanceKm} km',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Duration: ${trek.durationDays} days',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              BookingDetailsPage(booking: widget.booking),
                        ),
                      );
                    },
                    icon: const Icon(Icons.info_outline, color: Colors.white),
                    label: const Text(
                      'View Details',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
