import 'shop.dart';

/// Pickers for the shop form, from the public `/categories` and `/localities`.
class Catalog {
  const Catalog({required this.categories, required this.localities});
  final List<CategoryRef> categories;
  final List<LocalityRef> localities;
}
