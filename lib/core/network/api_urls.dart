class ApiUrls {
  ApiUrls._();

  static const String profileList = 'v1/profile/list/';

  // Module Banner endpoints
  static const String moduleBannerList = 'v1/module/banner/list/';
  static const String moduleBannerCreate = 'v1/module/banner/create/';
  static String moduleBannerDetail(int id) => 'v1/module/banner/$id/';

  // Module Ads endpoints
  static const String moduleAdsList = 'v1/module/ads/list/';
  static const String moduleAdsCreate = 'v1/module/ads/create/';
  static String moduleAdsDetail(int id) => 'v1/module/ads/$id/';

  // Module endpoints
  static const String moduleList = 'v1/module/modules/list/';
  static const String moduleCreate = 'v1/module/modules/create/';
  static String moduleDetail(int id) => 'v1/module/modules/$id/';

  static const String helpList = 'v1/policy/help/get/';
  static const String helpCreate = 'v1/policy/help/create/';
  static String helpUpdate(int id) => 'v1/policy/help/update/$id/';
  static String helpDelete(int id) => 'v1/policy/help/delete/$id/';

  // Privacy APIs
  static const String privacyGet = 'v1/policy/privacy/get/';
  static const String privacyHeader = 'v1/policy/privacy/header/';
  static const String privacyCreate = 'v1/policy/privacy/create/';
  static const String privacyUpdate = 'v1/policy/privacy/update/';
  static const String privacyDelete = 'v1/policy/privacy/delete/';

  static const String termsGet = 'v1/policy/terms/get/';
  static const String termsHeader = 'v1/policy/terms/header/';
  static const String termsCreate = 'v1/policy/terms/create/';
  static const String termsUpdate = 'v1/policy/terms/update/';
  static const String termsDelete = 'v1/policy/terms/delete/';
}