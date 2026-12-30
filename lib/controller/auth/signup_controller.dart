import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/data/datasource/remote/linkapi.dart';
import '../../../core/class/status_request.dart';
import 'dart:io';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

class SignUpController extends GetxController {
  int selectedRole = 0; 
  StatusRequest statusRequest = StatusRequest.none;
  String selectedCountryCode = '+966';

  void setCountryCode(String code) {
    selectedCountryCode = code;
    update();
  }

  late TextEditingController nameController;
  late TextEditingController userNameController;
  late TextEditingController phoneController;
  late TextEditingController cityController;
  late TextEditingController serviceTypeController;
  late TextEditingController languageController;

  String? nationalIdPath;
  String? commercialRegisterPath;
  List<String> vehiclePhotosPaths = [];
  List<String> certificatesPaths = [];
  
  File? userImage; 
  final ImagePicker _picker = ImagePicker();

  void changeRole(int index) {
    selectedRole = index;
    update();
  }

  // 1. اختيار الصورة الشخصية (موجودة مسبقاً)
  void pickUserImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      userImage = File(pickedFile.path);
      update();
    }
  }

  // 2. دالة اختيار صورة الهوية الوطنية
  void pickNationalId() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      nationalIdPath = pickedFile.path;
      update(); // لتحديث الواجهة وظهور علامة الصح
    }
  }

  // 3. دالة اختيار صورة السجل التجاري
  void pickCommercialRegister() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      commercialRegisterPath = pickedFile.path;
      update();
    }
  }

  // 4. دالة اختيار عدة صور للمركبة
  void pickVehiclePhotos() async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage(
      imageQuality: 70,
    );
    if (pickedFiles.isNotEmpty) {
      // تحويل قائمة الـ XFile إلى قائمة مسارات النصية String
      vehiclePhotosPaths = pickedFiles.map((file) => file.path).toList();
      update();
    }
  }

  // 5. دالة اختيار عدة صور للشهادات
  void pickCertificates() async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage(
      imageQuality: 70,
    );
    if (pickedFiles.isNotEmpty) {
      certificatesPaths = pickedFiles.map((file) => file.path).toList();
      update();
    }
  }

  Future<void> signUp() async {
    final rawPhone = phoneController.text.trim();
    if (rawPhone.isEmpty || nameController.text.trim().isEmpty) {
      AppDialogs.showWarning(message: "Please fill in the required fields.".tr);
      return;
    }
    if (rawPhone.length != 9) {
      final isAr = Get.locale?.languageCode == 'ar';
      AppDialogs.showWarning(
        message: isAr ? "يجب أن يتكون رقم الهاتف من 9 أرقام" : "Phone number must be 9 digits",
      );
      return;
    }

    statusRequest = StatusRequest.loading;
    update();

    try {
      String url = selectedRole == 0
          ? AppLink.signupCustomer
          : AppLink.signupProvider;

      var request = http.MultipartRequest(
        "POST",
        Uri.parse(url),
      );

      // Common Fields
      request.fields['name'] = nameController.text.trim();
      request.fields['userName'] = userNameController.text.trim();
      request.fields['phoneNumber'] = "$selectedCountryCode$rawPhone";

      // Provider Fields
      if (selectedRole == 1) {
        request.fields['city'] =
            cityController.text.trim();

        request.fields['serviceType'] =
            serviceTypeController.text.trim();

        request.fields['language'] =
            languageController.text.trim().isEmpty
                ? "ar"
                : languageController.text.trim();
      }

      // Profile Image
      if (userImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'imageProfile',
            userImage!.path,
            filename: path.basename(userImage!.path),
          ),
        );
      }

      // Provider Documents
      if (selectedRole == 1) {
        if (nationalIdPath != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'nationalId',
              nationalIdPath!,
              filename: path.basename(nationalIdPath!),
            ),
          );
        }

        if (commercialRegisterPath != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'commercialRegister',
              commercialRegisterPath!,
              filename:
                  path.basename(commercialRegisterPath!),
            ),
          );
        }

        for (String filePath in vehiclePhotosPaths) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'vehiclePhotos',
              filePath,
              filename: path.basename(filePath),
            ),
          );
        }

        for (String filePath in certificatesPaths) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'certificates',
              filePath,
              filename: path.basename(filePath),
            ),
          );
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        statusRequest = StatusRequest.success;
        Get.offAllNamed("/login");
        AppDialogs.showSuccessDialog(
          title: "success".tr,
          message: "Account created successfully".tr,
        );
      } else {
        statusRequest = StatusRequest.failure;
        String errMsg = "An error occurred while signing up.".tr;
        try {
          final resData = jsonDecode(response.body);
          if (resData['message'] != null) errMsg = resData['message'].toString();
        } catch (_) {}
        AppDialogs.showError(message: errMsg);
      }
    } catch (e) {
      statusRequest = StatusRequest.failure;
      print("Signup Error: $e");
      AppDialogs.showError(message: "An error occurred while signing up.".tr);
    }

    update();
  }

  @override
  void onInit() {
    nameController = TextEditingController();
    userNameController = TextEditingController();
    phoneController = TextEditingController();
    cityController = TextEditingController();
    serviceTypeController = TextEditingController();
    languageController = TextEditingController();
    super.onInit();
    fetchCities();
  }

  List<Map<String, dynamic>> citiesList = [];
  bool isLoadingCities = false;

  Future<void> fetchCities() async {
    try {
      isLoadingCities = true;
      update();
      final res = await http.get(Uri.parse(AppLink.cities));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        citiesList = data.map((e) => Map<String, dynamic>.from(e)).toList();
        if (citiesList.isNotEmpty && cityController.text.isEmpty) {
          final isAr = Get.locale?.languageCode == 'ar';
          cityController.text = (isAr
              ? (citiesList[0]['nameAr'] ?? citiesList[0]['nameEn'])
              : (citiesList[0]['nameEn'] ?? citiesList[0]['nameAr'])).toString();
        }
      }
    } catch (e) {
      print("Error fetching cities: $e");
    } finally {
      isLoadingCities = false;
      update();
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    userNameController.dispose();
    phoneController.dispose();
    cityController.dispose();
    serviceTypeController.dispose();
    languageController.dispose();
    super.onClose();
  }
}