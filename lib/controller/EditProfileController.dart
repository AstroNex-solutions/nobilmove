import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'dart:convert';
import 'dart:io';
import 'package:nobilmove_customer/data/datasource/remote/linkapi.dart';
import 'package:nobilmove_customer/controller/profile_controller.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';

class EditProfileController extends GetxController {
  var isLoading = false.obs;
  var isSaving = false.obs;

  final nameController = TextEditingController();
  final userNameController = TextEditingController();
  
  var phoneNumber = ''.obs;
  var imageUrl = ''.obs; // رابط الصورة القادم من السيرفر
  var selectedLanguage = 'ar'.obs; 

  // متغير لحفظ الصورة المختارة من الجهاز
  var selectedImageFile = Rxn<File>();
  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    fetchProfileData();
  }

  // دالة لاختيار صورة من الاستوديو أو الكاميرا
  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70, // ضغط الصورة لتقليل حجم الرفع
      );
      if (pickedFile != null) {
        selectedImageFile.value = File(pickedFile.path);
      }
    } catch (e) {
      AppDialogs.showError(message: "failed_to_pick_image".tr);
    }
  }

  // جلب البيانات (GET)
  Future<void> fetchProfileData() async {
    try {
      isLoading.value = true;
      String? token = LocalStorage.getToken(); 

      final response = await http.get(
        Uri.parse(AppLink.profile),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        nameController.text = data['name'] ?? '';
        userNameController.text = data['userName'] ?? '';
        phoneNumber.value = data['phoneNumber'] ?? '';
        selectedLanguage.value = data['language'] ?? 'ar';
        imageUrl.value = data['imageProfile'] ?? '';
      } else {
        AppDialogs.showError(message: "failed_to_load_profile".tr);
      }
    } catch (e) {
      AppDialogs.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // تحديث البيانات ورفع الصورة (Multipart Request)
  Future<void> updateProfileData() async {
    String newName = nameController.text.trim();
    String newUserName = userNameController.text.trim();

    if (newName.isEmpty) {
      AppDialogs.showWarning(message: "name_cannot_be_empty".tr);
      return;
    }

    try {
      isSaving.value = true;
      String? token = LocalStorage.getToken();

      // استخدام MultipartRequest لدعم رفع الملفات والنصوص معاً
      var request = http.MultipartRequest('PUT', Uri.parse(AppLink.profile));
      
      // إضافة الهيدرز
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });

      // إضافة الحقول النصية
      request.fields['name'] = newName;
      request.fields['userName'] = newUserName;
      request.fields['language'] = selectedLanguage.value;

      // إضافة ملف الصورة إذا تم اختيار صورة جديدة
      if (selectedImageFile.value != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'imageProfile', // يجب أن يطابق الاسم المستلم بالـ backend
            selectedImageFile.value!.path,
          ),
        );
      }

      // إرسال الطلب واستقبال النتيجة
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var result = jsonDecode(response.body);
        if (result['success'] == true) {
          
          await LocalStorage.updateUserData(name: newName, userName: newUserName);
          await LocalStorage.updateLanguage(selectedLanguage.value);

          // 🛠️ [تحديث الـ ProfileController ديناميكياً]
          // نقوم بالتحقق أولاً إن كان الـ ProfileController محقوناً في الذاكرة لتجنب كراش التطبيق
          if (Get.isRegistered<ProfileController>()) {
            final ProfileController profileController = Get.find<ProfileController>();
            
            // الحل الأضمن والأنظف: استدعاء الدالة لجلب وتحديث كل شيء من السيرفر مباشرة بما فيها الصورة الجديدة
            profileController.fetchProfileData(); 
            
            // أو يمكنك تحديث القيم يدوياً فوراً دون طلب إضافي للسيرفر كالتالي:
            // profileController.name.value = newName;
            // if (result['data'] != null && result['data']['imageProfile'] != null) {
            //   profileController.imageUrl.value = result['data']['imageProfile'];
            // }
          }

          AppDialogs.showSuccess(message: "profile_updated_success".tr);
          Get.updateLocale(Locale(selectedLanguage.value));
          Get.back(); // العودة للشاشة السابقة وتظهر البيانات محدثة تلقائياً!
        }
      } else {
        AppDialogs.showError(message: "failed_to_update_profile".tr);
      }
    } catch (e) {
      AppDialogs.showError(message: e.toString());
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    userNameController.dispose();
    super.onClose();
  }
}