/// Path segments for [GoRouter]. Keep in sync with redirect rules in [app_router.dart].
abstract final class AppPaths {
  static const splash = "/splash";
  static const onboarding = "/onboarding";
  static const login = "/login";
  static const otp = "/otp";
  static const register = "/register";
  static const forgotPassword = "/forgot-password";

  static const home = "/home";
  static const search = "/search";
  static String turfDetail(String turfId) => "/turfs/$turfId";
  static String booking(String turfId) => "/booking/$turfId";
  static const myBookings = "/my-bookings";
  static String bookingDetail(String bookingId) => "/bookings/$bookingId";

  static const profile = "/profile";
  static const editProfile = "/profile/edit";
  static const settings = "/settings";
  static const notifications = "/notifications";
  static const bondhubot = "/bondhubot";
  static const checkout = "/checkout";

  static const turfOwnerDashboard = "/owner";
  static const turfOwnerTurfs = "/owner/turfs";
  static String turfOwnerTurfEditor(String turfId) => "/owner/turfs/$turfId/edit";
  static const turfOwnerBookings = "/owner/bookings";

  static const vendorDashboard = "/vendor";
  static const vendorProducts = "/vendor/products";
  static const vendorOrders = "/vendor/orders";

  static const adminDashboard = "/admin";
  static const adminUsers = "/admin/users";
  static const adminTurfs = "/admin/turfs";
  static const adminVendors = "/admin/vendors";

  // Parametric path patterns for GoRouter
  static const turfDetailPattern = "/turfs/:turfId";
  static const bookingPattern = "/booking/:turfId";
  static const bookingDetailPattern = "/bookings/:bookingId";
  static const turfOwnerTurfEditorPattern = "/owner/turfs/:turfId/edit";
}

/// Named routes for navigation helpers (`context.goNamed`, `pushNamed`).
abstract final class AppRouteNames {
  static const splash = "splash";
  static const onboarding = "onboarding";
  static const login = "login";
  static const otp = "otp";
  static const register = "register";
  static const forgotPassword = "forgotPassword";

  static const home = "home";
  static const search = "search";
  static const turfDetail = "turfDetail";
  static const booking = "booking";
  static const myBookings = "myBookings";
  static const bookingDetail = "bookingDetail";

  static const profile = "profile";
  static const editProfile = "editProfile";
  static const settings = "settings";
  static const notifications = "notifications";
  static const bondhubot = "bondhubot";
  static const checkout = "checkout";

  static const turfOwnerDashboard = "turfOwnerDashboard";
  static const turfOwnerTurfs = "turfOwnerTurfs";
  static const turfOwnerTurfEditor = "turfOwnerTurfEditor";
  static const turfOwnerBookings = "turfOwnerBookings";

  static const vendorDashboard = "vendorDashboard";
  static const vendorProducts = "vendorProducts";
  static const vendorOrders = "vendorOrders";

  static const adminDashboard = "adminDashboard";
  static const adminUsers = "adminUsers";
  static const adminTurfs = "adminTurfs";
  static const adminVendors = "adminVendors";
}
