import '../remote/linkapi.dart';
import '../../../../../core/class/crud.dart';

class OrderData {
  Crud crud;
  OrderData(this.crud);

  getData() async {
    var response = await crud.getData(AppLink.myOrders);
    return response.fold((l) => l, (r) => r);
  }
}
