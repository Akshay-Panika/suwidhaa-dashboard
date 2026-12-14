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
  static const String privacyCreate = 'v1/policy/privacy/create/';
  static String privacyUpdate(int id) => 'v1/policy/privacy/update/$id/';
  static String privacyDelete(int id) => 'v1/policy/privacy/delete/$id/';


// Terms & Conditions APIs
  static const String termsGet = 'v1/policy/terms/get/';
  static const String termsCreate = 'v1/policy/terms/create/';
  static String termsUpdate(int id) => 'v1/policy/terms/update/$id/';
  static String termsDelete(int id) => 'v1/policy/terms/delete/$id/';

  // Delete Policy APIs
  static const String deletePolicyGet = 'v1/policy/delete/get/';
  static const String deletePolicyCreate = 'v1/policy/delete/create/';
  static String deletePolicyUpdate(int id) => 'v1/policy/delete/update/$id/';
  static String deletePolicyDelete(int id) => 'v1/policy/delete/delete/$id/';
}