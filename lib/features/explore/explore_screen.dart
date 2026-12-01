import 'package:flutter/material.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/models/sneaker.dart';
import '../../../../shared/widgets/section_heading.dart';
import '../../../../shared/widgets/sneaker_card.dart';

class ExploreScreen extends StatefulWidget {
  final Set<String> favourites;
  final Function(String) onFavourite;
  final Function(Sneaker) onProductTap;

  const ExploreScreen({
    super.key,
    required this.favourites,
    required this.onFavourite,
    required this.onProductTap,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final filtered = Sneaker.mockCatalogue.where((sneaker) {
      return '${sneaker.name} ${sneaker.brand}'
          .toLowerCase()
          .contains(search.toLowerCase());
    }).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('EXPLORE', style: AppTextStyles.h1),
            const SizedBox(height: 18),
            TextField(
              onChanged: (value) => setState(() => search = value),
              decoration: const InputDecoration(
                hintText: 'Search sneakers, brands...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeading(title: 'AVAILABLE SNEAKERS'),
            const SizedBox(height: 15),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('No sneakers found.'))
                  : GridView.builder(
                      itemCount: filtered.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 18,
                        crossAxisSpacing: 13,
                        childAspectRatio: 0.68,
                      ),
                      itemBuilder: (context, index) {
                        final sneaker = filtered[index];
                        return SneakerCard(
                          sneaker: sneaker,
                          isFavourite: widget.favourites.contains(sneaker.id),
                          onFavourite: () => widget.onFavourite(sneaker.id),
                          onTap: () => widget.onProductTap(sneaker),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
