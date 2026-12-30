class AppLink {
  static const String server = "https://nobilmove-server.astronexsolutions.com/api"; 
  static const String imagesStatic = "https://nobilmove-server.astronexsolutions.com"; 

  static const String signupCustomer = "$server/auth/register/customer";
  static const String signupProvider = "$server/auth/register/provider";
  static const String login  = "$server/auth/login";
  static const String sendProviderOtp = "$server/auth/provider/send-otp";
  static const String verifyProviderOtp = "$server/auth/provider/verify-otp";

  static const String pricing  = "$server/customer/pricing";
  static const String countingNotAndOrders  = "$server/customer/counting-notifications-orders";
  static const String profile  = "$server/customer/profile";
  static const String customerGust  = "$server/auth/register/customer-gust";

  static const String myOrders  = "$server/orders";
  static const String createOrderFurniture  = "$server/orders/furniture";
  static const String createOrderTowing  = "$server/orders/towing";
  static const String createOrderPestControl = "$server/orders/pest-control";


  //provider
  static const String profileProvider  = "$server/providers/";
  static const String providerDashboard = "$server/providers/dashboard";
  static const String providerOrders = "$server/providers/orders";
  static const String transaction  = "$server/transaction";

  // General & Shared
  static const String cities = "$server/city";
  static const String services = "$server/services";
  static const String notifications = "$server/notification";
  static const String notificationsUnread = "$server/notification/unread-count";


}

