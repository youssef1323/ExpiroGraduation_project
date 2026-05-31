import 'package:flutter/material.dart';
import 'package:expiro_project/theme/app_colors.dart';
import 'package:expiro_project/theme/app_strings.dart';
import 'package:expiro_project/state/items_store.dart';
import 'package:expiro_project/screens/settingScreen.dart';
import 'package:expiro_project/screens/statsScreen.dart';
import 'package:expiro_project/models/items.dart';
import 'widgets/add_item_sheet.dart';
import 'widgets/edit_item_sheet.dart';
import 'widgets/item_card.dart';
import 'widgets/stat_card.dart';
import 'widgets/dropdown_menu.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int    _currentIndex  = 0;
  String _filter        = 'All';
  bool   _searchVisible = false;
  String _searchQuery   = '';
  final TextEditingController _searchController = TextEditingController();
  final FocusNode             _searchFocus      = FocusNode();

  late AnimationController _appBarController;
  late AnimationController _cardsController;
  late AnimationController _filterController;
  late AnimationController _listController;
  late AnimationController _navBarController;
  late AnimationController _searchAnim;

  late Animation<double> _appBarFade;
  late Animation<Offset>  _appBarSlide;
  late List<Animation<double>> _cardFades;
  late List<Animation<double>> _cardScales;
  late List<Animation<Offset>>  _cardSlides;
  late Animation<double> _filterFade;
  late Animation<Offset>  _filterSlide;
  late Animation<double> _listFade;
  late Animation<double> _navBarFade;
  late Animation<Offset>  _navBarSlide;
  late Animation<double> _searchFade;
  late Animation<Offset>  _searchSlide;
  late Animation<double> _searchHeight;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _playEntryAnimation();
  }

  void _setupAnimations() {
    _appBarController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _appBarFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _appBarController, curve: Curves.easeOut));
    _appBarSlide = Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero).animate(CurvedAnimation(parent: _appBarController, curve: Curves.easeOutCubic));

    _cardsController = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    _cardFades = []; _cardScales = []; _cardSlides = [];
    for (int i = 0; i < 3; i++) {
      final s = i * 0.22, e = (s + 0.55).clamp(0.0, 1.0);
      _cardFades.add(Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _cardsController, curve: Interval(s, e, curve: Curves.easeOut))));
      _cardScales.add(Tween<double>(begin: 0.82, end: 1.0).animate(CurvedAnimation(parent: _cardsController, curve: Interval(s, e, curve: Curves.easeOutBack))));
      _cardSlides.add(Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(CurvedAnimation(parent: _cardsController, curve: Interval(s, e, curve: Curves.easeOutCubic))));
    }

    _filterController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _filterFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _filterController, curve: Curves.easeOut));
    _filterSlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(CurvedAnimation(parent: _filterController, curve: Curves.easeOutCubic));

    _listController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _listFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _listController, curve: Curves.easeOut));

    _navBarController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _navBarFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _navBarController, curve: Curves.easeOut));
    _navBarSlide = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: _navBarController, curve: Curves.easeOutCubic));

    _searchAnim   = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _searchFade   = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _searchAnim, curve: Curves.easeOut));
    _searchSlide  = Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero).animate(CurvedAnimation(parent: _searchAnim, curve: Curves.easeOutCubic));
    _searchHeight = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _searchAnim, curve: Curves.easeOutCubic));
  }

  Future<void> _playEntryAnimation() async {
    _appBarController.reset(); _cardsController.reset();
    _filterController.reset(); _listController.reset(); _navBarController.reset();
    await _appBarController.forward();
    _cardsController.forward();
    await Future.delayed(const Duration(milliseconds: 320));
    _filterController.forward();
    await Future.delayed(const Duration(milliseconds: 180));
    _listController.forward();
    await Future.delayed(const Duration(milliseconds: 120));
    _navBarController.forward();
  }

  void _toggleSearch() {
    setState(() => _searchVisible = !_searchVisible);
    if (_searchVisible) {
      _searchAnim.forward();
      Future.delayed(const Duration(milliseconds: 150), () => _searchFocus.requestFocus());
    } else {
      _searchAnim.reverse();
      _searchFocus.unfocus();
      setState(() { _searchQuery = ''; _searchController.clear(); });
    }
  }

  @override
  void dispose() {
    _appBarController.dispose(); _cardsController.dispose();
    _filterController.dispose(); _listController.dispose();
    _navBarController.dispose(); _searchAnim.dispose();
    _searchController.dispose(); _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _handleDelete(BuildContext ctx, int id) async {
    final s       = AppStrings.of(ctx);
    final store   = ItemsScope.read(ctx);
    final deleted = await store.deleteItem(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.deletedItem(deleted.item.name),
            style: const TextStyle(color: Colors.red, fontSize: 14)),
        backgroundColor: const Color(0xFF0A0A14),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.teal.withOpacity(0.4)),
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: s.undo,
          textColor: AppColors.red,
          onPressed: () => store.undoDelete(deleted.item, deleted.index),
        ),
      ),
    );
  }

  void _openAddSheet() {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => AddItemSheet(
        onAdd: (String n, ProductType t, DateTime d, int q) => ItemsScope.read(context).addItem(n, t, d, q),
      ),
    );
  }

  void _openEditSheet(Item item) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => EditItemSheet(
        item: item,
        onSave: (String name, ProductType type, DateTime expiry, int qty) =>
            ItemsScope.read(context).updateItem(item.id, name, type, expiry, qty),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c     = AppColors.of(context);
    final s     = AppStrings.of(context);
    final store = ItemsScope.of(context);

    if (store.isLoading) {
      return Scaffold(
        backgroundColor: c.scaffold,
        body: Center(child: CircularProgressIndicator(color: AppColors.teal)),
      );
    }

    final pages = [
      _buildHome(c, s, store),
      const StatsScreen(),
      SettingsScreen(onClearAll: () => store.clearAll()),
    ];

    return Scaffold(
      backgroundColor: c.scaffold,
      body: pages[_currentIndex],
      bottomNavigationBar: SlideTransition(
        position: _navBarSlide,
        child: FadeTransition(
          opacity: _navBarFade,
          child: Container(
            decoration: BoxDecoration(
              color: c.navBg,
              border: Border(top: BorderSide(color: AppColors.teal.withOpacity(0.3), width: 0.5)),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (i) => setState(() => _currentIndex = i),
              backgroundColor: Colors.transparent,
              selectedItemColor: AppColors.teal,
              unselectedItemColor: c.navUnselected,
              showUnselectedLabels: true,
              elevation: 0,
              items: [
                BottomNavigationBarItem(icon: const Icon(Icons.home_outlined),     activeIcon: const Icon(Icons.home),      label: s.home),
                BottomNavigationBarItem(icon: const Icon(Icons.bar_chart_outlined), activeIcon: const Icon(Icons.bar_chart), label: s.stats),
                BottomNavigationBarItem(icon: const Icon(Icons.settings_outlined),  activeIcon: const Icon(Icons.settings),  label: s.settings),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHome(AppColors c, AppStrings s, ItemsStore store) {
    final isDark = c.isDark;

    final filterKeys   = ['All', 'Fav', 'Expired', 'Soon', 'Fresh'];
    final filterLabels = [s.all, s.fav, s.expired, s.soon, s.fresh];

    final items = store.filtered(_filter, _searchQuery);

    return Container(
      decoration: !isDark ? const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFFD6CFCF), Color(0xFFD5CECE)],
        ),
      ) : null,
      child: SafeArea(
        child: Column(
          children: [
            // ── App bar ─────────────────────────────────────────────────────
            FadeTransition(
              opacity: _appBarFade,
              child: SlideTransition(
                position: _appBarSlide,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.appName,
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.textPrimary)),
                            Text(s.appTagline,
                                style: TextStyle(fontSize: 12, color: c.textSecondary)),
                          ],
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: IconButton(
                          key: ValueKey(_searchVisible),
                          icon: Icon(_searchVisible ? Icons.close : Icons.search, color: c.textPrimary),
                          onPressed: _toggleSearch,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const HomeDropdownMenu(),
                    ],
                  ),
                ),
              ),
            ),

            // ── Search field ────────────────────────────────────────────────
            SizeTransition(
              sizeFactor: _searchHeight,
              axisAlignment: -1,
              child: FadeTransition(
                opacity: _searchFade,
                child: SlideTransition(
                  position: _searchSlide,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1C1040) : const Color(0xFFF0EDF8),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.teal.withOpacity(isDark ? 1.0 : 1.0)),
                        boxShadow: [BoxShadow(
                            color: isDark ? Colors.black.withOpacity(0.4) : Colors.black.withOpacity(0.05),
                            blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: TextField(
                        controller: _searchController,
                        focusNode:  _searchFocus,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        style: TextStyle(fontSize: 14, color: c.textPrimary),
                        decoration: InputDecoration(
                          hintText:  s.searchHint,
                          hintStyle: TextStyle(color: c.textHint, fontSize: 14),
                          prefixIcon: Icon(Icons.search, color: c.textHint, size: 20),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? GestureDetector(
                              onTap: () => setState(() { _searchQuery = ''; _searchController.clear(); }),
                              child: Icon(Icons.cancel, color: c.textHint, size: 18))
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ── Stat cards ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  StatCard(
                    value: store.totalCount,
                    label: s.totalItems,
                    fadeAnimation: _cardFades[0],
                    slideAnimation: _cardSlides[0],
                    scaleAnimation: _cardScales[0],
                    cardControllerAnimation: _cardsController,
                  ),
                  const SizedBox(width: 10),
                  StatCard(
                    value: store.soonCount,
                    label: s.expireSoon,
                    fadeAnimation: _cardFades[1],
                    slideAnimation: _cardSlides[1],
                    scaleAnimation: _cardScales[1],
                    cardControllerAnimation: _cardsController,
                  ),
                  const SizedBox(width: 10),
                  StatCard(
                    value: store.expiredCount,
                    label: s.expired,
                    fadeAnimation: _cardFades[2],
                    slideAnimation: _cardSlides[2],
                    scaleAnimation: _cardScales[2],
                    cardControllerAnimation: _cardsController,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ── Filter tabs ─────────────────────────────────────────────────
            if (!_searchVisible)
              FadeTransition(
                opacity: _filterFade,
                child: SlideTransition(
                  position: _filterSlide,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: c.filterBg,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: AppColors.teal),
                      ),
                      child: Row(
                        children: List.generate(filterKeys.length, (i) {
                          final key    = filterKeys[i];
                          final label  = filterLabels[i];
                          final active = _filter == key;
                          final isFav  = key == 'Fav';
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _filter = key),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: active
                                      ? (isFav ? const Color(0xFFB8860B) : AppColors.purple)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(26),
                                  boxShadow: active
                                      ? [BoxShadow(
                                      color: (isFav ? const Color(0xFFFFB300) : AppColors.purple).withOpacity(0.35),
                                      blurRadius: 6)]
                                      : [],
                                ),
                                child: Center(
                                  child: isFav
                                      ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        active ? Icons.star_rounded : Icons.star_outline_rounded,
                                        size: 13,
                                        color: active ? Colors.white : const Color(0xFFFFB300),
                                      ),
                                      const SizedBox(width: 3),
                                      Text(label,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                                            color: active ? Colors.white : const Color(0xFFFFB300),
                                          )),
                                    ],
                                  )
                                      : Text(label,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                                        color: active ? Colors.white : c.textSecondary,
                                      )),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ),

            if (!_searchVisible) const SizedBox(height: 10),
            if (_searchVisible)  const SizedBox(height: 4),

            // ── Items list ──────────────────────────────────────────────────
            Expanded(
              child: FadeTransition(
                opacity: _listFade,
                child: items.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _searchQuery.isNotEmpty
                            ? Icons.search_off_rounded
                            : _filter == 'Fav'
                            ? Icons.star_outline_rounded
                            : Icons.filter_alt_outlined,
                        size: 60,
                        color: _filter == 'Fav' && _searchQuery.isEmpty
                            ? const Color(0xFFFFB300)
                            : c.textHint,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _searchQuery.isNotEmpty
                            ? '${s.noResults} "$_searchQuery"'
                            : _filter == 'Fav'
                            ? s.noFavs
                            : s.noItems,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.textSecondary, fontSize: 14),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: items.length,
                  itemBuilder: (ctx, i) => ItemCard(
                    item: items[i],
                    index: i,
                    searchQuery: _searchQuery,
                    onEdit: _openEditSheet,
                    onDelete: (Item item) => _handleDelete(context, item.id),
                  ),
                ),
              ),
            ),

            // ── Add button ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: GestureDetector(
                onTap: _openAddSheet,
                child: Container(
                  width: double.infinity, height: 54,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF281C30), Color(0xFF4C1D77)],
                      begin: Alignment.centerLeft, end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(
                        color: const Color(0xFF7B3BC5).withOpacity(0.4),
                        blurRadius: 14, offset: const Offset(0, 4))],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(s.addItem,
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
