import 'package:flutter/material.dart';

class PassengerClassDropdown extends StatefulWidget {
  final Function(int, int, int, String, int, int) onDone;
  final VoidCallback? onClose;
  final int initialAdults;
  final int initialChildren;
  final int initialInfants;
  final String initialClass;
  final int initialCabinBag;
  final int initialCheckedBag;
  const PassengerClassDropdown({
    Key? key,
    required this.onDone,
    this.onClose,
    this.initialAdults = 1,
    this.initialChildren = 0,
    this.initialInfants = 0,
    this.initialClass = 'Economy',
    this.initialCabinBag = 0,
    this.initialCheckedBag = 0,
  }) : super(key: key);

  @override
  State<PassengerClassDropdown> createState() => _PassengerClassDropdownState();
}

class _PassengerClassDropdownState extends State<PassengerClassDropdown> {
  int adults = 1;
  int children = 0;
  int infants = 0;
  String flightClass = 'Economy';
  int cabinBag = 0;
  int checkedBag = 0;

  @override
  void initState() {
    super.initState();
    adults = widget.initialAdults;
    children = widget.initialChildren;
    infants = widget.initialInfants;
    flightClass = widget.initialClass;
    cabinBag = widget.initialCabinBag;
    checkedBag = widget.initialCheckedBag;
  }

  Widget _buildCounter({
    required IconData icon,
    required String label,
    required String subLabel,
    required int value,
    required VoidCallback onAdd,
    required VoidCallback onRemove,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 6),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFF181A20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subLabel,
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.remove_circle_outline, color: Colors.white54),
                onPressed: value > 0 ? onRemove : null,
              ),
              Text(
                '$value',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              IconButton(
                icon: Icon(Icons.add_circle_outline, color: Colors.white54),
                onPressed: onAdd,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildClassSelector() {
    final classes = ['Economy', 'Premium Economy', 'Business', 'First Class'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Flight Class',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: classes.map((c) {
            final selected = flightClass == c;
            return ChoiceChip(
              label: Text(
                c,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.white70,
                ),
              ),
              selected: selected,
              selectedColor: Color(0xFF223E8A),
              backgroundColor: Color(0xFF181A20),
              checkmarkColor: Colors.white,
              onSelected: (_) => setState(() => flightClass = c),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'Passengers',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Spacer(),
                if (widget.onClose != null)
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.white70),
                    onPressed: widget.onClose,
                  ),
              ],
            ),
            SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCounter(
                      icon: Icons.person,
                      label: 'Adults',
                      subLabel: 'Age 12 and over',
                      value: adults,
                      onAdd: () => setState(() => adults++),
                      onRemove: () =>
                          setState(() => adults = adults > 1 ? adults - 1 : 1),
                    ),
                    _buildCounter(
                      icon: Icons.child_care,
                      label: 'Child',
                      subLabel: 'Age 2-11',
                      value: children,
                      onAdd: () => setState(() => children++),
                      onRemove: () => setState(
                        () => children = children > 0 ? children - 1 : 0,
                      ),
                    ),
                    _buildCounter(
                      icon: Icons.baby_changing_station,
                      label: 'Infant',
                      subLabel: 'Below Age 2',
                      value: infants,
                      onAdd: () => setState(() => infants++),
                      onRemove: () => setState(
                        () => infants = infants > 0 ? infants - 1 : 0,
                      ),
                    ),
                    SizedBox(height: 18),
                    _buildCounter(
                      icon: Icons.luggage,
                      label: 'Cabin Bag',
                      subLabel: 'Hand luggage',
                      value: cabinBag,
                      onAdd: () => setState(() => cabinBag++),
                      onRemove: () => setState(
                        () => cabinBag = cabinBag > 0 ? cabinBag - 1 : 0,
                      ),
                    ),
                    _buildCounter(
                      icon: Icons.work,
                      label: 'Checked Bag',
                      subLabel: 'Hold luggage',
                      value: checkedBag,
                      onAdd: () => setState(() => checkedBag++),
                      onRemove: () => setState(
                        () => checkedBag = checkedBag > 0 ? checkedBag - 1 : 0,
                      ),
                    ),
                    SizedBox(height: 18),
                    _buildClassSelector(),
                  ],
                ),
              ),
            ),
            SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF223E8A),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  widget.onDone(
                    adults,
                    children,
                    infants,
                    flightClass,
                    cabinBag,
                    checkedBag,
                  );
                  if (widget.onClose != null) widget.onClose!();
                },
                child: Text(
                  'DONE',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
