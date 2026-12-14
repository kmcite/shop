import 'dart:async';

import 'package:shared_database/shared_database.dart';

import '../models/bulk_shipment_model.dart';
import '../models/customer_model.dart';
import '../models/sale_line_request.dart';
import '../models/sale_model.dart';
import '../models/shop_item_model.dart';

/// Data-access contract for the shop. Commands resolve it with
/// `ref.get<ShopRepository>()`; widgets should not touch it directly.
abstract interface class ShopRepository {
  /// Opens the shared database and makes sure the shop collections exist.
  Future<void> connect();

  /// All inventory items, sorted by name.
  Future<List<ShopItem>> getItems();

  /// All recorded sales, newest first.
  Future<List<ShopSale>> getSales();

  /// Credit customers, sorted by name.
  Future<List<ShopCustomer>> getCustomers();

  /// Ledger entries for one customer, newest first.
  Future<List<CustomerLedgerEntry>> getCustomerLedger(String customerId);

  /// All ledger entries (for list aggregates), newest first.
  Future<List<CustomerLedgerEntry>> getAllCustomerLedger();

  Future<String> upsertCustomer(ShopCustomer customer);

  Future<void> deleteCustomer(String id);

  /// Credit sale: deduct stock, write shop sale + ledger sale, optional payment.
  Future<void> sellToCustomer({
    required String customerId,
    required List<SaleLineRequest> lines,
    double amountPaid = 0,
    String note = '',
  });

  Future<void> recordCustomerPayment({
    required String customerId,
    required double amount,
    String note = '',
  });

  Future<String> addItem({
    required String name,
    required double price,
    required double costPrice,
    required int quantity,
    String? imagePath,
  });

  /// Adds [count] units bought at [unitCost] each. Stock grows and the
  /// item's cost becomes the weighted average across all purchases.
  Future<void> restock(
    ShopItem item, {
    required int count,
    required double unitCost,
  });

  Future<void> updateItem(ShopItem item);

  Future<void> deleteItem(String id);

  /// One receipt with multiple lines; all stock checks run before any write.
  Future<void> sellMany(List<SaleLineRequest> lines);

  /// Removes every record in the sales collection.
  Future<void> clearAllSales();

  /// Removes every record in the inventory collection.
  Future<void> clearAllItems();

  /// All bulk shipments, newest first (excluding completed when [activeOnly]).
  Future<List<BulkShipment>> getBulkShipments({bool activeOnly = false});

  Future<BulkShipment?> getBulkShipment(String id);

  Future<String> saveBulkShipment(BulkShipment shipment);

  Future<void> deleteBulkShipment(String id);

  /// Removes every bulk shipment record (in progress and completed).
  Future<void> clearAllBulkShipments();

  /// Emits when inventory, sales, or bulk records change on disk (shared DB).
  Stream<void> watchShopData();

  void setPreference(String key, String value);
  Future<String?> getPreference(String key);
  Future<void> clearPreference(String key);
}

/// [ShopRepository] backed by the cross-app [SharedDatabase].
class SharedDbShopRepository implements ShopRepository {
  SharedDbShopRepository();

  static const itemsCollection = 'shop_items';
  static const salesCollection = 'shop_sales';
  static const bulksCollection = 'shop_bulk_shipments';
  static const customersCollection = 'shop_customers';
  static const customerLedgerCollection = 'shop_customer_ledger';

  bool _connected = false;

  void _requireConnected() {
    if (!_connected) {
      throw StateError('Repository is not connected; run InitializeCommand.');
    }
  }

  @override
  Future<void> connect() async {
    await SharedDatabase.open();
    await SharedDatabase.ensureCollection(itemsCollection);
    await SharedDatabase.ensureCollection(salesCollection);
    await SharedDatabase.ensureCollection(bulksCollection);
    await SharedDatabase.ensureCollection(customersCollection);
    await SharedDatabase.ensureCollection(customerLedgerCollection);
    _connected = true;
  }

  @override
  Future<List<ShopItem>> getItems() async {
    _requireConnected();
    final records = await SharedDatabase.getAll(itemsCollection);
    return records.map(ShopItem.fromRecord).toList()..sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
  }

  @override
  Future<List<ShopSale>> getSales() async {
    _requireConnected();
    final records = await SharedDatabase.getAll(salesCollection);
    return records.map(ShopSale.fromRecord).toList()
      ..sort((a, b) => b.soldAt.compareTo(a.soldAt));
  }

  @override
  Future<String> addItem({
    required String name,
    required double price,
    required double costPrice,
    required int quantity,
    String? imagePath,
  }) {
    _requireConnected();
    return SharedDatabase.put(itemsCollection, {
      'name': name.trim(),
      'price': price,
      'quantity': quantity,
      'costPrice': costPrice,
      'imagePath': ?imagePath,
    });
  }

  @override
  Future<void> restock(
    ShopItem item, {
    required int count,
    required double unitCost,
  }) async {
    _requireConnected();
    if (count < 1) return;
    final newQty = item.quantity + count;
    // Weighted-average cost across all purchases. When no cost was ever
    // recorded, adopt the latest purchase cost as the baseline.
    final newCost = item.costPrice > 0
        ? (item.quantity * item.costPrice + count * unitCost) / newQty
        : unitCost;
    await SharedDatabase.put(
      itemsCollection,
      item.copyWith(quantity: newQty, costPrice: newCost).toData(),
      id: item.id,
    );
  }

  @override
  Future<void> updateItem(ShopItem item) {
    _requireConnected();
    return SharedDatabase.put(
      itemsCollection,
      item.toData(),
      id: item.id,
    );
  }

  @override
  Future<void> deleteItem(String id) {
    _requireConnected();
    return SharedDatabase.removeById(itemsCollection, id);
  }

  @override
  Future<void> sellMany(List<SaleLineRequest> requests) async {
    _requireConnected();
    if (requests.isEmpty) return;

    final items = <String, ShopItem>{};
    final deduct = <String, int>{};

    for (final req in requests) {
      if (req.count < 1) {
        throw StateError('Invalid quantity for ${req.item.name}.');
      }
      items[req.item.id] = req.item;
      deduct[req.item.id] = (deduct[req.item.id] ?? 0) + req.count;
    }

    for (final entry in deduct.entries) {
      final item = items[entry.key]!;
      if (item.quantity < entry.value) {
        throw StateError(
          'Not enough ${item.name} (have ${item.quantity}, need ${entry.value}).',
        );
      }
    }

    final soldAt = DateTime.now();
    final saleLines = <SaleLine>[];

    for (final req in requests) {
      saleLines.add(
        SaleLine(
          itemId: req.item.id,
          itemName: req.item.name,
          unitPrice: req.unitPrice,
          listPrice: req.item.price,
          costPrice: req.item.costPrice,
          quantity: req.count,
          total: req.unitPrice * req.count,
        ),
      );
    }

    for (final entry in deduct.entries) {
      final item = items[entry.key]!;
      final updated = item.copyWith(quantity: item.quantity - entry.value);
      await SharedDatabase.put(
        itemsCollection,
        updated.toData(),
        id: item.id,
      );
    }

    await SharedDatabase.put(salesCollection, {
      'soldAt': soldAt.toIso8601String(),
      'lines': saleLines.map((l) => l.toJson()).toList(),
      'total': saleLines.fold<double>(0, (s, l) => s + l.total),
      'quantity': saleLines.fold<int>(0, (s, l) => s + l.quantity),
    });
  }

  @override
  Future<List<ShopCustomer>> getCustomers() async {
    _requireConnected();
    final records = await SharedDatabase.getAll(customersCollection);
    return records.map(ShopCustomer.fromRecord).toList()..sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
  }

  @override
  Future<List<CustomerLedgerEntry>> getCustomerLedger(String customerId) async {
    _requireConnected();
    final all = await getAllCustomerLedger();
    return all.where((e) => e.customerId == customerId).toList();
  }

  @override
  Future<List<CustomerLedgerEntry>> getAllCustomerLedger() async {
    _requireConnected();
    final records = await SharedDatabase.getAll(customerLedgerCollection);
    return records.map(CustomerLedgerEntry.fromRecord).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<String> upsertCustomer(ShopCustomer customer) {
    _requireConnected();
    return SharedDatabase.put(
      customersCollection,
      customer.toData(),
      id: customer.id.isEmpty ? null : customer.id,
    );
  }

  @override
  Future<void> deleteCustomer(String id) async {
    _requireConnected();
    final ledger = await getCustomerLedger(id);
    for (final entry in ledger) {
      await SharedDatabase.removeById(customerLedgerCollection, entry.id);
    }
    await SharedDatabase.removeById(customersCollection, id);
  }

  @override
  Future<void> sellToCustomer({
    required String customerId,
    required List<SaleLineRequest> lines,
    double amountPaid = 0,
    String note = '',
  }) async {
    _requireConnected();
    if (lines.isEmpty) return;
    if (amountPaid < 0) {
      throw StateError('Payment cannot be negative.');
    }

    final items = <String, ShopItem>{};
    final deduct = <String, int>{};

    for (final req in lines) {
      if (req.count < 1) {
        throw StateError('Invalid quantity for ${req.item.name}.');
      }
      items[req.item.id] = req.item;
      deduct[req.item.id] = (deduct[req.item.id] ?? 0) + req.count;
    }

    for (final entry in deduct.entries) {
      final item = items[entry.key]!;
      if (item.quantity < entry.value) {
        throw StateError(
          'Not enough ${item.name} (have ${item.quantity}, need ${entry.value}).',
        );
      }
    }

    final soldAt = DateTime.now();
    final saleLines = <SaleLine>[];
    final creditLines = <CustomerSaleLine>[];

    for (final req in lines) {
      final total = req.unitPrice * req.count;
      saleLines.add(
        SaleLine(
          itemId: req.item.id,
          itemName: req.item.name,
          unitPrice: req.unitPrice,
          listPrice: req.item.price,
          costPrice: req.item.costPrice,
          quantity: req.count,
          total: total,
        ),
      );
      creditLines.add(
        CustomerSaleLine(
          itemId: req.item.id,
          itemName: req.item.name,
          quantity: req.count,
          unitPrice: req.unitPrice,
          total: total,
        ),
      );
    }

    final saleTotal = saleLines.fold<double>(
      0,
      (sum, line) => sum + line.total,
    );
    if (amountPaid > saleTotal + 0.005) {
      throw StateError(
        'Payment ${amountPaid.toStringAsFixed(2)} exceeds sale total '
        '${saleTotal.toStringAsFixed(2)}.',
      );
    }

    for (final entry in deduct.entries) {
      final item = items[entry.key]!;
      final updated = item.copyWith(quantity: item.quantity - entry.value);
      await SharedDatabase.put(
        itemsCollection,
        updated.toData(),
        id: item.id,
      );
    }

    final saleId = await SharedDatabase.put(salesCollection, {
      'soldAt': soldAt.toIso8601String(),
      'lines': saleLines.map((l) => l.toJson()).toList(),
      'total': saleTotal,
      'quantity': saleLines.fold<int>(0, (s, l) => s + l.quantity),
      'customerId': customerId,
      'amountPaid': amountPaid,
      'credit': true,
    });

    await SharedDatabase.put(customerLedgerCollection, {
      'customerId': customerId,
      'kind': CustomerLedgerKind.sale.name,
      'createdAt': soldAt.toIso8601String(),
      'lines': creditLines.map((l) => l.toJson()).toList(),
      'amount': 0,
      'note': note.trim(),
      'shopSaleId': saleId,
    });

    if (amountPaid > 0) {
      await SharedDatabase.put(customerLedgerCollection, {
        'customerId': customerId,
        'kind': CustomerLedgerKind.payment.name,
        'createdAt': soldAt
            .add(const Duration(milliseconds: 1))
            .toIso8601String(),
        'lines': <Map<String, dynamic>>[],
        'amount': amountPaid,
        'note': note.trim().isEmpty ? 'Paid with sale' : note.trim(),
        'shopSaleId': saleId,
      });
    }
  }

  @override
  Future<void> recordCustomerPayment({
    required String customerId,
    required double amount,
    String note = '',
  }) async {
    _requireConnected();
    if (amount <= 0) {
      throw StateError('Payment must be greater than zero.');
    }
    await SharedDatabase.put(customerLedgerCollection, {
      'customerId': customerId,
      'kind': CustomerLedgerKind.payment.name,
      'createdAt': DateTime.now().toIso8601String(),
      'lines': <Map<String, dynamic>>[],
      'amount': amount,
      'note': note.trim(),
    });
  }

  @override
  Future<void> clearAllSales() {
    _requireConnected();
    return SharedDatabase.removeAll(salesCollection);
  }

  @override
  Future<void> clearAllItems() {
    _requireConnected();
    return SharedDatabase.removeAll(itemsCollection);
  }

  @override
  Future<List<BulkShipment>> getBulkShipments({bool activeOnly = false}) async {
    _requireConnected();
    final records = await SharedDatabase.getAll(bulksCollection);
    final bulks = records.map(BulkShipment.fromRecord).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (!activeOnly) return bulks;
    return bulks.where((b) => b.status.isActive).toList();
  }

  @override
  Future<BulkShipment?> getBulkShipment(String id) async {
    _requireConnected();
    final record = await SharedDatabase.getById(bulksCollection, id);
    if (record == null) return null;
    return BulkShipment.fromRecord(record);
  }

  @override
  Future<String> saveBulkShipment(BulkShipment shipment) {
    _requireConnected();
    return SharedDatabase.put(
      bulksCollection,
      shipment.toData(),
      id: shipment.id.isEmpty ? null : shipment.id,
    );
  }

  @override
  Future<void> deleteBulkShipment(String id) {
    _requireConnected();
    return SharedDatabase.removeById(bulksCollection, id);
  }

  @override
  Future<void> clearAllBulkShipments() {
    _requireConnected();
    return SharedDatabase.removeAll(bulksCollection);
  }

  @override
  Stream<void> watchShopData() {
    _requireConnected();
    late final StreamController<void> controller;
    final subs = <StreamSubscription<List<SharedRecord>>>[];

    void attach(String collection) {
      subs.add(
        SharedDatabase.watchCollection(collection).listen((_) {
          if (!controller.isClosed) controller.add(null);
        }),
      );
    }

    controller = StreamController<void>(
      onListen: () {
        attach(itemsCollection);
        attach(salesCollection);
        attach(bulksCollection);
        attach(customersCollection);
        attach(customerLedgerCollection);
      },
      onCancel: () async {
        for (final sub in subs) {
          await sub.cancel();
        }
        subs.clear();
      },
    );

    return controller.stream;
  }

  @override
  void setPreference(String key, String value) {
    _requireConnected();
    unawaited(SharedDatabase.setPreference(key, value));
  }

  @override
  Future<String?> getPreference(String key) {
    _requireConnected();
    return SharedDatabase.getPreference(key);
  }

  @override
  Future<void> clearPreference(String key) {
    _requireConnected();
    return SharedDatabase.removePreference(key);
  }
}
