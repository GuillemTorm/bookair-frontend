import 'package:flutter/material.dart';
import 'airport_autocomplete.dart';
import '../screens/flight_search_results.dart';
import 'passenger_class_dropdown.dart';

Widget _buildInputField({
  required IconData icon,
  required String hint,
  required TextEditingController controller,
  Widget? suffix,
  bool readOnly = false,
  String? label,
}) {
  return Container(
    decoration: BoxDecoration(
      color: Color(0xFF181A20),
      borderRadius: BorderRadius.circular(10),
    ),
    padding: EdgeInsets.symmetric(horizontal: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 6),
            child: Text(
              label,
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                readOnly: readOnly,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  prefixIcon: Icon(icon, color: Colors.white70),
                  suffixIcon: suffix,
                  hintText: hint,
                  hintStyle: TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class BookingForm extends StatefulWidget {
  final VoidCallback? onClose;
  const BookingForm({super.key, this.onClose});
  @override
  BookingFormState createState() => BookingFormState();
}

class BookingFormState extends State<BookingForm> {
  String tripType = 'oneway';
  String? fromCode;
  String? fromName;
  String? toCode;
  String? toName;
  DateTime? selectedDate;
  final TextEditingController departureDateController = TextEditingController();
  final TextEditingController passengerController = TextEditingController();
  bool _showPassengerDropdown = false;
  int _adults = 1;
  int _children = 0;
  int _infants = 0;
  String _flightClass = 'Economy';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: 420),
        margin: EdgeInsets.symmetric(vertical: 8),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Color(0xFF23262A),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Color.fromARGB((0.18 * 255).toInt(), 0, 0, 0),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: tripType == 'oneway'
                        ? Color(0xFF1565C0)
                        : Colors.white10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextButton(
                    onPressed: () => setState(() => tripType = 'oneway'),
                    child: Text(
                      'One Way',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: tripType == 'round'
                        ? Color(0xFF1565C0)
                        : Colors.white10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextButton(
                    onPressed: () => setState(() => tripType = 'round'),
                    child: Text(
                      'Round Trip',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Spacer(),
                if (widget.onClose != null)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(Icons.close, color: Colors.white70),
                      onPressed: widget.onClose,
                    ),
                  ),
              ],
            ),
            SizedBox(height: 18),
            AirportAutocomplete(
              onSelected: (code, name) {
                setState(() {
                  fromCode = code;
                  fromName = name;
                  toCode = null;
                  toName = null;
                });
              },
              isDestination: false,
            ),
            SizedBox(height: 12),
            AirportAutocomplete(
              onSelected: (code, name) {
                setState(() {
                  toCode = code;
                  toName = name;
                });
              },
              isDestination: true,
              originCode: fromCode,
            ),
            SizedBox(height: 12),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: ColorScheme.dark(
                          primary: Color(0xFF1565C0), // Color principal
                          onPrimary: Colors.white, // Color del text seleccionat
                          surface: Color(0xFF23262A), // Fons del calendari
                          onSurface: Colors.white70, // Color del text
                        ),
                        dialogBackgroundColor: Color(0xFF181A20),
                        textButtonTheme: TextButtonThemeData(
                          style: TextButton.styleFrom(
                            foregroundColor: Color(0xFF1565C0), // Botons
                          ),
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (picked != null) {
                  setState(() {
                    selectedDate = picked;
                    departureDateController.text =
                        '${picked.day}/${picked.month}/${picked.year}';
                  });
                }
              },
              child: AbsorbPointer(
                child: _buildInputField(
                  icon: Icons.calendar_today,
                  hint: 'Departure Date',
                  controller: departureDateController,
                  readOnly: true,
                  label: 'Departure Date',
                ),
              ),
            ),
            SizedBox(height: 12),
            Stack(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    print('Passenger and Class tapped');
                    setState(() {
                      _showPassengerDropdown = !_showPassengerDropdown;
                    });
                  },
                  child: AbsorbPointer(
                    child: _buildInputField(
                      icon: Icons.person,
                      hint: 'Passenger and Class',
                      controller: passengerController,
                      readOnly: true,
                    ),
                  ),
                ),
                if (_showPassengerDropdown)
                  Positioned(
                    top: 48,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      decoration: BoxDecoration(
                        color: Color(0xFF23262A),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.22),
                            blurRadius: 24,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: 340,
                          minWidth: 280,
                          maxWidth: 420,
                        ),
                        child: PassengerClassDropdown(
                          initialAdults: _adults,
                          initialChildren: _children,
                          initialInfants: _infants,
                          initialClass: _flightClass,
                          onDone: (adults, children, infants, flightClass) {
                            setState(() {
                              _adults = adults;
                              _children = children;
                              _infants = infants;
                              _flightClass = flightClass;
                              passengerController.text =
                                  '${adults} Adult, ${children} Child, ${infants} Infant, $flightClass';
                              _showPassengerDropdown = false;
                            });
                          },
                          onClose: () {
                            setState(() {
                              _showPassengerDropdown = false;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            AnimatedSwitcher(
              duration: Duration(milliseconds: 350),
              child: _showPassengerDropdown
                  ? PassengerClassDropdown(
                      initialAdults: _adults,
                      initialChildren: _children,
                      initialInfants: _infants,
                      initialClass: _flightClass,
                      onDone: (adults, children, infants, flightClass) {
                        setState(() {
                          _adults = adults;
                          _children = children;
                          _infants = infants;
                          _flightClass = flightClass;
                          passengerController.text =
                              '${adults} Adult, ${children} Child, ${infants} Infant, $flightClass';
                          _showPassengerDropdown = false;
                        });
                      },
                      onClose: () {
                        setState(() {
                          _showPassengerDropdown = false;
                        });
                      },
                    )
                  : SizedBox.shrink(),
            ),
            SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (fromCode != null && toCode != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FlightSearchResultsPage(
                          fromCode: fromCode,
                          fromName: fromName,
                          toCode: toCode,
                          toName: toName,
                          departureDate: selectedDate,
                          adults: _adults,
                          children: _children,
                          infants: _infants,
                          flightClass: _flightClass,
                        ),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1565C0),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                child: Text('SEARCH FLIGHTS'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
