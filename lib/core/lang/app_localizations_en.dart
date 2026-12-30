// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get login => 'login';

  @override
  String get orderDetails => 'Order Details';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String errorInLoginMethod(Object error) {
    return 'error in login method: $error';
  }

  @override
  String errorInLoginMethodCatch(Object error) {
    return 'error in login method in catch: $error';
  }

  @override
  String get done => 'Done';

  @override
  String get selectionCashier => 'Selection Cashier';

  @override
  String cashier(Object cashierId) {
    return 'Cashier $cashierId';
  }

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get pleaseFillTheFields => 'Please fill the fields';

  @override
  String addAddressFor(Object userName) {
    return 'Add Address for $userName';
  }

  @override
  String userInfo(Object userName) {
    return 'Username: $userName';
  }

  @override
  String phoneInfo(Object phoneNumber) {
    return 'Phone: $phoneNumber';
  }

  @override
  String get locationInformation => 'Location Information';

  @override
  String get address => 'Address';

  @override
  String get street => 'Street';

  @override
  String get buildingNo => 'Building No.';

  @override
  String get floorNo => 'Floor No.';

  @override
  String get apartment => 'Apartment';

  @override
  String get map => 'Map';

  @override
  String get additionalNotes => 'Additional Notes';

  @override
  String get addressType => 'Address Type';

  @override
  String get cancel => 'Cancel';

  @override
  String get addAddress => 'Add Address';

  @override
  String get pleaseFillAllRequiredFields =>
      'Please fill all required fields (*)';

  @override
  String get city => 'City';

  @override
  String get zone => 'Zone';

  @override
  String get home => 'home';

  @override
  String get work => 'work';

  @override
  String get other => 'other';

  @override
  String get selectType => 'Select Type';

  @override
  String get takeAway => 'Take Away';

  @override
  String get viewOrders => 'View Orders';

  @override
  String get clearCart => 'Clear Cart';

  @override
  String get confirmClearCart =>
      'Are you sure you want to remove all items from the cart?';

  @override
  String get clearAll => 'Clear All';

  @override
  String clearAllItems(Object itemCount) {
    return 'Clear All Items ($itemCount)';
  }

  @override
  String get applyOfferUsePoints => 'Apply Offer / Use Points';

  @override
  String get offerCodeDescription =>
      'Enter the customer\'s loyalty code or the reward item code.';

  @override
  String get enterOfferCode => 'Enter Offer Code';

  @override
  String get pleaseEnterOfferCode => 'Please enter a offer code';

  @override
  String get checkCode => 'Check Code';

  @override
  String get applyOfferPoints => 'Apply Points';

  @override
  String get applyDealCode => 'Apply Deal Code';

  @override
  String get dealCodeDescription =>
      'Enter the customer\'s deal code to check validity.';

  @override
  String get enterDealCode => 'Enter Deal Code';

  @override
  String get pleaseEnterDealCode => 'Please enter a deal code';

  @override
  String get checkDeal => 'Check Deal';

  @override
  String get applyDeal => 'Apply Deal';

  @override
  String get item => 'Item';

  @override
  String get price => 'Price';

  @override
  String get qty => 'Qty';

  @override
  String get total => 'Total';

  @override
  String get actions => 'Actions';

  @override
  String get cartIsEmpty => 'Cart is empty';

  @override
  String get addItemsToGetStarted => 'Add items to get started';

  @override
  String get subTotal => 'Sub Total';

  @override
  String get tax => 'Tax';

  @override
  String get discount => 'Discount';

  @override
  String get amountToPay => 'Amount To Pay';

  @override
  String get checkout => 'Checkout';

  @override
  String get errorSavingPendingOrder => 'Error saving pending order';

  @override
  String get saveAsPending => 'Save as Pending';

  @override
  String get dineIn => 'Dine In';

  @override
  String get saveOrder => 'Save Order';

  @override
  String get makeAvailable => 'Make Available';

  @override
  String get loadingOrders => 'Loading orders...';

  @override
  String get retry => 'Retry';

  @override
  String get searchOrderNumber => 'Search Order Number';

  @override
  String orders(Object orderType) {
    return 'Orders: $orderType';
  }

  @override
  String ordersCount(Object orderCount) {
    return '($orderCount)';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get noOrdersFound => 'No orders found';

  @override
  String get preparing => 'Preparing';

  @override
  String get readyForPickup => 'Ready for Pickup';

  @override
  String get ready => 'Ready';

  @override
  String get items => 'Items:';

  @override
  String get noItems => 'No items';

  @override
  String get selectCategory => 'Select Category';

  @override
  String get selectProduct => 'Select Product';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get logout => 'Logout';

  @override
  String get confirmLogout => 'Are you sure you want to logout?';

  @override
  String get logoutFailed => 'Logout failed. Please try again.';

  @override
  String get tapToChangePhoto => 'Tap to change photo';

  @override
  String get leaveEmptyToKeepCurrent => 'Leave empty to keep current';

  @override
  String get profileUpdatedSuccessfully => 'Profile updated successfully';

  @override
  String get failedToUpdateProfile => 'Failed to update profile';

  @override
  String get save => 'Save';

  @override
  String get takeaway => 'Takeaway';

  @override
  String get delivery => 'Delivery';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get phone2 => 'Phone 2';

  @override
  String get saveUser => 'Save User';

  @override
  String get favorites => 'Favorites';

  @override
  String get failed => 'failed';

  @override
  String get searchNameOrPhone => 'Search Name or Phone Number';

  @override
  String get addUser => 'Add User';

  @override
  String get backToSearch => 'Back to Search';

  @override
  String get youCanSearchNow => 'You can search now . . .';

  @override
  String get cash => 'Cash';

  @override
  String get vodafoneCash => 'Vodafone Cash';

  @override
  String get bankTransfer => 'Bank Transfer';

  @override
  String get processPayment => 'Process Payment';

  @override
  String get additionalDiscount => 'Additional Discount';

  @override
  String get enterDiscountAmount => 'Enter discount amount';

  @override
  String get apply => 'Apply';

  @override
  String get addAccountSplit => 'Add account split';

  @override
  String get amountPaidByCustomer =>
      'Amount Paid by Customer (for change calculation)';

  @override
  String get enterAmountPaid => 'Enter amount paid';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get productDiscounts => 'Product Discounts:';

  @override
  String get additionalDiscountColon => 'Additional Discount:';

  @override
  String get totalAmount => 'Total Amount:';

  @override
  String get splitPayments => 'Split Payments:';

  @override
  String get remaining => 'Remaining';

  @override
  String get changeDue => 'Change Due';

  @override
  String returnChange(Object change) {
    return 'Return $change EGP to customer';
  }

  @override
  String get insufficientPayment => 'Insufficient Payment';

  @override
  String customerOwes(Object amount) {
    return 'Customer still owes $amount EGP';
  }

  @override
  String get ok => 'OK';

  @override
  String get exactAmountPaid => 'Exact amount paid - no change due';

  @override
  String get checkDue => 'Check Due';

  @override
  String get pleaseAddPaymentMethod => 'Please add at least one payment method';

  @override
  String failedToCompleteOrder(Object error) {
    return 'Failed to complete order: $error';
  }

  @override
  String get confirmAndPay => 'Confirm & Pay';

  @override
  String get noDescriptionAvailable => 'No description available';

  @override
  String get close => 'Close';

  @override
  String get extras => 'Extras';

  @override
  String get addons => 'Addons';

  @override
  String get totalColon => 'Total';

  @override
  String get selectVariation => 'You have to select variation for this product';

  @override
  String productAddedToCart(Object productName) {
    return '$productName added to cart';
  }

  @override
  String get addToCart => 'Add to Cart';

  @override
  String get newPassword => 'New Password';

  @override
  String get status => 'Status';

  @override
  String get capacity => 'Capacity';

  @override
  String get tables => 'Tables';

  @override
  String get editUser => 'Edit User';

  @override
  String get contactInformation => 'Contact Information';

  @override
  String get primaryPhone => 'Primary Phone';

  @override
  String get secondaryPhone => 'Secondary Phone';

  @override
  String get totalOrders => 'Total Orders';

  @override
  String get building => 'Building';

  @override
  String get location => 'Location';

  @override
  String get notes => 'Notes';

  @override
  String get excludes => 'Excludes';

  @override
  String get min => 'Min';

  @override
  String get max => 'Max';

  @override
  String get quantity => 'Quantity';

  @override
  String get noAddressesAvailable => 'No Addresses Available';

  @override
  String get floor => 'Floor';

  @override
  String get noLocationsAvailable => 'No locations available';

  @override
  String get dineInTables => 'Dine-in Tables';

  @override
  String get mergedTable => 'MERGED TABLE';

  @override
  String get tableAvailable => 'Available';

  @override
  String get tableReserved => 'Reserved';

  @override
  String get tablePreOrder => 'Pre-order';

  @override
  String get tableWithOrder => 'With order';

  @override
  String get tableCheckout => 'Checkout';

  @override
  String capacityLabel(Object capacity) {
    return 'Capacity: $capacity';
  }

  @override
  String tableStatusChanged(Object status) {
    return 'Table status changed to $status';
  }

  @override
  String get failedToChangeTableStatus => 'Failed to change table status';

  @override
  String statusChangeError(Object error) {
    return 'Error: $error';
  }

  @override
  String get transferTable => 'Transfer Table';

  @override
  String get currentTable => 'Current Table';

  @override
  String get selectNewTable => 'Select New Table';

  @override
  String get chooseTable => 'Choose a table...';

  @override
  String get selectItemsToTransfer => 'Select items to transfer';

  @override
  String get noTableSelected => 'No table selected';

  @override
  String get cartIsEmptyCannotTransfer =>
      'Cart is empty, cannot transfer order';

  @override
  String get noItemsSelected => 'No items selected for transfer';

  @override
  String get ordersTransferredSuccessfully => 'Orders transferred successfully';

  @override
  String get transfer => 'Transfer';

  @override
  String get changeTable => 'Change Table';

  @override
  String get piece => 'By Piece';

  @override
  String get weight => 'By Weight';

  @override
  String get normal_price => 'Normal Price';

  @override
  String get invoiceNo => 'INVOICE NO';

  @override
  String get date => 'DATE';

  @override
  String get time => 'TIME';

  @override
  String get itemPriceQtyTotalHeader =>
      'Item                 Price   Qty   Total';

  @override
  String get grandTotal => 'GRAND TOTAL';

  @override
  String get payment => 'Payment';

  @override
  String get currency => 'EGP';

  @override
  String get thankYouMessage => '*** Thank you for your visit ***';

  @override
  String get restaurantName => 'restaurant name';

  @override
  String get noPaymentMethods => 'No Payment Methods';

  @override
  String get noActivePaymentMethods => 'No ActivePayment Methods';

  @override
  String cashierActivatedSuccessfully(Object name) {
    return 'Activated $name successfully';
  }

  @override
  String get errorOccurred => 'An error occurred';

  @override
  String get noCashiersAvailable => 'No cashiers available';

  @override
  String get showMore => 'Show More';

  @override
  String get showLess => 'Show Less';

  @override
  String get hiddenCashiers => 'Hidden Cashiers';

  @override
  String get enterModuleOrderNumberOptional =>
      'Enter module order number (optional)';

  @override
  String get moduleOrderNumber => 'Module Order Number';

  @override
  String get pleaseSelectCashier => 'Please Select Cashier';

  @override
  String get errorActivatingCashier => 'Error Activating Cashier';

  @override
  String get errorOpeningShift => 'Error Opening Shift';

  @override
  String get selectedCashier => 'Selected Cashier';

  @override
  String get shiftStatus => 'Shift Status';

  @override
  String get youAreCurrentlyOnShift => 'You\'re currently on shift';

  @override
  String get backToWork => 'Back to Work';

  @override
  String get rememberToCloseShiftWhenDone =>
      'Remember to close your shift when done';

  @override
  String get shiftMustBeOpenedFirst => 'You must open the shift first';

  @override
  String get onlineOrder => 'Online Order';

  @override
  String get closeShift => 'Close Shift';

  @override
  String get areYouSureCloseShift =>
      'Are you sure you want to close your shift?';

  @override
  String get shiftClosedSuccessfully => 'Shift closed successfully';

  @override
  String get shiftCloseFailed => 'Failed to close shift';

  @override
  String get shift => 'Shift';

  @override
  String get english => 'EN';

  @override
  String get arabic => 'AR';

  @override
  String get changedToArabic => 'تم التغيير إلى العربية';

  @override
  String get changedToEnglish => 'Changed to English';

  @override
  String get egp => 'EGP';

  @override
  String get kg => 'Kg';

  @override
  String get onlineOrders => 'Online Orders';

  @override
  String get expenses => 'Expenses';

  @override
  String get noOnlineOrdersYet => 'No online orders yet';

  @override
  String get onlineOrdersWillAppearHere =>
      'Online orders will appear here when received.';

  @override
  String get noExpensesRecorded => 'No expenses recorded yet';

  @override
  String get expensesWillAppearHere => 'Recorded expenses will appear here.';

  @override
  String get addExpense => 'Add Expense';

  @override
  String get moduleOrderNumberRequired =>
      'The module order number is required when using Group module';

  @override
  String get enterModuleOrderNumber => 'Enter the category order number';

  @override
  String get selectDiscount => 'Select Discount';

  @override
  String get noDiscount => 'No Discount';

  @override
  String get enterDiscountAmountOrLeaveEmpty =>
      'Enter amount manually (optional)';

  @override
  String get appliedDiscount => 'Applied Discount';

  @override
  String get orSelectFromList => 'Or Select From List';

  @override
  String get selectDiscountFromList => 'Select Discount From List';

  @override
  String get enterDiscountAmountOrCode => 'Enter Discount Amount Or Code';

  @override
  String get dealAppliedSuccessfully => 'Deal applied successfully!';

  @override
  String get codeExpired => 'Offer code has expired';

  @override
  String get invalidCode => 'Invalid offer code';

  @override
  String get networkError => 'Network error, please try again';

  @override
  String get invalidCodeFormat => 'Code must contain numbers only';

  @override
  String get required => 'Required';

  @override
  String get minimumSelection => 'Minimum selection';

  @override
  String get maximumSelection => 'Maximum selection';

  @override
  String get pleaseSelect => 'Please select';

  @override
  String get confirmRewardPurchase =>
      'Are you sure you want to redeem this offer?';

  @override
  String confirmAddingItem(Object points, Object productName) {
    return 'Are you sure you want to add $productName for $points points?';
  }

  @override
  String get confirmOffer => 'Are you sure you want to redeem this offer?';

  @override
  String get free => 'Free';

  @override
  String get pendingOrders => 'Pending Orders';

  @override
  String get confirm => 'Confirm';

  @override
  String get table => 'Table';

  @override
  String get enterPreparationNumber => 'Enter preparation number';

  @override
  String get preparationNumber => 'Preparation number';

  @override
  String get preparationNumberHint => 'Enter preparation number here';

  @override
  String get products => 'products';

  @override
  String get customerInformation => 'Customer Information';

  @override
  String get changeRestaurant => 'Change Restaurant / Branch';

  @override
  String get restaurantLogin => 'Restaurant Login';

  @override
  String get welcomeMessage =>
      'Welcome to Food2Go POS\nEnter your restaurant id to continue';

  @override
  String get enterRestaurantCode => 'Restaurant id';

  @override
  String get restaurantCode => 'Restaurant id';

  @override
  String get continueText => 'Continue';

  @override
  String get pleaseEnterRestaurantCode => 'Please enter the restaurant id';

  @override
  String get invalidRestaurantCode => 'Invalid restaurant id';

  @override
  String get connectionFailed => 'Failed to connect to server';

  @override
  String get welcomeToPos =>
      'Welcome to Food2Go POS\nEnter your restaurant id to continue';

  @override
  String get areYouSureLogout => 'are you sure you want to logout??';

  @override
  String get welcomeBackToShift => 'Welcome Back to Your Shift';

  @override
  String get readyToStartShift => 'Ready to Start Your Shift?';

  @override
  String get yourShiftIsStillActive => 'Your shift is still active';

  @override
  String get clickToOpenShift => 'Click to open a new shift';

  @override
  String get openShift => 'Open Shift';

  @override
  String get shiftOpenedSuccessfully => 'Shift opened successfully';

  @override
  String get failedToOpenShift => 'Failed to open shift';

  @override
  String get pleaseOpenShiftFirst => 'Please open shift first';

  @override
  String get noCashierSelected => 'No cashier selected';

  @override
  String get warning => 'Warning';

  @override
  String get shiftStillOpenWarning =>
      'The shift is still open. Do you want to logout without closing the shift?';

  @override
  String get continueLogout => 'Continue Logout';

  @override
  String get currentHall => 'Current Hall';

  @override
  String get freeDiscount => 'Free Discount (Admin only)';

  @override
  String get passwordRequired => 'Password Required';

  @override
  String get serviceFees => 'Service Fees';

  @override
  String get profile => 'Profile';

  @override
  String get printer => 'Printer';

  @override
  String get language => 'Language';

  @override
  String get dueUsers => 'Due Users';

  @override
  String get all => 'All';

  @override
  String get subtotalBeforeDiscount => 'Subtotal (Before Discount)';

  @override
  String get subtotalAfterProductDiscount =>
      'Subtotal (After Product Discounts)';

  @override
  String get deliveryFees => 'Delivery Fees';

  @override
  String get collectPayment => 'Collect Payment';

  @override
  String get financialAccount => 'Financial Account';

  @override
  String get selectAccount => 'Select account';

  @override
  String get descriptionRequired => 'Description (required)';

  @override
  String get descriptionHint => 'Enter payment description here';

  @override
  String get transitionIdOptional => 'Transaction ID (optional)';

  @override
  String get transitionIdHint => 'e.g. TXN-123456';

  @override
  String get selectedOrders => 'Selected Orders';

  @override
  String get confirmCollection => 'Confirm Collection';

  @override
  String get paymentSuccess => 'Payment collected successfully';

  @override
  String get paymentFailed => 'Failed to collect payment';

  @override
  String get noFinancialAccounts => 'No financial accounts available';

  @override
  String get deliveryManagement => 'Delivery Management';

  @override
  String get allOrders => 'All Orders';

  @override
  String get current => 'Current';

  @override
  String get history => 'History';

  @override
  String get noHistoryFound => 'No history found';

  @override
  String get id => 'ID';

  @override
  String get orderNumber => 'Order Number';

  @override
  String get customer => 'Customer';

  @override
  String get phone => 'Phone';

  @override
  String get amount => 'Amount';

  @override
  String get na => 'N/A';

  @override
  String get onTheWay => 'On The Way';

  @override
  String get cashOnHand => 'Cash On Hand';

  @override
  String get chooseDeliveryMan => 'Choose Delivery Man';

  @override
  String get noDeliveryMenAvailable => 'No delivery men available';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get selectAll => 'Select All';

  @override
  String get clear => 'Clear';

  @override
  String get assign => 'Assign';

  @override
  String get ordersAssignedSuccessfully => 'Orders assigned successfully';

  @override
  String get selected => 'selected';

  @override
  String get branch => 'branch';

  @override
  String get clearFilter => 'Clear Filter';

  @override
  String get confirmSelectedAsReturned => 'Confirm Selected As Returned';

  @override
  String get enterPasswordToConfirm =>
      'Enter your password to confirm closing the shift';

  @override
  String get currentCashInDrawer => 'How much cash is currently in the drawer?';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get pleaseEnterValidAmount => 'Please enter a valid amount';

  @override
  String get invalidPasswordOrError => 'Invalid password or an error occurred';

  @override
  String get confirmAndSend => 'Confirm & Send';

  @override
  String get included => 'Included';

  @override
  String get withVariations => 'بالاضافات';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get notificationsWillAppearHere =>
      'New notifications will appear here';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get clearAllNotifications => 'Clear all notifications';

  @override
  String get clearAllNotificationsConfirm =>
      'Are you sure you want to clear all notifications? This action cannot be undone.';

  @override
  String get noteWillBeSavedWithOrder => 'Note Will Be Saved With Order';

  @override
  String get enterOrderNote => 'Enter Order Note (optional)';

  @override
  String get printUserReceipt => 'Print User Receipt ';

  @override
  String get printNumberOrderTakeAway => 'Print Number Order ';

  @override
  String get printingUserTokenEnabled => 'Printing User Token Enabled ';

  @override
  String get printingUserTokenDisabled => 'Printing User Token Disabled';

  @override
  String get void_ => 'void ';

  @override
  String get addToOrder => 'Add To Order';

  @override
  String get specialInstructions => 'Special instructions...';

  @override
  String get lastOrders => 'Last Orders';

  @override
  String get settingsSavedSuccessfully => '✅ Settings saved successfully!';

  @override
  String get printerSetup => '🖨️ Printer Setup';

  @override
  String get saveConfiguration => 'Save Configuration';

  @override
  String get note => 'Note';

  @override
  String get connectionSuccessful => '✅ Connection successful!';

  @override
  String get cannotConnect => '❌ Cannot connect';

  @override
  String get printerNotResponding => '⚠️ Printer Not Responding';

  @override
  String get printerTakingTooLong =>
      'The printer is taking too long to respond.';

  @override
  String get printerUpdatedSuccessfully => '✅ Printer updated successfully!';

  @override
  String get update => 'Update';

  @override
  String get bluetoothNotEnabled => '⚠️ يرجى تفعيل البلوتوث من إعدادات الهاتف';

  @override
  String get noPairedDevices =>
      'لم يتم العثور على أجهزة مقترنة. تأكد من اقتران الطابعة من إعدادات الهاتف أولاً.';

  @override
  String connectedSuccessfully(Object device) {
    return '✅ تم الاتصال بـ $device بنجاح';
  }

  @override
  String get failedToConnect =>
      '❌ تعذر الاتصال بالطابعة (تأكد أنها قيد التشغيل وغير متصلة بجهاز آخر)';

  @override
  String get bluetoothPermissionRequired => 'إذن البلوتوث مطلوب';

  @override
  String get bluetoothPermissionDescription =>
      'التطبيق يحتاج إذن \"الأجهزة القريبة\" للبحث عن الطابعة. يرجى تفعيله من الإعدادات.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get bluetoothPrinterSetup => 'إعداد طابعة البلوتوث';

  @override
  String get discountOptions => 'Discount Options';

  @override
  String get byCompany => 'By Company';

  @override
  String get enterFreeDiscount => 'Enter Free Discount';

  @override
  String get send => 'Send';

  @override
  String get passwordRequiredAtCheckout => 'Password required at checkout';

  @override
  String get enterDiscountCode => 'Enter discount code';

  @override
  String get markAsDueOrder => 'Mark as due order';

  @override
  String dueTo(Object name) {
    return 'Due to: $name';
  }

  @override
  String get noDueUsersFound => 'No due users found';

  @override
  String get printBill => 'Print Bill';

  @override
  String get reports => 'Reports';

  @override
  String get deliveryReport => 'Delivery Report';

  @override
  String get deliveryOrdersSummary => 'Delivery Orders Summary';

  @override
  String get dineInReport => 'Dine-In Report';

  @override
  String get hallCaptainOrders => 'Hall Captain Orders';

  @override
  String get switchTabTitle => 'Cart Has Items';

  @override
  String switchTabContent(int count) {
    return 'You have $count item(s) in your cart. What would you like to do?';
  }

  @override
  String get switchTabKeep => 'Keep for Later';

  @override
  String get switchTabClear => 'Clear & Switch';

  @override
  String get switchTabCancel => 'Cancel';

  @override
  String get switchTabRestored => 'Cart restored!';

  @override
  String get transferToDineIn => 'Transfer to\nDine In';

  @override
  String get viewProducts => 'View Products';

  @override
  String get priceChangeWarningTitle => 'Price Change Warning';

  @override
  String get priceChangeWarningMessage =>
      'You have products in the cart with different prices.';

  @override
  String get priceChangeWarningInfo =>
      'All products will be removed from the cart when changing prices.';

  @override
  String get priceChangeWarningQuestion => 'Do you want to continue?';

  @override
  String get yesClearCart => 'Yes, Clear Cart';
}
