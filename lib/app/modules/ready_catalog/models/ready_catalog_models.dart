class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.name,
    required this.suggestedPrice,
    required this.alreadyAdded,
    this.unit,
    this.imageUrl,
  });

  final int id;
  final String name;
  final double suggestedPrice;
  final bool alreadyAdded;
  final String? unit;
  final String? imageUrl;

  factory CatalogItem.fromJson(Map<String, dynamic> json) => CatalogItem(
        id: int.tryParse('${json['catalog_product_id'] ?? json['id']}') ?? 0,
        name: json['name']?.toString() ?? '',
        suggestedPrice: double.tryParse('${json['suggested_price']}') ?? 0,
        alreadyAdded: json['already_added_to_store'] == true,
        unit: json['unit']?.toString(),
        imageUrl: json['image_url']?.toString(),
      );

  CatalogItem copyWith({bool? alreadyAdded}) => CatalogItem(
        id: id,
        name: name,
        suggestedPrice: suggestedPrice,
        alreadyAdded: alreadyAdded ?? this.alreadyAdded,
        unit: unit,
        imageUrl: imageUrl,
      );
}

class CatalogCategory {
  const CatalogCategory(
      {required this.id, required this.name, required this.total});

  final int id;
  final String name;
  final int total;

  factory CatalogCategory.fromJson(Map<String, dynamic> json) =>
      CatalogCategory(
        id: int.tryParse('${json['id']}') ?? 0,
        name: json['name']?.toString() ?? '',
        total: int.tryParse('${json['total']}') ?? 0,
      );
}

/// A selected item with the price and stock the shop is typing in.
class CatalogSelection {
  CatalogSelection(this.item)
      : price = item.suggestedPrice > 0
            ? formatCatalogPrice(item.suggestedPrice)
            : '',
        stock = '10';

  final CatalogItem item;
  String price;
  String stock;

  double? get priceValue {
    final value = double.tryParse(toEnglishDigits(price));
    return value != null && value > 0 && value.isFinite ? value : null;
  }

  int? get stockValue {
    final value = int.tryParse(toEnglishDigits(stock));
    return value != null && value >= 0 ? value : null;
  }
}

String formatCatalogPrice(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(2);

/// Bangla keyboards type ০-৯, which Dart cannot parse.
String toEnglishDigits(String value) => value.trim().replaceAllMapped(
      RegExp('[০-৯]'),
      (match) => '${match[0]!.codeUnitAt(0) - 0x09E6}',
    );
