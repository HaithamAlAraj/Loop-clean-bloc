class Stamp {
  final String id;
  final String? storeId;
  final String itemName;
  final String? description;
  final int totalSlots;
  final int completedSlots;
  final String iconName;
  final bool isCompleted;
  final String? shopName;

  const Stamp({
    required this.id,
    this.storeId,
    required this.itemName,
    this.description,
    required this.totalSlots,
    required this.completedSlots,
    this.iconName = '',
    this.isCompleted = false,
    this.shopName,
  });
}
