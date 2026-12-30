import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/realtime/realtime_listener.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../cart/entities/cart.dart';
import '../../../cart/entities/checkout_result.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/widgets/cart_panel.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../delivery/entities/customer.dart';
import '../../../delivery/presentation/widgets/customer_picker_dialog.dart';
import '../../../../core/router/app_router.dart';
import '../../../dine_in/presentation/cubit/table_order_cubit.dart';
import '../../../dine_in/presentation/widgets/receipt_dialog.dart';
import '../../../dine_in/presentation/widgets/table_order_panel.dart';
import '../../../dine_in/presentation/widgets/tables_view.dart';
import '../../entities/food.dart';
import '../cubit/menu_cubit.dart';
import '../widgets/app_drawer.dart';
import '../widgets/category_views.dart';
import '../widgets/pos_app_bar.dart';
import '../widgets/product_card.dart';
import '../widgets/product_dialog.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String? _lang;

  /// The order type of the loaded menu.
  String? _menuType;

  /// Dine in shows the tables; [_table] is the order of the chosen one.
  bool _dineIn = false;
  TableOrderCubit? _table;

  // Runs on the first build and again when the language changes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.lang;
    if (lang == _lang) return;
    _lang = lang;
    _reload();
  }

  @override
  void dispose() {
    _table?.close();
    super.dispose();
  }

  String get _wantedType => _dineIn ? 'dine_in' : context.read<CartCubit>().state.orderType;

  void _reload() {
    _menuType = _wantedType;
    context.read<MenuCubit>().load(_lang!, orderType: _menuType!);
  }

  /// Prices can differ between takeaway, delivery and dine-in.
  void _syncMenu() {
    if (mounted && _menuType != _wantedType) _reload();
  }

  void _refresh() {
    _reload();
    context.read<CartCubit>().init();
  }


  /// Also run at every reconnect.
  void _onMenuUpdated() => context.read<MenuCubit>().refresh(_lang!, orderType: _menuType!);

  /// The admin changed the POS setup.
  void _onSetupUpdated() => context.read<CartCubit>().reloadSetup();

  Future<void> _selectType(String type) async {
    final cubit = context.read<CartCubit>();
    _table?.close();
    setState(() {
      _table = null;
      _dineIn = type == 'dine_in';
    });
    // The cart is left as it is while the cashier serves tables.
    if (!_dineIn) await cubit.setOrderType(type);
    _syncMenu();
    // A delivery starts with who it is for.
    if (type == 'delivery' && mounted && cubit.state.isDelivery && cubit.state.target?.address == null) {
      final target = await showDialog<DeliveryTarget>(
        context: context,
        builder: (_) => CustomerPickerDialog(repository: context.read<AppDependencies>().delivery),
      );
      if (target != null) await cubit.setTarget(target);
    }
    _syncMenu();
  }

  /// The orders screen comes back with an order id to serve that table.
  Future<void> _openOrders() async {
    final orderId = await Navigator.of(context).push(AppRouter.orders());
    if (orderId == null || !mounted) return;
    _table?.close();
    setState(() => _dineIn = true);
    _openTable(orderId);
    _syncMenu();
  }

  void _openTable(String orderId) => setState(
      () => _table = TableOrderCubit(context.read<AppDependencies>().dineIn, orderId)..load());

  void _leaveTable() {
    _table?.close();
    setState(() => _table = null);
  }

  Future<void> _add(Food food, {bool quick = false}) async {
    final table = _table;
    if (table == null) return addFood(context, food, quick: quick);
    final item = await pickFood(context, food, quick: quick);
    if (item == null || table.isClosed) return;
    final added = await table.add(item);
    // On a phone the order is not on screen, so say what happened.
    if (mounted && MediaQuery.sizeOf(context).width < 900 && (added || table.state.error != null)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(added ? '${context.tr('اتضاف', 'Added')}: ${food.name}' : table.state.error ?? ''),
        backgroundColor: added ? null : dangerColor,
      ));
    }
  }

  String _warning(BuildContext context, CartWarning w) => switch (w.reason) {
        'PRICE_CHANGED' => '${context.tr('السعر اتغير', 'Price changed')}: ${w.oldUnitPrice} → ${w.newUnitPrice}',
        'COUPON_INVALID' => w.message ?? context.tr('الكوبون مبقاش صالح', 'The coupon is no longer valid'),
        _ => w.message ?? w.reason,
      };

  void _listen(BuildContext context, CartState state) {
    if (state.warnings.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.warnings.map((w) => _warning(context, w)).join('\n'))));
    }
    if (state.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.error!), backgroundColor: dangerColor));
    }
    if (state.slips.isNotEmpty) {
      showTicketsUnlessPrinted(context, state.slips);
    }
    final done = state.done;
    if (done != null) _showDone(context, done);
  }

  void _showDone(BuildContext context, CheckoutResult done) => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: IconBadge(Icons.check_rounded, size: 72, color: successColor, background: successColor.withAlpha(32)),
          title: Text('${context.tr('أوردر', 'Order')} #${done.orderNumber}', textAlign: TextAlign.center),
          content: Text('${context.tr('الباقي للعميل', 'Change')}: ${done.change}',
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('أوردر جديد', 'New order'))),
          ],
        ),
      );

  Widget _layoutSwitch(BuildContext context, MenuState state) {
    Widget button(bool cards, IconData icon, String tooltip) => IconButton(
          tooltip: tooltip,
          style: IconButton.styleFrom(
            backgroundColor: state.categoriesAsCards == cards ? mainColor : surfaceColor,
            foregroundColor: state.categoriesAsCards == cards ? onMainColor : mutedColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => context.read<MenuCubit>().setLayout(cards),
          icon: Icon(icon),
        );
    return Row(mainAxisSize: MainAxisSize.min, children: [
      button(false, Icons.view_sidebar_outlined, context.tr('الأقسام على الجنب', 'Categories on the side')),
      const SizedBox(width: 4),
      button(true, Icons.grid_view_rounded, context.tr('الأقسام كروت', 'Categories as cards')),
    ]);
  }

  /// Shown above a category's products in the cards layout.
  Widget _categoryBar(BuildContext context, MenuState state) {
    final name = state.categories.where((c) => c.id == state.categoryId).firstOrNull?.name ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(children: [
        OutlinedButton.icon(
          onPressed: () => context.read<MenuCubit>().selectCategory(null),
          icon: const Icon(Icons.arrow_back),
          label: Text(context.tr('الأقسام', 'Categories')),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
      ]),
    );
  }

  Widget _content(BuildContext context, MenuState state) {
    if (state.loading) return const Center(child: CircularProgressIndicator());
    if (state.error != null) return StatusView.error(context, state.error!, _reload);
    // Searching always shows products, from every category.
    if (state.categoriesAsCards && state.categoryId == null && state.query.isEmpty) {
      return CategoryGrid(categories: state.categories);
    }
    final foods = state.foods;
    if (foods.isEmpty) {
      return StatusView(icon: Icons.search_off, message: context.tr('مفيش منتجات', 'No products'));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200, mainAxisExtent: 210, mainAxisSpacing: 12, crossAxisSpacing: 12),
      itemCount: foods.length,
      itemBuilder: (context, i) => ProductCard(
        foods[i],
        onTap: () => _add(foods[i]),
        onAdd: () => _add(foods[i], quick: true),
      ),
    );
  }

  Widget _products(BuildContext context, MenuState state) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(children: [
            _layoutSwitch(context, state),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                // Cleared when the menu is loaded again.
                key: ValueKey(_menuType),
                onChanged: context.read<MenuCubit>().search,
                decoration: InputDecoration(
                  hintText: context.tr('ابحث عن منتج', 'Search products'),
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
          ]),
        ),
        if (!state.categoriesAsCards && MediaQuery.sizeOf(context).width < 600) CategoryChips(state: state),
        if (state.categoriesAsCards && state.categoryId != null) _categoryBar(context, state),
        Expanded(child: _content(context, state)),
      ]);

  void _sheet(Widget child) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => child,
      );

  Widget _barButton(String label, IconData icon, VoidCallback onPressed) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(label),
          ),
        ),
      );

  /// The order button of narrow screens, which opens the cart or the table's
  /// bill as a sheet.
  Widget? _orderButton() {
    final table = _table;
    if (table != null) {
      return BlocBuilder<TableOrderCubit, TableOrderState>(
        bloc: table,
        builder: (context, state) => _barButton(
          '${context.tr('ترابيزة', 'Table')} ${state.order?.table ?? ''} (${state.order?.items.length ?? 0})  ${state.order?.totalAmount ?? ''}',
          Icons.table_restaurant_outlined,
          () => _sheet(BlocProvider.value(
            value: table,
            child: Builder(
              builder: (sheet) => TableOrderPanel(onClose: () {
                Navigator.pop(sheet);
                _leaveTable();
              }),
            ),
          )),
        ),
      );
    }
    if (_dineIn) return null;
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) => _barButton(
        '${context.tr('الأوردر', 'Order')} (${state.items.length})  ${state.cart?.totalAmount ?? '0.00'}',
        Icons.shopping_basket_outlined,
        () => _sheet(MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<CartCubit>()),
            // Editing a line needs the products.
            BlocProvider.value(value: context.read<MenuCubit>()),
          ],
          child: const CartPanel(),
        )),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
        // Back leaves the table, then the tables, before the screen.
        canPop: !_dineIn,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          _table != null ? _leaveTable() : _selectType(context.read<CartCubit>().state.orderType);
        },
        child: MultiBlocListener(
          listeners: [
            BlocListener<CartCubit, CartState>(listener: _listen),
            BlocListener<CartCubit, CartState>(
              listenWhen: (a, b) => a.orderType != b.orderType,
              listener: (_, __) => _syncMenu(),
            ),
          ],
          child: RealtimeListener(
            events: const {'menu.updated'},
            onChange: _onMenuUpdated,
            child: RealtimeListener(
            events: const {'bootstrap.updated'},
            onChange: _onSetupUpdated,
            child: LayoutBuilder(builder: (context, size) {
            // Wide screens give the order the full height, beside the top bar.
            final wide = size.maxWidth >= 900;
            final table = _table;
            final selling = _dineIn && table == null
                ? TablesView(onOpen: _openTable)
                : BlocBuilder<MenuCubit, MenuState>(
                    builder: (context, state) => Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      if (!state.categoriesAsCards && size.maxWidth >= 600) CategoryRail(state: state),
                      Expanded(child: _products(context, state)),
                    ]),
                  );
            final order = table != null
                ? BlocProvider.value(value: table, child: TableOrderPanel(onClose: _leaveTable))
                : (_dineIn ? null : const CartPanel());
            final appBar = PosAppBar(dineIn: _dineIn, onType: _selectType, onOrders: _openOrders);
            return Scaffold(
              appBar: wide ? null : appBar,
              drawer: AppDrawer(onRefresh: _refresh, onOrders: _openOrders),
              body: wide
                  ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Expanded(
                        child: Column(children: [
                          appBar,
                          Expanded(child: SafeArea(top: false, child: selling)),
                        ]),
                      ),
                      if (order != null) ...[
                        VerticalDivider(width: 1, color: lineColor),
                        SizedBox(
                          width: size.maxWidth >= 1200 ? 420 : 380,
                          child: ColoredBox(color: surfaceColor, child: SafeArea(left: false, child: order)),
                        ),
                      ],
                    ])
                  : SafeArea(top: false, child: selling),
              bottomNavigationBar: wide ? null : _orderButton(),
            );
          }))),
        ),
      );
}
