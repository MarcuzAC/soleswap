import 'package:flutter/material.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/models/sneaker.dart';
import '../../../../shared/widgets/sneaker_card.dart';

class SavedScreen extends StatelessWidget {
  final Set<String> favourites;
  final Function(String) onFavourite;
  final Function(Sneaker) onProductTap;

  const SavedScreen({
    super.key,
    required this.favourites,
    required this.onFavourite,
    required this.onProductTap,
  });

  @override
  Widget build(BuildContext context) {
    final saved =
        Sneaker.mockCatalogue.where((s) => favourites.contains(s.id)).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('YOUR SAVED PAIRS', style: AppTextStyles.h1),
            const SizedBox(height: 20),
            Expanded(
              child: saved.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 55,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No saved sneakers yet.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      itemCount: saved.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 18,
                        crossAxisSpacing: 13,
                        childAspectRatio: 0.68,
                      ),
                      itemBuilder: (context, index) {
                        final sneaker = saved[index];
                        return SneakerCard(
                          sneaker: sneaker,
                          isFavourite: true,
                          onFavourite: () => onFavourite(sneaker.id),
                          onTap: () => onProductTap(sneaker),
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
