import 'dart:io';
import 'dart:convert';

class Order {
  String item;
  String itemName;
  double price;
  String currency;
  int quantity;
  Order({
    required this.item,
    required this.itemName,
    required this.price,
    required this.currency,
    required this.quantity,
  });
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      item: json['Item'] as String,
      itemName: json['ItemName'] as String,
      price: (json['Price'] as num).toDouble(),
      currency: json['Currency'] as String,
      quantity: json['Quantity'] as int,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Item': item,
      'ItemName': itemName,
      'Price': price,
      'Currency': currency,
      'Quantity': quantity,
    };
  }
  @override
  String toString() {
    return '${item.padRight(8)} | ${itemName.padRight(20)} | '
        '${price.toStringAsFixed(2).padRight(8)} ${currency.padRight(4)} | '
        'x${quantity}';
  }
}

void main() async {
  String jsonString = '''
  [{"Item": "A1000","ItemName": "Iphone 15","Price": 1200,"Currency": "USD","Quantity": 1},
   {"Item": "A1001","ItemName": "Iphone 16","Price": 1500,"Currency": "USD","Quantity": 1}]
  ''';
  List<dynamic> jsonList = jsonDecode(jsonString);
  List<Order> orders = jsonList.map((json) => Order.fromJson(json)).toList();
  print('=' * 70);
  print('DANH SÁCH ĐƠN HÀNG HIỆN TẠI');
  print('=' * 70);
  print('Mã hàng  | Tên sản phẩm          | Giá         | SL');
  print('-' * 70);
  for (var order in orders) {
    print(order);
  }
  print('-' * 70);

  while (true) {
    print('\nChọn chức năng:');
    print('1. Thêm đơn hàng mới');
    print('2. Tìm kiếm đơn hàng theo tên sản phẩm');
    print('3. Thoát chương trình');
    stdout.write('Nhập lựa chọn (1-3): ');
    String? choice = stdin.readLineSync();

    if (choice == '1') {
      await addNewOrder(orders);
    } else if (choice == '2') {
      searchOrders(orders);
    } else if (choice == '3') {
      print('Thoát chương trình. Tạm biệt!');
      break;
    } else {
      print('Lựa chọn không hợp lệ. Vui lòng nhập lại.');
    }
  }
}

Future<void> addNewOrder(List<Order> orders) async {
  stdout.write('Nhập mã hàng (Item): ');
  String? item = stdin.readLineSync();
  if (item == null || item.trim().isEmpty) {
    print('Mã hàng không được để trống!');
    return;
  }

  stdout.write('Nhập tên sản phẩm (ItemName): ');
  String? itemName = stdin.readLineSync();
  if (itemName == null || itemName.trim().isEmpty) {
    print('Tên sản phẩm không được để trống!');
    return;
  }

  stdout.write('Nhập giá (Price): ');
  String? priceInput = stdin.readLineSync();
  double? price = double.tryParse(priceInput ?? '');
  if (price == null || price < 0) {
    print('Giá không hợp lệ!');
    return;
  }

  stdout.write('Nhập đơn vị tiền tệ (Currency, mặc định USD): ');
  String? currency = stdin.readLineSync();
  currency = (currency ?? '').trim().isEmpty ? 'USD' : currency!.trim();

  stdout.write('Nhập số lượng (Quantity): ');
  String? qtyInput = stdin.readLineSync();
  int? quantity = int.tryParse(qtyInput ?? '');
  if (quantity == null || quantity <= 0) {
    print('Số lượng không hợp lệ!');
    return;
  }
  Order newOrder = Order(
    item: item.trim(),
    itemName: itemName.trim(),
    price: price,
    currency: currency.trim(),
    quantity: quantity,
  );

  orders.add(newOrder);
  print('\nĐã thêm đơn hàng mới thành công!');
  print('\nDanh sách sau khi thêm:');
  print('-' * 70);
  for (var order in orders) {
    print(order);
  }
  print('-' * 70);
  await saveToFile(orders);
}

void searchOrders(List<Order> orders) {
  stdout.write('Nhập tên sản phẩm cần tìm: ');
  String? keyword = stdin.readLineSync();
  if (keyword == null || keyword.trim().isEmpty) {
    print('Từ khóa không được để trống!');
    return;
  }
  String searchKeyword = keyword.trim().toLowerCase();
  List<Order> results = orders.where((order) =>
      order.itemName.toLowerCase().contains(searchKeyword)).toList();

  if (results.isEmpty) {
    print('Không tìm thấy đơn hàng nào chứa "$searchKeyword"');
    return;
  }

  print('\nKết quả tìm kiếm (${results.length} đơn hàng):');
  print('-' * 70);
  for (var order in results) {
    print(order);
  }
  print('-' * 70);
}

Future<void> saveToFile(List<Order> orders) async {
  try {
    List<Map<String, dynamic>> jsonList =
        orders.map((order) => order.toJson()).toList();

    String jsonOutput = const JsonEncoder.withIndent('  ').convert(jsonList);

    File file = File('order.json');
    await file.writeAsString(jsonOutput);
    print('Đã lưu danh sách đơn hàng vào file: ${file.absolute.path}');
  } catch (e) {
    print('Lỗi khi ghi file: $e');
  }
}