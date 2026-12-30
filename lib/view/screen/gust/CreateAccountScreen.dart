import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nobilmove_customer/core/class/crud.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'package:nobilmove_customer/core/widgets/country_code_picker.dart';
import 'package:nobilmove_customer/data/datasource/remote/linkapi.dart';
import 'package:nobilmove_customer/view/screen/gust/OrderSuccessScreen.dart';
import 'package:nobilmove_customer/view/widget/custom_text_field.dart';

class CreateAccountScreen extends StatefulWidget {
  final Map<String, dynamic> orderPayload;

  const CreateAccountScreen({Key? key, required this.orderPayload}) : super(key: key);

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _usernameController = TextEditingController();
  String _selectedCountryCode = '+966';

  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
  final Crud _crud = Crud();
  bool _isLoading = false;

  late AnimationController _fadeController;

  // Unified Theme Colors
  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandBlue = Color(0xFF0066CC);
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);
  static const Color brandSurface = Color(0xFFFBFBFD);

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _usernameController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Text(
                    "Profile picture".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: brandDarkText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Choose the source of the image you want to use".tr,
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: brandMuted, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPickerOption(
                        icon: Icons.camera_alt_rounded,
                        label: "The camera".tr,
                        onTap: () => _pickImage(ImageSource.camera),
                      ),
                      _buildPickerOption(
                        icon: Icons.photo_library_rounded,
                        label: "The Exhibition".tr,
                        onTap: () => _pickImage(ImageSource.gallery),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPickerOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pop(context);
        onTap();
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 140,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(width: 1.5, color: brandBlue.withOpacity(0.1)),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: brandBlue.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: brandBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: brandBlue),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w700,
                color: brandDarkText,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 500,
      );

      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void _showErrorSnackbar(String title, String message) {
    AppDialogs.showError(
      title: title,
      message: message,
    );
  }

  Future<Map<String, dynamic>> _createOrder(String token, int id) async {
    final Map<String, dynamic> details = Map<String, dynamic>.from(widget.orderPayload['details'] ?? {});
    final Map<String, dynamic> pricing = Map<String, dynamic>.from(widget.orderPayload['pricing'] ?? {});
    final String serviceType = details['serviceType']?.toString() ?? '';

    switch (serviceType) {
      case 'Furniture':
        return _createJsonOrder(
          url: AppLink.createOrderFurniture,
          token: token,
          body: {
            "userId": id,
            "houseSize": details['houseSize'],
            "floor": details['floor'],
            "hasElevator": details['hasElevator'],
            "pickupLat": details['pickupLat'],
            "pickupLng": details['pickupLng'],
            "dropoffLat": details['dropoffLat'],
            "dropoffLng": details['dropoffLng'],
            "total": pricing['total'],
            "delivery": pricing['delivery'],
          },
        );

      case 'Towing':
        return _createJsonOrder(
          url: AppLink.createOrderTowing,
          token: token,
          body: {
            "userId": id,
            "pickupLat": details['pickupLat'],
            "pickupLng": details['pickupLng'],
            "dropoffLat": details['dropoffLat'],
            "dropoffLng": details['dropoffLng'],
            "total": pricing['total'],
            "delivery": pricing['delivery'],
          },
        );
      case 'PestControl':
        return _createJsonOrder(
          url: AppLink.createOrderPestControl,
          token: token,
          body: {
            "userId": id,
            "serviceType": details['pestServiceType']?.toString() ?? "",
            "area": details['area']?.toString() ?? "",
            "total": pricing['total'],
            "delivery": pricing['delivery'],
          },
        );

      default:
        return {"success": false, "message": "Unknown service type"};
    }
  }

  Future<Map<String, dynamic>> _createJsonOrder({
    required String url,
    required String token,
    required Map<String, dynamic> body,
  }) async {
    final result = await _crud.postDataWithAuth(
      linkurl: url,
      data: body,
      token: token,
    );
    return result.fold(
      (error) => {"success": false, "message": error},
      (data) => {"success": true, "orderId": data['orderId']},
    );
  }

  void _submitData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final String fullPhoneNumber = "$_selectedCountryCode${_phoneController.text.trim()}";
    final String finalUserName = _usernameController.text.trim().isEmpty
        ? fullPhoneNumber
        : _usernameController.text.trim();

    final registrationResult = await _crud.postMultipartData(
      linkurl: AppLink.customerGust,
      fields: {
        "name": _nameController.text.trim(),
        "userName": finalUserName,
        "phoneNumber": fullPhoneNumber,
      },
      files: _profileImage != null ? [_profileImage!] : null,
      fileFieldName: "imageProfile",
    );

    if (!mounted) return;

    await registrationResult.fold(
      (errorMessage) async {
        setState(() => _isLoading = false);
        _showErrorSnackbar("Account creation failed".tr, errorMessage);
      },
      (responseBody) async {
        try {
          final token = responseBody['token']?.toString();
          final user = responseBody['user'];
          final id = responseBody['user']['id'];

          await LocalStorage.setUser(
            token: responseBody['token'],
            userId: responseBody['user']['id'],
            userName: responseBody['user']['userName'],
            phoneNumber: responseBody['user']['phoneNumber'],
            name: responseBody['user']['name'],
            role: responseBody['role'],
          );

          Map<String, dynamic> orderResult = {
            "success": false,
            "message": "Invalid Token",
          };
          if (token != null) {
            orderResult = await _createOrder(token, id);
          }

          if (!mounted) return;
          setState(() => _isLoading = false);

          if (orderResult["success"] != true) {
            _showErrorSnackbar(
              "Order could not be confirmed".tr,
              orderResult["message"]?.toString() ?? "Unexpected error occurred during order creation.",
            );
          }

          final Map<String, dynamic> finalDataToSend = {
            "customer_info": user,
            "token": token,
            "order_info": widget.orderPayload,
            "order_result": orderResult,
          };

          Navigator.pushAndRemoveUntil(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 600),
              pageBuilder: (context, animation, secondaryAnimation) =>
                  OrderSuccessScreen(apiData: finalDataToSend),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
            ),
            (route) => route.isFirst,
          );
        } catch (e, st) {
          debugPrint("Error after registration: $e");
          debugPrint("$st");
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final double screenWidth = mediaQuery.size.width;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: brandSurface,
      body: Stack(
        children: [
          // ======================== BACKGROUND BLOBS ========================
          Positioned(
            top: -screenWidth * 0.2,
            right: isRtl ? -screenWidth * 0.2 : null,
            left: isRtl ? null : -screenWidth * 0.2,
            child: Container(
              width: screenWidth * 0.8,
              height: screenWidth * 0.8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [brandBlue.withOpacity(0.12), brandBlue.withOpacity(0.0)],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -screenWidth * 0.1,
            left: isRtl ? -screenWidth * 0.3 : null,
            right: isRtl ? null : -screenWidth * 0.3,
            child: Container(
              width: screenWidth * 0.9,
              height: screenWidth * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [brandOrange.withOpacity(0.12), brandOrange.withOpacity(0.0)],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Custom App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
                            color: brandDarkText,
                            size: 18,
                          ),
                        ),
                        onPressed: () => Navigator.maybePop(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Create an account".tr,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: brandDarkText,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: FadeTransition(
                    opacity: _fadeController,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.0, 0.05),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: _fadeController,
                        curve: Curves.easeOutCubic,
                      )),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(24, 16, 24, mediaQuery.viewInsets.bottom + 120),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // ===== PROFILE PICTURE =====
                              Center(
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      height: 120,
                                      width: 120,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                        boxShadow: [
                                          BoxShadow(
                                            color: brandBlue.withOpacity(0.15),
                                            blurRadius: 24,
                                            offset: const Offset(0, 12),
                                          ),
                                        ],
                                        border: Border.all(color: Colors.white, width: 4),
                                        image: _profileImage != null
                                            ? DecorationImage(
                                                image: FileImage(_profileImage!),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                      ),
                                      child: _profileImage == null
                                          ? const Icon(
                                              Icons.person_rounded,
                                              size: 48,
                                              color: brandMuted,
                                            )
                                          : null,
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: GestureDetector(
                                        onTap: _showImagePickerOptions,
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: brandBlue,
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.white, width: 3),
                                            boxShadow: [
                                              BoxShadow(
                                                color: brandBlue.withOpacity(0.35),
                                                blurRadius: 10,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.camera_alt_rounded,
                                            size: 18,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 32),

                              Text(
                                "One last step to get started!".tr,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: brandDarkText,
                                  letterSpacing: -0.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Enter your details to track your request and facilitate communication with the service provider.".tr,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  color: brandMuted,
                                  height: 1.5,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 32),

                              // ===== INPUT FIELDS =====
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 24,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                  border: Border.all(color: Colors.black.withOpacity(0.04)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    _buildFieldLabel("Full name".tr),
                                    CustomTextField(
                                      controller: _nameController,
                                      labelText: "Example: Muhammad Ahmad".tr,
                                      prefixIcon: Icons.person_outline_rounded,
                                      keyboardType: TextInputType.name,
                                      validator: (value) {
                                        if (value == null || value.trim().isEmpty) {
                                          return "Please enter your first and last name.".tr;
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 24),

                                    _buildFieldLabel("Mobile number".tr),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CountryCodePicker(
                                          selectedCode: _selectedCountryCode,
                                          onChanged: (code) => setState(() => _selectedCountryCode = code),
                                          surfaceColor: brandSurface,
                                          textColor: brandDarkText,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: CustomTextField(
                                            controller: _phoneController,
                                            labelText: "5xxxxxxxx",
                                            hintText: "5xxxxxxxx",
                                            prefixIcon: Icons.phone_iphone_rounded,
                                            keyboardType: TextInputType.phone,
                                            inputFormatters: [
                                              LengthLimitingTextInputFormatter(9),
                                              FilteringTextInputFormatter.digitsOnly,
                                            ],
                                            textDirection: TextDirection.ltr,
                                            validator: (value) {
                                              if (value == null || value.trim().isEmpty) {
                                                return "Please enter your mobile number.".tr;
                                              }
                                              if (!RegExp(r'^[0-9]{9}$').hasMatch(value.trim())) {
                                                final isAr = Get.locale?.languageCode == 'ar';
                                                return isAr
                                                    ? "يجب أن يتكون رقم الهاتف من 9 أرقام"
                                                    : "Phone number must be 9 digits";
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 24),

                                    _buildFieldLabel("user name".tr),
                                    CustomTextField(
                                      controller: _usernameController,
                                      labelText: "ahmedmahmoud225",
                                      prefixIcon: Icons.alternate_email_rounded,
                                      keyboardType: TextInputType.text,
                                      textDirection: TextDirection.ltr,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.lock_rounded, size: 14, color: brandMuted),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Your data is protected and will only be used to complete your request.".tr,
                                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: brandMuted, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // ======================== BOTTOM FLOATING ACTION BUTTON ========================
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFFBFBFD).withOpacity(0.0),
                    const Color(0xFFFBFBFD),
                    const Color(0xFFFBFBFD),
                  ],
                ),
              ),
              child: _AnimatedSubmitButton(
                isLoading: _isLoading,
                onPressed: _submitData,
                themeColor: brandBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String text, {bool optional = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 4, left: 4),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: brandDarkText,
            ),
          ),
          if (optional) ...[
            const SizedBox(width: 6),
            Text(
              "(اختياري)",
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                color: brandMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnimatedSubmitButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback onPressed;
  final Color themeColor;

  const _AnimatedSubmitButton({
    Key? key,
    required this.isLoading,
    required this.onPressed,
    required this.themeColor,
  }) : super(key: key);

  @override
  State<_AnimatedSubmitButton> createState() => _AnimatedSubmitButtonState();
}

class _AnimatedSubmitButtonState extends State<_AnimatedSubmitButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: widget.isLoading 
              ? [widget.themeColor.withOpacity(0.6), widget.themeColor.withOpacity(0.6)]
              : [widget.themeColor, widget.themeColor.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.themeColor.withOpacity(_isPressed || widget.isLoading ? 0.15 : 0.35),
              blurRadius: _isPressed ? 10 : 20,
              offset: _isPressed ? const Offset(0, 4) : const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTapDown: widget.isLoading ? null : (_) => setState(() => _isPressed = true),
            onTapUp: widget.isLoading ? null : (_) => setState(() => _isPressed = false),
            onTapCancel: widget.isLoading ? null : () => setState(() => _isPressed = false),
            onTap: widget.isLoading ? null : () {
              HapticFeedback.mediumImpact();
              widget.onPressed();
            },
            borderRadius: BorderRadius.circular(20),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: widget.isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Account confirmation and creation".tr,
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.5),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
                        ),
                      ],
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
