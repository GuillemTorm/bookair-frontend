import 'package:flutter/material.dart';

// `DestinationGrid` mostra una graella d'exemples de destinacions.
// En una versió real, aquestes dades vindrien d'una API o d'una base de dades.
class DestinationGrid extends StatelessWidget {
  final List<String> items;
  const DestinationGrid({
    Key? key,
    this.items = const [
      'Dubai',
      'Casablanca',
      'Beijing',
      'Bali',
      'Bangkok',
      'Tokyo',
      'Singapore',
      'Berlin',
    ],
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // GridView.builder amb `shrinkWrap` perquè s'inclogui dins d'un SingleChildScrollView
    return GridView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final name = items[index];
        return Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    // Imatges placeholder generades per picsum
                    image: NetworkImage(
                      'https://picsum.photos/seed/${name.hashCode}/200/200',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            SizedBox(height: 6),
            Text(name, style: TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        );
      },
    );
  }
}
