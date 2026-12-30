import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'lang/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'login'**
  String get login;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @errorInLoginMethod.
  ///
  /// In en, this message translates to:
  /// **'error in login method: {error}'**
  String errorInLoginMethod(Object error);

  /// No description provided for @errorInLoginMethodCatch.
  ///
  /// In en, this message translates to:
  /// **'error in login method in catch: {error}'**
  String errorInLoginMethodCatch(Object error);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @selectionCashier.
  ///
  /// In en, this message translates to:
  /// **'Selection Cashier'**
  String get selectionCashier;

  /// No description provided for @cashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier {cashierId}'**
  String cashier(Object cashierId);

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @pleaseFillTheFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill the fields'**
  String get pleaseFillTheFields;

  /// No description provided for @addAddressFor.
  ///
  /// In en, this message translates to:
  /// **'Add Address for {userName}'**
  String addAddressFor(Object userName);

  /// No description provided for @userInfo.
  ///
  /// In en, this message translates to:
  /// **'Username: {userName}'**
  String userInfo(Object userName);

  /// No description provided for @phoneInfo.
  ///
  /// In en, this message translates to:
  /// **'Phone: {phoneNumber}'**
  String phoneInfo(Object phoneNumber);

  /// No description provided for @locationInformation.
  ///
  /// In en, this message translates to:
  /// **'Location Information'**
  String get locationInformation;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @street.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get street;

  /// No description provided for @buildingNo.
  ///
  /// In en, this message translates to:
  /// **'Building No.'**
  String get buildingNo;

  /// No description provided for @floorNo.
  ///
  /// In en, this message translates to:
  /// **'Floor No.'**
  String get floorNo;

  /// No description provided for @apartment.
  ///
  /// In en, this message translates to:
  /// **'Apartment'**
  String get apartment;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @additionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Additional Notes'**
  String get additionalNotes;

  /// No description provided for @addressType.
  ///
  /// In en, this message translates to:
  /// **'Address Type'**
  String get addressType;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add Address'**
  String get addAddress;

  /// No description provided for @pleaseFillAllRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all required fields (*)'**
  String get pleaseFillAllRequiredFields;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @zone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get zone;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'home'**
  String get home;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'work'**
  String get work;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'other'**
  String get other;

  /// No description provided for @selectType.
  ///
  /// In en, this message translates to:
  /// **'Select Type'**
  String get selectType;

  /// No description provided for @takeAway.
  ///
  /// In en, this message translates to:
  /// **'Take Away'**
  String get takeAway;

  /// No description provided for @viewOrders.
  ///
  /// In en, this message translates to:
  /// **'View Orders'**
  String get viewOrders;

  /// No description provided for @clearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear Cart'**
  String get clearCart;

  /// No description provided for @confirmClearCart.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove all items from the cart?'**
  String get confirmClearCart;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @clearAllItems.
  ///
  /// In en, this message translates to:
  /// **'Clear All Items ({itemCount})'**
  String clearAllItems(Object itemCount);

  /// No description provided for @applyOfferUsePoints.
  ///
  /// In en, this message translates to:
  /// **'Apply Offer / Use Points'**
  String get applyOfferUsePoints;

  /// No description provided for @offerCodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer\'s loyalty code or the reward item code.'**
  String get offerCodeDescription;

  /// No description provided for @enterOfferCode.
  ///
  /// In en, this message translates to:
  /// **'Enter Offer Code'**
  String get enterOfferCode;

  /// No description provided for @pleaseEnterOfferCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter a offer code'**
  String get pleaseEnterOfferCode;

  /// No description provided for @checkCode.
  ///
  /// In en, this message translates to:
  /// **'Check Code'**
  String get checkCode;

  /// No description provided for @applyOfferPoints.
  ///
  /// In en, this message translates to:
  /// **'Apply Points'**
  String get applyOfferPoints;

  /// No description provided for @applyDealCode.
  ///
  /// In en, this message translates to:
  /// **'Apply Deal Code'**
  String get applyDealCode;

  /// No description provided for @dealCodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer\'s deal code to check validity.'**
  String get dealCodeDescription;

  /// No description provided for @enterDealCode.
  ///
  /// In en, this message translates to:
  /// **'Enter Deal Code'**
  String get enterDealCode;

  /// No description provided for @pleaseEnterDealCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter a deal code'**
  String get pleaseEnterDealCode;

  /// No description provided for @checkDeal.
  ///
  /// In en, this message translates to:
  /// **'Check Deal'**
  String get checkDeal;

  /// No description provided for @applyDeal.
  ///
  /// In en, this message translates to:
  /// **'Apply Deal'**
  String get applyDeal;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @cartIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Cart is empty'**
  String get cartIsEmpty;

  /// No description provided for @addItemsToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Add items to get started'**
  String get addItemsToGetStarted;

  /// No description provided for @subTotal.
  ///
  /// In en, this message translates to:
  /// **'Sub Total'**
  String get subTotal;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @amountToPay.
  ///
  /// In en, this message translates to:
  /// **'Amount To Pay'**
  String get amountToPay;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @errorSavingPendingOrder.
  ///
  /// In en, this message translates to:
  /// **'Error saving pending order'**
  String get errorSavingPendingOrder;

  /// No description provided for @saveAsPending.
  ///
  /// In en, this message translates to:
  /// **'Save as Pending'**
  String get saveAsPending;

  /// No description provided for @dineIn.
  ///
  /// In en, this message translates to:
  /// **'Dine In'**
  String get dineIn;

  /// No description provided for @saveOrder.
  ///
  /// In en, this message translates to:
  /// **'Save Order'**
  String get saveOrder;

  /// No description provided for @makeAvailable.
  ///
  /// In en, this message translates to:
  /// **'Make Available'**
  String get makeAvailable;

  /// No description provided for @loadingOrders.
  ///
  /// In en, this message translates to:
  /// **'Loading orders...'**
  String get loadingOrders;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @searchOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Search Order Number'**
  String get searchOrderNumber;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders: {orderType}'**
  String orders(Object orderType);

  /// No description provided for @ordersCount.
  ///
  /// In en, this message translates to:
  /// **'({orderCount})'**
  String ordersCount(Object orderCount);

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @noOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'No orders found'**
  String get noOrdersFound;

  /// No description provided for @preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get preparing;

  /// No description provided for @readyForPickup.
  ///
  /// In en, this message translates to:
  /// **'Ready for Pickup'**
  String get readyForPickup;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items:'**
  String get items;

  /// No description provided for @noItems.
  ///
  /// In en, this message translates to:
  /// **'No items'**
  String get noItems;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @selectProduct.
  ///
  /// In en, this message translates to:
  /// **'Select Product'**
  String get selectProduct;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get searchProducts;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get confirmLogout;

  /// No description provided for @logoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Logout failed. Please try again.'**
  String get logoutFailed;

  /// No description provided for @tapToChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Tap to change photo'**
  String get tapToChangePhoto;

  /// No description provided for @leaveEmptyToKeepCurrent.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep current'**
  String get leaveEmptyToKeepCurrent;

  /// No description provided for @profileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdatedSuccessfully;

  /// No description provided for @failedToUpdateProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile'**
  String get failedToUpdateProfile;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @takeaway.
  ///
  /// In en, this message translates to:
  /// **'Takeaway'**
  String get takeaway;

  /// No description provided for @delivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @phone2.
  ///
  /// In en, this message translates to:
  /// **'Phone 2'**
  String get phone2;

  /// No description provided for @saveUser.
  ///
  /// In en, this message translates to:
  /// **'Save User'**
  String get saveUser;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'failed'**
  String get failed;

  /// No description provided for @searchNameOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Search Name or Phone Number'**
  String get searchNameOrPhone;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add User'**
  String get addUser;

  /// No description provided for @backToSearch.
  ///
  /// In en, this message translates to:
  /// **'Back to Search'**
  String get backToSearch;

  /// No description provided for @youCanSearchNow.
  ///
  /// In en, this message translates to:
  /// **'You can search now . . .'**
  String get youCanSearchNow;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @vodafoneCash.
  ///
  /// In en, this message translates to:
  /// **'Vodafone Cash'**
  String get vodafoneCash;

  /// No description provided for @bankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get bankTransfer;

  /// No description provided for @processPayment.
  ///
  /// In en, this message translates to:
  /// **'Process Payment'**
  String get processPayment;

  /// No description provided for @additionalDiscount.
  ///
  /// In en, this message translates to:
  /// **'Additional Discount'**
  String get additionalDiscount;

  /// No description provided for @enterDiscountAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter discount amount'**
  String get enterDiscountAmount;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @addAccountSplit.
  ///
  /// In en, this message translates to:
  /// **'Add account split'**
  String get addAccountSplit;

  /// No description provided for @amountPaidByCustomer.
  ///
  /// In en, this message translates to:
  /// **'Amount Paid by Customer (for change calculation)'**
  String get amountPaidByCustomer;

  /// No description provided for @enterAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Enter amount paid'**
  String get enterAmountPaid;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @productDiscounts.
  ///
  /// In en, this message translates to:
  /// **'Product Discounts:'**
  String get productDiscounts;

  /// No description provided for @additionalDiscountColon.
  ///
  /// In en, this message translates to:
  /// **'Additional Discount:'**
  String get additionalDiscountColon;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount:'**
  String get totalAmount;

  /// No description provided for @splitPayments.
  ///
  /// In en, this message translates to:
  /// **'Split Payments:'**
  String get splitPayments;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @changeDue.
  ///
  /// In en, this message translates to:
  /// **'Change Due'**
  String get changeDue;

  /// No description provided for @returnChange.
  ///
  /// In en, this message translates to:
  /// **'Return {change} EGP to customer'**
  String returnChange(Object change);

  /// No description provided for @insufficientPayment.
  ///
  /// In en, this message translates to:
  /// **'Insufficient Payment'**
  String get insufficientPayment;

  /// No description provided for @customerOwes.
  ///
  /// In en, this message translates to:
  /// **'Customer still owes {amount} EGP'**
  String customerOwes(Object amount);

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @exactAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Exact amount paid - no change due'**
  String get exactAmountPaid;

  /// No description provided for @checkDue.
  ///
  /// In en, this message translates to:
  /// **'Check Due'**
  String get checkDue;

  /// No description provided for @pleaseAddPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one payment method'**
  String get pleaseAddPaymentMethod;

  /// No description provided for @failedToCompleteOrder.
  ///
  /// In en, this message translates to:
  /// **'Failed to complete order: {error}'**
  String failedToCompleteOrder(Object error);

  /// No description provided for @confirmAndPay.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Pay'**
  String get confirmAndPay;

  /// No description provided for @noDescriptionAvailable.
  ///
  /// In en, this message translates to:
  /// **'No description available'**
  String get noDescriptionAvailable;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @extras.
  ///
  /// In en, this message translates to:
  /// **'Extras'**
  String get extras;

  /// No description provided for @addons.
  ///
  /// In en, this message translates to:
  /// **'Addons'**
  String get addons;

  /// No description provided for @totalColon.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalColon;

  /// No description provided for @selectVariation.
  ///
  /// In en, this message translates to:
  /// **'You have to select variation for this product'**
  String get selectVariation;

  /// No description provided for @productAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'{productName} added to cart'**
  String productAddedToCart(Object productName);

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get addToCart;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @capacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get capacity;

  /// No description provided for @tables.
  ///
  /// In en, this message translates to:
  /// **'Tables'**
  String get tables;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit User'**
  String get editUser;

  /// No description provided for @contactInformation.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInformation;

  /// No description provided for @primaryPhone.
  ///
  /// In en, this message translates to:
  /// **'Primary Phone'**
  String get primaryPhone;

  /// No description provided for @secondaryPhone.
  ///
  /// In en, this message translates to:
  /// **'Secondary Phone'**
  String get secondaryPhone;

  /// No description provided for @totalOrders.
  ///
  /// In en, this message translates to:
  /// **'Total Orders'**
  String get totalOrders;

  /// No description provided for @building.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get building;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @excludes.
  ///
  /// In en, this message translates to:
  /// **'Excludes'**
  String get excludes;

  /// No description provided for @min.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get min;

  /// No description provided for @max.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get max;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @noAddressesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No Addresses Available'**
  String get noAddressesAvailable;

  /// No description provided for @floor.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get floor;

  /// No description provided for @noLocationsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No locations available'**
  String get noLocationsAvailable;

  /// No description provided for @dineInTables.
  ///
  /// In en, this message translates to:
  /// **'Dine-in Tables'**
  String get dineInTables;

  /// No description provided for @mergedTable.
  ///
  /// In en, this message translates to:
  /// **'MERGED TABLE'**
  String get mergedTable;

  /// No description provided for @tableAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get tableAvailable;

  /// No description provided for @tableReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get tableReserved;

  /// No description provided for @tablePreOrder.
  ///
  /// In en, this message translates to:
  /// **'Pre-order'**
  String get tablePreOrder;

  /// No description provided for @tableWithOrder.
  ///
  /// In en, this message translates to:
  /// **'With order'**
  String get tableWithOrder;

  /// No description provided for @tableCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get tableCheckout;

  /// No description provided for @capacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Capacity: {capacity}'**
  String capacityLabel(Object capacity);

  /// No description provided for @tableStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Table status changed to {status}'**
  String tableStatusChanged(Object status);

  /// No description provided for @failedToChangeTableStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to change table status'**
  String get failedToChangeTableStatus;

  /// No description provided for @statusChangeError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String statusChangeError(Object error);

  /// No description provided for @transferTable.
  ///
  /// In en, this message translates to:
  /// **'Transfer Table'**
  String get transferTable;

  /// No description provided for @currentTable.
  ///
  /// In en, this message translates to:
  /// **'Current Table'**
  String get currentTable;

  /// No description provided for @selectNewTable.
  ///
  /// In en, this message translates to:
  /// **'Select New Table'**
  String get selectNewTable;

  /// No description provided for @chooseTable.
  ///
  /// In en, this message translates to:
  /// **'Choose a table...'**
  String get chooseTable;

  /// No description provided for @selectItemsToTransfer.
  ///
  /// In en, this message translates to:
  /// **'Select items to transfer'**
  String get selectItemsToTransfer;

  /// No description provided for @noTableSelected.
  ///
  /// In en, this message translates to:
  /// **'No table selected'**
  String get noTableSelected;

  /// No description provided for @cartIsEmptyCannotTransfer.
  ///
  /// In en, this message translates to:
  /// **'Cart is empty, cannot transfer order'**
  String get cartIsEmptyCannotTransfer;

  /// No description provided for @noItemsSelected.
  ///
  /// In en, this message translates to:
  /// **'No items selected for transfer'**
  String get noItemsSelected;

  /// No description provided for @ordersTransferredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Orders transferred successfully'**
  String get ordersTransferredSuccessfully;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @changeTable.
  ///
  /// In en, this message translates to:
  /// **'Change Table'**
  String get changeTable;

  /// No description provided for @piece.
  ///
  /// In en, this message translates to:
  /// **'By Piece'**
  String get piece;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'By Weight'**
  String get weight;

  /// No description provided for @normal_price.
  ///
  /// In en, this message translates to:
  /// **'Normal Price'**
  String get normal_price;

  /// No description provided for @invoiceNo.
  ///
  /// In en, this message translates to:
  /// **'INVOICE NO'**
  String get invoiceNo;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'DATE'**
  String get date;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'TIME'**
  String get time;

  /// No description provided for @itemPriceQtyTotalHeader.
  ///
  /// In en, this message translates to:
  /// **'Item                 Price   Qty   Total'**
  String get itemPriceQtyTotalHeader;

  /// No description provided for @grandTotal.
  ///
  /// In en, this message translates to:
  /// **'GRAND TOTAL'**
  String get grandTotal;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currency;

  /// No description provided for @thankYouMessage.
  ///
  /// In en, this message translates to:
  /// **'*** Thank you for your visit ***'**
  String get thankYouMessage;

  /// No description provided for @restaurantName.
  ///
  /// In en, this message translates to:
  /// **'restaurant name'**
  String get restaurantName;

  /// No description provided for @noPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'No Payment Methods'**
  String get noPaymentMethods;

  /// No description provided for @noActivePaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'No ActivePayment Methods'**
  String get noActivePaymentMethods;

  /// No description provided for @cashierActivatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Activated {name} successfully'**
  String cashierActivatedSuccessfully(Object name);

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get errorOccurred;

  /// No description provided for @noCashiersAvailable.
  ///
  /// In en, this message translates to:
  /// **'No cashiers available'**
  String get noCashiersAvailable;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show More'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show Less'**
  String get showLess;

  /// No description provided for @hiddenCashiers.
  ///
  /// In en, this message translates to:
  /// **'Hidden Cashiers'**
  String get hiddenCashiers;

  /// No description provided for @enterModuleOrderNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Enter module order number (optional)'**
  String get enterModuleOrderNumberOptional;

  /// No description provided for @moduleOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Module Order Number'**
  String get moduleOrderNumber;

  /// No description provided for @pleaseSelectCashier.
  ///
  /// In en, this message translates to:
  /// **'Please Select Cashier'**
  String get pleaseSelectCashier;

  /// No description provided for @errorActivatingCashier.
  ///
  /// In en, this message translates to:
  /// **'Error Activating Cashier'**
  String get errorActivatingCashier;

  /// No description provided for @errorOpeningShift.
  ///
  /// In en, this message translates to:
  /// **'Error Opening Shift'**
  String get errorOpeningShift;

  /// No description provided for @selectedCashier.
  ///
  /// In en, this message translates to:
  /// **'Selected Cashier'**
  String get selectedCashier;

  /// No description provided for @shiftStatus.
  ///
  /// In en, this message translates to:
  /// **'Shift Status'**
  String get shiftStatus;

  /// No description provided for @youAreCurrentlyOnShift.
  ///
  /// In en, this message translates to:
  /// **'You\'re currently on shift'**
  String get youAreCurrentlyOnShift;

  /// No description provided for @backToWork.
  ///
  /// In en, this message translates to:
  /// **'Back to Work'**
  String get backToWork;

  /// No description provided for @rememberToCloseShiftWhenDone.
  ///
  /// In en, this message translates to:
  /// **'Remember to close your shift when done'**
  String get rememberToCloseShiftWhenDone;

  /// No description provided for @shiftMustBeOpenedFirst.
  ///
  /// In en, this message translates to:
  /// **'You must open the shift first'**
  String get shiftMustBeOpenedFirst;

  /// No description provided for @onlineOrder.
  ///
  /// In en, this message translates to:
  /// **'Online Order'**
  String get onlineOrder;

  /// No description provided for @closeShift.
  ///
  /// In en, this message translates to:
  /// **'Close Shift'**
  String get closeShift;

  /// No description provided for @areYouSureCloseShift.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close your shift?'**
  String get areYouSureCloseShift;

  /// No description provided for @shiftClosedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Shift closed successfully'**
  String get shiftClosedSuccessfully;

  /// No description provided for @shiftCloseFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to close shift'**
  String get shiftCloseFailed;

  /// No description provided for @shift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get shift;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'AR'**
  String get arabic;

  /// No description provided for @changedToArabic.
  ///
  /// In en, this message translates to:
  /// **'تم التغيير إلى العربية'**
  String get changedToArabic;

  /// No description provided for @changedToEnglish.
  ///
  /// In en, this message translates to:
  /// **'Changed to English'**
  String get changedToEnglish;

  /// No description provided for @egp.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get egp;

  /// No description provided for @kg.
  ///
  /// In en, this message translates to:
  /// **'Kg'**
  String get kg;

  /// No description provided for @onlineOrders.
  ///
  /// In en, this message translates to:
  /// **'Online Orders'**
  String get onlineOrders;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @noOnlineOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No online orders yet'**
  String get noOnlineOrdersYet;

  /// No description provided for @onlineOrdersWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Online orders will appear here when received.'**
  String get onlineOrdersWillAppearHere;

  /// No description provided for @noExpensesRecorded.
  ///
  /// In en, this message translates to:
  /// **'No expenses recorded yet'**
  String get noExpensesRecorded;

  /// No description provided for @expensesWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Recorded expenses will appear here.'**
  String get expensesWillAppearHere;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @moduleOrderNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'The module order number is required when using Group module'**
  String get moduleOrderNumberRequired;

  /// No description provided for @enterModuleOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter the category order number'**
  String get enterModuleOrderNumber;

  /// No description provided for @selectDiscount.
  ///
  /// In en, this message translates to:
  /// **'Select Discount'**
  String get selectDiscount;

  /// No description provided for @noDiscount.
  ///
  /// In en, this message translates to:
  /// **'No Discount'**
  String get noDiscount;

  /// No description provided for @enterDiscountAmountOrLeaveEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter amount manually (optional)'**
  String get enterDiscountAmountOrLeaveEmpty;

  /// No description provided for @appliedDiscount.
  ///
  /// In en, this message translates to:
  /// **'Applied Discount'**
  String get appliedDiscount;

  /// No description provided for @orSelectFromList.
  ///
  /// In en, this message translates to:
  /// **'Or Select From List'**
  String get orSelectFromList;

  /// No description provided for @selectDiscountFromList.
  ///
  /// In en, this message translates to:
  /// **'Select Discount From List'**
  String get selectDiscountFromList;

  /// No description provided for @enterDiscountAmountOrCode.
  ///
  /// In en, this message translates to:
  /// **'Enter Discount Amount Or Code'**
  String get enterDiscountAmountOrCode;

  /// No description provided for @dealAppliedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Deal applied successfully!'**
  String get dealAppliedSuccessfully;

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'Offer code has expired'**
  String get codeExpired;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid offer code'**
  String get invalidCode;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Network error, please try again'**
  String get networkError;

  /// No description provided for @invalidCodeFormat.
  ///
  /// In en, this message translates to:
  /// **'Code must contain numbers only'**
  String get invalidCodeFormat;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @minimumSelection.
  ///
  /// In en, this message translates to:
  /// **'Minimum selection'**
  String get minimumSelection;

  /// No description provided for @maximumSelection.
  ///
  /// In en, this message translates to:
  /// **'Maximum selection'**
  String get maximumSelection;

  /// No description provided for @pleaseSelect.
  ///
  /// In en, this message translates to:
  /// **'Please select'**
  String get pleaseSelect;

  /// No description provided for @confirmRewardPurchase.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to redeem this offer?'**
  String get confirmRewardPurchase;

  /// No description provided for @confirmAddingItem.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to add {productName} for {points} points?'**
  String confirmAddingItem(Object points, Object productName);

  /// No description provided for @confirmOffer.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to redeem this offer?'**
  String get confirmOffer;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @pendingOrders.
  ///
  /// In en, this message translates to:
  /// **'Pending Orders'**
  String get pendingOrders;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @table.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get table;

  /// No description provided for @enterPreparationNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter preparation number'**
  String get enterPreparationNumber;

  /// No description provided for @preparationNumber.
  ///
  /// In en, this message translates to:
  /// **'Preparation number'**
  String get preparationNumber;

  /// No description provided for @preparationNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter preparation number here'**
  String get preparationNumberHint;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'products'**
  String get products;

  /// No description provided for @customerInformation.
  ///
  /// In en, this message translates to:
  /// **'Customer Information'**
  String get customerInformation;

  /// No description provided for @changeRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Change Restaurant / Branch'**
  String get changeRestaurant;

  /// No description provided for @restaurantLogin.
  ///
  /// In en, this message translates to:
  /// **'Restaurant Login'**
  String get restaurantLogin;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Food2Go POS\nEnter your restaurant id to continue'**
  String get welcomeMessage;

  /// No description provided for @enterRestaurantCode.
  ///
  /// In en, this message translates to:
  /// **'Restaurant id'**
  String get enterRestaurantCode;

  /// No description provided for @restaurantCode.
  ///
  /// In en, this message translates to:
  /// **'Restaurant id'**
  String get restaurantCode;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @pleaseEnterRestaurantCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the restaurant id'**
  String get pleaseEnterRestaurantCode;

  /// No description provided for @invalidRestaurantCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid restaurant id'**
  String get invalidRestaurantCode;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to connect to server'**
  String get connectionFailed;

  /// No description provided for @welcomeToPos.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Food2Go POS\nEnter your restaurant id to continue'**
  String get welcomeToPos;

  /// No description provided for @areYouSureLogout.
  ///
  /// In en, this message translates to:
  /// **'are you sure you want to logout??'**
  String get areYouSureLogout;

  /// No description provided for @welcomeBackToShift.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back to Your Shift'**
  String get welcomeBackToShift;

  /// No description provided for @readyToStartShift.
  ///
  /// In en, this message translates to:
  /// **'Ready to Start Your Shift?'**
  String get readyToStartShift;

  /// No description provided for @yourShiftIsStillActive.
  ///
  /// In en, this message translates to:
  /// **'Your shift is still active'**
  String get yourShiftIsStillActive;

  /// No description provided for @clickToOpenShift.
  ///
  /// In en, this message translates to:
  /// **'Click to open a new shift'**
  String get clickToOpenShift;

  /// No description provided for @openShift.
  ///
  /// In en, this message translates to:
  /// **'Open Shift'**
  String get openShift;

  /// No description provided for @shiftOpenedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Shift opened successfully'**
  String get shiftOpenedSuccessfully;

  /// No description provided for @failedToOpenShift.
  ///
  /// In en, this message translates to:
  /// **'Failed to open shift'**
  String get failedToOpenShift;

  /// No description provided for @pleaseOpenShiftFirst.
  ///
  /// In en, this message translates to:
  /// **'Please open shift first'**
  String get pleaseOpenShiftFirst;

  /// No description provided for @noCashierSelected.
  ///
  /// In en, this message translates to:
  /// **'No cashier selected'**
  String get noCashierSelected;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @shiftStillOpenWarning.
  ///
  /// In en, this message translates to:
  /// **'The shift is still open. Do you want to logout without closing the shift?'**
  String get shiftStillOpenWarning;

  /// No description provided for @continueLogout.
  ///
  /// In en, this message translates to:
  /// **'Continue Logout'**
  String get continueLogout;

  /// No description provided for @currentHall.
  ///
  /// In en, this message translates to:
  /// **'Current Hall'**
  String get currentHall;

  /// No description provided for @freeDiscount.
  ///
  /// In en, this message translates to:
  /// **'Free Discount (Admin only)'**
  String get freeDiscount;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password Required'**
  String get passwordRequired;

  /// No description provided for @serviceFees.
  ///
  /// In en, this message translates to:
  /// **'Service Fees'**
  String get serviceFees;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @printer.
  ///
  /// In en, this message translates to:
  /// **'Printer'**
  String get printer;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @dueUsers.
  ///
  /// In en, this message translates to:
  /// **'Due Users'**
  String get dueUsers;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @subtotalBeforeDiscount.
  ///
  /// In en, this message translates to:
  /// **'Subtotal (Before Discount)'**
  String get subtotalBeforeDiscount;

  /// No description provided for @subtotalAfterProductDiscount.
  ///
  /// In en, this message translates to:
  /// **'Subtotal (After Product Discounts)'**
  String get subtotalAfterProductDiscount;

  /// No description provided for @deliveryFees.
  ///
  /// In en, this message translates to:
  /// **'Delivery Fees'**
  String get deliveryFees;

  /// No description provided for @collectPayment.
  ///
  /// In en, this message translates to:
  /// **'Collect Payment'**
  String get collectPayment;

  /// No description provided for @financialAccount.
  ///
  /// In en, this message translates to:
  /// **'Financial Account'**
  String get financialAccount;

  /// No description provided for @selectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select account'**
  String get selectAccount;

  /// No description provided for @descriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Description (required)'**
  String get descriptionRequired;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Enter payment description here'**
  String get descriptionHint;

  /// No description provided for @transitionIdOptional.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID (optional)'**
  String get transitionIdOptional;

  /// No description provided for @transitionIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. TXN-123456'**
  String get transitionIdHint;

  /// No description provided for @selectedOrders.
  ///
  /// In en, this message translates to:
  /// **'Selected Orders'**
  String get selectedOrders;

  /// No description provided for @confirmCollection.
  ///
  /// In en, this message translates to:
  /// **'Confirm Collection'**
  String get confirmCollection;

  /// No description provided for @paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment collected successfully'**
  String get paymentSuccess;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to collect payment'**
  String get paymentFailed;

  /// No description provided for @noFinancialAccounts.
  ///
  /// In en, this message translates to:
  /// **'No financial accounts available'**
  String get noFinancialAccounts;

  /// No description provided for @deliveryManagement.
  ///
  /// In en, this message translates to:
  /// **'Delivery Management'**
  String get deliveryManagement;

  /// No description provided for @allOrders.
  ///
  /// In en, this message translates to:
  /// **'All Orders'**
  String get allOrders;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noHistoryFound.
  ///
  /// In en, this message translates to:
  /// **'No history found'**
  String get noHistoryFound;

  /// No description provided for @id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get orderNumber;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @na.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get na;

  /// No description provided for @onTheWay.
  ///
  /// In en, this message translates to:
  /// **'On The Way'**
  String get onTheWay;

  /// No description provided for @cashOnHand.
  ///
  /// In en, this message translates to:
  /// **'Cash On Hand'**
  String get cashOnHand;

  /// No description provided for @chooseDeliveryMan.
  ///
  /// In en, this message translates to:
  /// **'Choose Delivery Man'**
  String get chooseDeliveryMan;

  /// No description provided for @noDeliveryMenAvailable.
  ///
  /// In en, this message translates to:
  /// **'No delivery men available'**
  String get noDeliveryMenAvailable;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAll;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @assign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get assign;

  /// No description provided for @ordersAssignedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Orders assigned successfully'**
  String get ordersAssignedSuccessfully;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get selected;

  /// No description provided for @branch.
  ///
  /// In en, this message translates to:
  /// **'branch'**
  String get branch;

  /// No description provided for @clearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear Filter'**
  String get clearFilter;

  /// No description provided for @confirmSelectedAsReturned.
  ///
  /// In en, this message translates to:
  /// **'Confirm Selected As Returned'**
  String get confirmSelectedAsReturned;

  /// No description provided for @enterPasswordToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm closing the shift'**
  String get enterPasswordToConfirm;

  /// No description provided for @currentCashInDrawer.
  ///
  /// In en, this message translates to:
  /// **'How much cash is currently in the drawer?'**
  String get currentCashInDrawer;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterPassword;

  /// No description provided for @pleaseEnterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get pleaseEnterValidAmount;

  /// No description provided for @invalidPasswordOrError.
  ///
  /// In en, this message translates to:
  /// **'Invalid password or an error occurred'**
  String get invalidPasswordOrError;

  /// No description provided for @confirmAndSend.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Send'**
  String get confirmAndSend;

  /// No description provided for @included.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get included;

  /// No description provided for @withVariations.
  ///
  /// In en, this message translates to:
  /// **'بالاضافات'**
  String get withVariations;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @notificationsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'New notifications will appear here'**
  String get notificationsWillAppearHere;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @clearAllNotifications.
  ///
  /// In en, this message translates to:
  /// **'Clear all notifications'**
  String get clearAllNotifications;

  /// No description provided for @clearAllNotificationsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all notifications? This action cannot be undone.'**
  String get clearAllNotificationsConfirm;

  /// No description provided for @noteWillBeSavedWithOrder.
  ///
  /// In en, this message translates to:
  /// **'Note Will Be Saved With Order'**
  String get noteWillBeSavedWithOrder;

  /// No description provided for @enterOrderNote.
  ///
  /// In en, this message translates to:
  /// **'Enter Order Note (optional)'**
  String get enterOrderNote;

  /// No description provided for @printUserReceipt.
  ///
  /// In en, this message translates to:
  /// **'Print User Receipt '**
  String get printUserReceipt;

  /// No description provided for @printNumberOrderTakeAway.
  ///
  /// In en, this message translates to:
  /// **'Print Number Order '**
  String get printNumberOrderTakeAway;

  /// No description provided for @printingUserTokenEnabled.
  ///
  /// In en, this message translates to:
  /// **'Printing User Token Enabled '**
  String get printingUserTokenEnabled;

  /// No description provided for @printingUserTokenDisabled.
  ///
  /// In en, this message translates to:
  /// **'Printing User Token Disabled'**
  String get printingUserTokenDisabled;

  /// No description provided for @void_.
  ///
  /// In en, this message translates to:
  /// **'void '**
  String get void_;

  /// No description provided for @addToOrder.
  ///
  /// In en, this message translates to:
  /// **'Add To Order'**
  String get addToOrder;

  /// No description provided for @specialInstructions.
  ///
  /// In en, this message translates to:
  /// **'Special instructions...'**
  String get specialInstructions;

  /// No description provided for @lastOrders.
  ///
  /// In en, this message translates to:
  /// **'Last Orders'**
  String get lastOrders;

  /// No description provided for @settingsSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'✅ Settings saved successfully!'**
  String get settingsSavedSuccessfully;

  /// No description provided for @printerSetup.
  ///
  /// In en, this message translates to:
  /// **'🖨️ Printer Setup'**
  String get printerSetup;

  /// No description provided for @saveConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Save Configuration'**
  String get saveConfiguration;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @connectionSuccessful.
  ///
  /// In en, this message translates to:
  /// **'✅ Connection successful!'**
  String get connectionSuccessful;

  /// No description provided for @cannotConnect.
  ///
  /// In en, this message translates to:
  /// **'❌ Cannot connect'**
  String get cannotConnect;

  /// No description provided for @printerNotResponding.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Printer Not Responding'**
  String get printerNotResponding;

  /// No description provided for @printerTakingTooLong.
  ///
  /// In en, this message translates to:
  /// **'The printer is taking too long to respond.'**
  String get printerTakingTooLong;

  /// No description provided for @printerUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'✅ Printer updated successfully!'**
  String get printerUpdatedSuccessfully;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @bluetoothNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'⚠️ يرجى تفعيل البلوتوث من إعدادات الهاتف'**
  String get bluetoothNotEnabled;

  /// No description provided for @noPairedDevices.
  ///
  /// In en, this message translates to:
  /// **'لم يتم العثور على أجهزة مقترنة. تأكد من اقتران الطابعة من إعدادات الهاتف أولاً.'**
  String get noPairedDevices;

  /// No description provided for @connectedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'✅ تم الاتصال بـ {device} بنجاح'**
  String connectedSuccessfully(Object device);

  /// No description provided for @failedToConnect.
  ///
  /// In en, this message translates to:
  /// **'❌ تعذر الاتصال بالطابعة (تأكد أنها قيد التشغيل وغير متصلة بجهاز آخر)'**
  String get failedToConnect;

  /// No description provided for @bluetoothPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'إذن البلوتوث مطلوب'**
  String get bluetoothPermissionRequired;

  /// No description provided for @bluetoothPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'التطبيق يحتاج إذن \"الأجهزة القريبة\" للبحث عن الطابعة. يرجى تفعيله من الإعدادات.'**
  String get bluetoothPermissionDescription;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'فتح الإعدادات'**
  String get openSettings;

  /// No description provided for @bluetoothPrinterSetup.
  ///
  /// In en, this message translates to:
  /// **'إعداد طابعة البلوتوث'**
  String get bluetoothPrinterSetup;

  /// No description provided for @discountOptions.
  ///
  /// In en, this message translates to:
  /// **'Discount Options'**
  String get discountOptions;

  /// No description provided for @byCompany.
  ///
  /// In en, this message translates to:
  /// **'By Company'**
  String get byCompany;

  /// No description provided for @enterFreeDiscount.
  ///
  /// In en, this message translates to:
  /// **'Enter Free Discount'**
  String get enterFreeDiscount;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @passwordRequiredAtCheckout.
  ///
  /// In en, this message translates to:
  /// **'Password required at checkout'**
  String get passwordRequiredAtCheckout;

  /// No description provided for @enterDiscountCode.
  ///
  /// In en, this message translates to:
  /// **'Enter discount code'**
  String get enterDiscountCode;

  /// No description provided for @markAsDueOrder.
  ///
  /// In en, this message translates to:
  /// **'Mark as due order'**
  String get markAsDueOrder;

  /// No description provided for @dueTo.
  ///
  /// In en, this message translates to:
  /// **'Due to: {name}'**
  String dueTo(Object name);

  /// No description provided for @noDueUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No due users found'**
  String get noDueUsersFound;

  /// No description provided for @printBill.
  ///
  /// In en, this message translates to:
  /// **'Print Bill'**
  String get printBill;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @deliveryReport.
  ///
  /// In en, this message translates to:
  /// **'Delivery Report'**
  String get deliveryReport;

  /// No description provided for @deliveryOrdersSummary.
  ///
  /// In en, this message translates to:
  /// **'Delivery Orders Summary'**
  String get deliveryOrdersSummary;

  /// No description provided for @dineInReport.
  ///
  /// In en, this message translates to:
  /// **'Dine-In Report'**
  String get dineInReport;

  /// No description provided for @hallCaptainOrders.
  ///
  /// In en, this message translates to:
  /// **'Hall Captain Orders'**
  String get hallCaptainOrders;

  /// No description provided for @switchTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Cart Has Items'**
  String get switchTabTitle;

  /// No description provided for @switchTabContent.
  ///
  /// In en, this message translates to:
  /// **'You have {count} item(s) in your cart. What would you like to do?'**
  String switchTabContent(int count);

  /// No description provided for @switchTabKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep for Later'**
  String get switchTabKeep;

  /// No description provided for @switchTabClear.
  ///
  /// In en, this message translates to:
  /// **'Clear & Switch'**
  String get switchTabClear;

  /// No description provided for @switchTabCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get switchTabCancel;

  /// No description provided for @switchTabRestored.
  ///
  /// In en, this message translates to:
  /// **'Cart restored!'**
  String get switchTabRestored;

  /// No description provided for @transferToDineIn.
  ///
  /// In en, this message translates to:
  /// **'Transfer to\nDine In'**
  String get transferToDineIn;

  /// No description provided for @viewProducts.
  ///
  /// In en, this message translates to:
  /// **'View Products'**
  String get viewProducts;

  /// No description provided for @priceChangeWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Price Change Warning'**
  String get priceChangeWarningTitle;

  /// No description provided for @priceChangeWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'You have products in the cart with different prices.'**
  String get priceChangeWarningMessage;

  /// No description provided for @priceChangeWarningInfo.
  ///
  /// In en, this message translates to:
  /// **'All products will be removed from the cart when changing prices.'**
  String get priceChangeWarningInfo;

  /// No description provided for @priceChangeWarningQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you want to continue?'**
  String get priceChangeWarningQuestion;

  /// No description provided for @yesClearCart.
  ///
  /// In en, this message translates to:
  /// **'Yes, Clear Cart'**
  String get yesClearCart;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
