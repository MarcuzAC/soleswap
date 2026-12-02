import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/sneaker.dart';
import 'sneaker_repository.dart';

final sneakerRepositoryProvider = Provider<SneakerRepository>((ref) {
  return SneakerRepository();
});

final sneakersProvider = FutureProvider<List<Sneaker>>((ref) async {
  return ref.watch(sneakerRepositoryProvider).list();
});
