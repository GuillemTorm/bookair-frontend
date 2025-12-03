import 'package:flutter/material.dart';
import '../../widgets/home_header.dart';
import '../../widgets/booking_form.dart';
import '../../widgets/destination_grid.dart';
import '../../widgets/promo_card.dart';
import '../../widgets/bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic>? user;
  const HomeScreen({Key? key, this.user}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _showBookingForm = false;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _bookingFormKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final name = (widget.user != null && widget.user!['firstName'] != null)
        ? widget.user!['firstName']
        : 'Usuari';
    return Scaffold(
      backgroundColor: Color(0xFF071233),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(
                name: name,
                onCreateBooking: () {
                  setState(() {
                    _showBookingForm = !_showBookingForm;
                  });
                  Future.delayed(Duration(milliseconds: 350), () {
                    final contextForm = _bookingFormKey.currentContext;
                    if (contextForm != null) {
                      Scrollable.ensureVisible(
                        contextForm,
                        duration: Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    }
                  });
                },
              ),
              AnimatedSwitcher(
                duration: Duration(milliseconds: 350),
                child: _showBookingForm
                    ? Column(
                        key: ValueKey('bookingForm'),
                        children: [
                          SizedBox(height: 12),
                          BookingForm(
                            key: _bookingFormKey,
                            onClose: () {
                              setState(() {
                                _showBookingForm = false;
                              });
                            },
                          ),
                          SizedBox(height: 18),
                        ],
                      )
                    : SizedBox.shrink(),
              ),
              Text(
                'Popular Destinations',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 12),
              DestinationGrid(),
              SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Latest Promotions',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'See All',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              PromoCard(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 2) {
            Navigator.pushNamed(context, '/mybookings');
          } else if (index == 3) {
            Navigator.pushNamed(context, '/promo');
          } else if (index == 4) {
            Navigator.pushNamed(context, '/profile');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/explore');
          }
        },
      ),
    );
  }
}
