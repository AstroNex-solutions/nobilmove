import '../../remote/linkapi.dart';
import '../../../../../core/class/crud.dart';

class LoginData {
  Crud crud;
  LoginData(this.crud);

  postData(String phoneNumber) async {
    print("Attempting to login with phoneNumber: $phoneNumber");
    print("Login URL: ${AppLink.login}");
    var response = await crud.postData(AppLink.login, {"phoneNumber": phoneNumber});
    print("Login Response: $response");
    return response.fold((l) => l, (r) => r);
  }
}
