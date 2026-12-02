import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/cart/cart_provider.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/explore/explore_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/product_details/product_details_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/saved/saved_provider.dart';
import '../../features/saved/saved_repository.dart';
import '../../features/saved/saved_screen.dart';
import '../../shared/models/sneaker.dart';
import '../models/sneaker.dart' show Sneaker;

class MainNavigation extends ConsumerStatefulWidget {
  const MainNavigation({super.key});

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  int selectedIndex = 0;

  void openProduct(Sneaker sneaker) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(sneaker: sneaker),
      ),
    );
  }

  Future<void> toggleSaved(String id) async {
    final savedIds = ref.read(savedIdsProvider);
    final repo = ref.read(savedRepositoryProvider);
    try {
      if (savedIds.contains(id)) {
        await repo.unsave(id);
      } else {
        await repo.save(id);
      }
      ref.invalidate(savedProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update saved: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final savedIds = ref.watch(savedIdsProvider);
    final cartCount = ref.watch(cartCountProvider);

    final List<Widget> pages = [
      HomeScreen(
        favourites: savedIds,
        onFavourite: toggleSaved,
        onExplore: () => setState(() => selectedIndex = 1),
        onProductTap: openProduct,
      ),
      ExploreScreen(
        favourites: savedIds,
        onFavourite: toggleSaved,
        onProductTap: openProduct,
      ),
      CartScreen(onProductTap: openProduct),
      SavedScreen(
        favourites: savedIds,
        onFavourite: toggleSaved,
        onProductTap: openProduct,
      ),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Saved',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}