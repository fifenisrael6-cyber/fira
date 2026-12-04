// ignore_for_file: deprecated_member_use, prefer_interpolation_to_compose_strings

import 'package:flutter/material.dart';

void main() => runApp(const FiraParkingApp());

const ink = Color(0xFF172B4D);
const muted = Color(0xFF718096);
const canvas = Color(0xFFF4F7FB);
const teal = Color(0xFF087E8B);
const mint = Color(0xFFE4F5F1);
const rose = Color(0xFFFFE9E7);
const amber = Color(0xFFFFF3DA);

class FiraParkingApp extends StatelessWidget {
  const FiraParkingApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'FIRA Parking',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: teal),
          scaffoldBackgroundColor: canvas,
          appBarTheme: const AppBarTheme(backgroundColor: canvas, foregroundColor: ink),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFFF7F9FC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
          ),
        ),
        home: const ParkingHome(),
      );
}

class ParkingSlot {
  ParkingSlot(this.code, {this.occupied = false});
  final String code;
  bool occupied;
}

class VehicleRecord {
  VehicleRecord({
    required this.driver,
    required this.plate,
    required this.kind,
    required this.slotCode,
    required this.enteredAt,
    this.exitedAt,
    this.fee = 0,
  });
  final String driver;
  final String plate;
  final String kind;
  final String slotCode;
  final DateTime enteredAt;
  DateTime? exitedAt;
  int fee;
  bool get isInside => exitedAt == null;
}

class ParkingHome extends StatefulWidget {
  const ParkingHome({super.key});
  @override
  State<ParkingHome> createState() => _ParkingHomeState();
}

class _ParkingHomeState extends State<ParkingHome> {
  int page = 0;
  String filter = 'Toutes';
  final slots = List.generate(16, (i) => ParkingSlot('A' + (i + 1).toString().padLeft(2, '0')));
  late final List<VehicleRecord> vehicles = _samples();

  List<VehicleRecord> _samples() {
    final now = DateTime.now();
    final list = [
      VehicleRecord(driver: 'Mireille T.', plate: 'CE 248 AB', kind: 'Voiture', slotCode: 'A01', enteredAt: now.subtract(const Duration(hours: 1, minutes: 20))),
      VehicleRecord(driver: 'Patrick N.', plate: 'LT 903 CD', kind: 'SUV', slotCode: 'A02', enteredAt: now.subtract(const Duration(hours: 2, minutes: 10))),
      VehicleRecord(driver: 'Junior M.', plate: 'CE 517 EF', kind: 'Moto', slotCode: 'A03', enteredAt: now.subtract(const Duration(minutes: 35))),
    ];
    for (final v in list) {
      slots.firstWhere((s) => s.code == v.slotCode).occupied = true;
    }
    return list;
  }

  List<VehicleRecord> get active => vehicles.where((v) => v.isInside).toList()
    ..sort((a, b) => b.enteredAt.compareTo(a.enteredAt));
  List<VehicleRecord> get history => vehicles.where((v) => !v.isInside).toList()
    ..sort((a, b) => b.exitedAt!.compareTo(a.exitedAt!));
  int get occupied => slots.where((s) => s.occupied).length;
  int get free => slots.length - occupied;
  int get revenue => history.where((v) => _sameDay(v.exitedAt!, DateTime.now()))
      .fold(0, (sum, v) => sum + v.fee);

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  String money(int n) => n.toString() + ' FCFA';
  String time(DateTime d) => d.hour.toString().padLeft(2, '0') + ':' + d.minute.toString().padLeft(2, '0');

  void message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> addVehicle({String? preferred}) async {
    final available = slots.where((s) => !s.occupied).toList();
    if (available.isEmpty) {
      message('Aucune place libre pour le moment.');
      return;
    }
    final driver = TextEditingController();
    final plate = TextEditingController();
    var selectedSlot = preferred != null && available.any((s) => s.code == preferred)
        ? preferred
        : available.first.code;
    var kind = 'Voiture';

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Nouvelle entrée', style: TextStyle(color: ink, fontWeight: FontWeight.w800)),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: driver, textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nom du conducteur', prefixIcon: Icon(Icons.person_outline))),
                const SizedBox(height: 12),
                TextField(controller: plate, textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'Immatriculation', prefixIcon: Icon(Icons.pin_outlined))),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: kind,
                  decoration: const InputDecoration(labelText: 'Type de véhicule'),
                  items: ['Voiture', 'SUV', 'Moto', 'Camionnette']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                  onChanged: (v) => refresh(() => kind = v ?? 'Voiture'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedSlot,
                  decoration: const InputDecoration(labelText: 'Place attribuée'),
                  items: available.map((s) => DropdownMenuItem(value: s.code, child: Text(s.code))).toList(),
                  onChanged: (v) => refresh(() => selectedSlot = v ?? available.first.code),
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Annuler')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: teal),
              onPressed: () {
                if (driver.text.trim().isEmpty || plate.text.trim().isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text('Renseignez le conducteur et l’immatriculation.')),
                  );
                  return;
                }
                Navigator.pop(dialogContext, {
                  'driver': driver.text.trim(),
                  'plate': plate.text.trim().toUpperCase(),
                  'kind': kind,
                  'slot': selectedSlot,
                });
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
    driver.dispose();
    plate.dispose();
    if (result == null || !mounted) return;
    setState(() {
      slots.firstWhere((s) => s.code == result['slot']).occupied = true;
      vehicles.add(VehicleRecord(
        driver: result['driver']!, plate: result['plate']!, kind: result['kind']!,
        slotCode: result['slot']!, enteredAt: DateTime.now(),
      ));
    });
    message('Entrée enregistrée : ' + result['slot']!);
  }

  void exitVehicle(VehicleRecord v) {
    final now = DateTime.now();
    final minutes = now.difference(v.enteredAt).inMinutes;
    final hours = minutes <= 0 ? 1 : (minutes / 60).ceil();
    setState(() {
      v.exitedAt = now;
      v.fee = hours * 500;
      slots.firstWhere((s) => s.code == v.slotCode).occupied = false;
    });
    message('Sortie enregistrée. Montant indicatif : ' + money(v.fee));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, size) {
        final wide = size.maxWidth >= 820;
        final pages = [dashboard(), slotsPage(), vehiclesPage(), historyPage()];
        return Scaffold(
          body: SafeArea(
            child: Row(children: [
              if (wide) sidebar(),
              Expanded(child: Column(children: [
                topBar(wide),
                Expanded(child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: KeyedSubtree(key: ValueKey(page), child: pages[page]),
                )),
              ])),
            ]),
          ),
          bottomNavigationBar: wide ? null : bottomNav(),
        );
      });

  Widget sidebar() => Container(
        width: 244,
        color: const Color(0xFF14263F),
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: teal, borderRadius: BorderRadius.circular(13)),
                child: const Icon(Icons.local_parking_rounded, color: Colors.white, size: 25)),
            const SizedBox(width: 11),
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('FIRA', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
              Text('PARKING MANAGER', style: TextStyle(color: Color(0xFF9EB0C7), fontSize: 9, letterSpacing: 1.1)),
            ]),
          ]),
          const SizedBox(height: 42),
          const Text('MENU PRINCIPAL', style: TextStyle(color: Color(0xFF8397B2), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
          const SizedBox(height: 13),
          navItem(0, Icons.grid_view_rounded, 'Vue générale'),
          navItem(1, Icons.local_parking_rounded, 'Places de parking'),
          navItem(2, Icons.directions_car_filled_rounded, 'Véhicules'),
          navItem(3, Icons.receipt_long_rounded, 'Historique'),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF203752), borderRadius: BorderRadius.circular(15)),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.wifi_off_rounded, color: Color(0xFF7DD9C6), size: 20),
              SizedBox(height: 9),
              Text('Mode local', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              SizedBox(height: 4),
              Text('Aucun serveur ni base de données.', style: TextStyle(color: Color(0xFFB4C2D3), fontSize: 11)),
            ]),
          ),
          const SizedBox(height: 14),
          const Text('FIRA Parking • v1.0', style: TextStyle(color: Color(0xFF8397B2), fontSize: 10)),
        ]),
      );

  Widget navItem(int index, IconData icon, String label) {
    final selected = page == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => page = index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          decoration: BoxDecoration(color: selected ? teal : Colors.transparent, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Icon(icon, color: selected ? Colors.white : const Color(0xFFB4C2D3), size: 19),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: selected ? Colors.white : const Color(0xFFB4C2D3), fontSize: 13, fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
          ]),
        ),
      ),
    );
  }

  Widget topBar(bool wide) {
    const titles = ['Vue générale', 'Places de parking', 'Véhicules', 'Historique'];
    final now = DateTime.now();
    const months = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];
    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 30 : 18, 18, wide ? 30 : 18, 12),
      child: Row(children: [
        if (!wide) Container(width: 38, height: 38, decoration: BoxDecoration(color: teal, borderRadius: BorderRadius.circular(11)),
            child: const Icon(Icons.local_parking_rounded, color: Colors.white)),
        if (!wide) const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titles[page], style: const TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w800)),
          Text('Aujourd’hui, ' + now.day.toString() + ' ' + months[now.month - 1] + ' ' + now.year.toString(),
              style: const TextStyle(color: muted, fontSize: 11)),
        ])),
        if (wide)
          OutlinedButton.icon(onPressed: () => addVehicle(), icon: const Icon(Icons.add, size: 18),
              label: const Text('Nouvelle entrée'),
              style: OutlinedButton.styleFrom(foregroundColor: teal, side: const BorderSide(color: Color(0xFFD3E6E7)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13)))
        else
          IconButton.filledTonal(onPressed: () => addVehicle(), icon: const Icon(Icons.add),
              style: IconButton.styleFrom(backgroundColor: mint, foregroundColor: teal), tooltip: 'Nouvelle entrée'),
        const SizedBox(width: 8),
        const CircleAvatar(radius: 18, backgroundColor: Color(0xFFE4ECF5), child: Icon(Icons.person_outline, color: ink, size: 20)),
      ]),
    );
  }

  Widget bottomNav() => NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (i) => setState(() => page = i),
        backgroundColor: Colors.white,
        indicatorColor: mint,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.local_parking_rounded), label: 'Places'),
          NavigationDestination(icon: Icon(Icons.directions_car_rounded), label: 'Véhicules'),
          NavigationDestination(icon: Icon(Icons.receipt_long_rounded), label: 'Historique'),
        ],
      );

  Widget body(Widget child) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1180), child: child)),
      );

  Widget dashboard() => body(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        welcomeBanner(),
        const SizedBox(height: 18),
        LayoutBuilder(builder: (context, c) => GridView.count(
          crossAxisCount: c.maxWidth > 850 ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: c.maxWidth < 380 ? 1.45 : 1.8,
          children: [
            statCard('Places totales', slots.length.toString(), Icons.grid_view_rounded, const Color(0xFFEAF0FA), const Color(0xFF45658D)),
            statCard('Places occupées', occupied.toString(), Icons.directions_car_filled_rounded, rose, const Color(0xFFD65B50)),
            statCard('Places libres', free.toString(), Icons.check_circle_outline_rounded, mint, teal),
            statCard('Recettes du jour', money(revenue), Icons.account_balance_wallet_outlined, amber, const Color(0xFFB77A19)),
          ],
        )),
        const SizedBox(height: 25),
        section('Occupation du parking', 'Voir les places', () => setState(() => page = 1)),
        const SizedBox(height: 12),
        occupancyCard(),
        const SizedBox(height: 25),
        section('Dernières entrées', 'Tous les véhicules', () => setState(() => page = 2)),
        const SizedBox(height: 10),
        vehicleList(active.take(4).toList(), compact: true),
      ]));

  Widget welcomeBanner() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF123D55), Color(0xFF087E8B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Bonjour, gestionnaire 👋', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 7),
            const Text('Votre parking en un coup d’œil.', style: TextStyle(color: Color(0xFFD7EEF0), fontSize: 12)),
            const SizedBox(height: 17),
            FilledButton.icon(onPressed: () => addVehicle(), icon: const Icon(Icons.add, size: 17),
                label: const Text('Enregistrer une entrée'),
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF126B76), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12))),
          ])),
          const SizedBox(width: 10),
          Container(width: 78, height: 78, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(22)),
              child: const Icon(Icons.local_parking_rounded, color: Colors.white, size: 47)),
        ]),
      );

  Widget statCard(String title, String value, IconData icon, Color bg, Color fg) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFEBEFF5))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: fg, size: 17)),
            const Spacer(),
            const Icon(Icons.more_horiz, color: Color(0xFFADB8C7), size: 19),
          ]),
          const SizedBox(height: 9),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: Text(value, style: const TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w900))),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted, fontSize: 10)),
        ]),
      );

  Widget section(String title, String action, VoidCallback onTap) => Row(children: [
        Expanded(child: Text(title, style: const TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w800))),
        TextButton(onPressed: onTap, child: Text(action, style: const TextStyle(color: teal, fontSize: 11, fontWeight: FontWeight.w700))),
      ]);

  Widget occupancyCard() {
    final ratio = occupied / slots.length;
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFEBEFF5))),
      child: Column(children: [
        Row(children: [
          Expanded(child: Text((ratio * 100).round().toString() + ' % occupé', style: const TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 16))),
          Text(occupied.toString() + ' / ' + slots.length.toString() + ' places', style: const TextStyle(color: muted, fontSize: 11)),
        ]),
        const SizedBox(height: 13),
        ClipRRect(borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(value: ratio, minHeight: 10, backgroundColor: const Color(0xFFE9EEF4), color: teal)),
        const SizedBox(height: 13),
        Row(children: [legend(teal, occupied.toString() + ' occupées'), const SizedBox(width: 17), legend(const Color(0xFFB9E6D9), free.toString() + ' libres')]),
      ]),
    );
  }

  Widget legend(Color color, String label) => Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: muted, fontSize: 10)),
      ]);

  Widget slotsPage() {
    final shown = slots.where((s) {
      if (filter == 'Occupées') return s.occupied;
      if (filter == 'Libres') return !s.occupied;
      return true;
    }).toList();
    return body(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      pageIntro('Plan des emplacements', 'Sélectionnez une place libre pour enregistrer un véhicule.'),
      const SizedBox(height: 15),
      Wrap(spacing: 8, children: ['Toutes', 'Libres', 'Occupées'].map((f) {
        final selected = filter == f;
        return ChoiceChip(label: Text(f), selected: selected, onSelected: (_) => setState(() => filter = f),
            selectedColor: mint, labelStyle: TextStyle(color: selected ? teal : muted, fontWeight: FontWeight.w700, fontSize: 11),
            side: BorderSide(color: selected ? const Color(0xFFB8DFD8) : const Color(0xFFE4EAF1)));
      }).toList()),
      const SizedBox(height: 16),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: shown.length,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 190, mainAxisSpacing: 11, crossAxisSpacing: 11, childAspectRatio: 1.18),
        itemBuilder: (context, i) => slotCard(shown[i]),
      ),
    ]));
  }

  Widget slotCard(ParkingSlot slot) {
    final matches = vehicles.where((v) => v.isInside && v.slotCode == slot.code);
    final occupant = matches.isEmpty ? null : matches.first;
    final isTaken = slot.occupied;
    final fg = isTaken ? const Color(0xFFC85B50) : teal;
    return InkWell(
      onTap: isTaken ? null : () => addVehicle(preferred: slot.code),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isTaken ? const Color(0xFFF2D7D4) : const Color(0xFFCDE8DF))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(Icons.local_parking_rounded, color: fg, size: 19), const Spacer(),
            Container(width: 7, height: 7, decoration: BoxDecoration(color: fg, shape: BoxShape.circle))]),
          const Spacer(),
          Text(slot.code, style: const TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(isTaken ? (occupant?.plate ?? 'Occupée') : 'Libre', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }

  Widget vehiclesPage() => body(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        pageIntro('Véhicules présents', 'Gérez les véhicules actuellement dans le parking.'),
        const SizedBox(height: 15),
        Row(children: [
          Expanded(child: miniInfo('Présents', active.length.toString(), Icons.directions_car_rounded, mint, teal)),
          const SizedBox(width: 10),
          Expanded(child: miniInfo('Places libres', free.toString(), Icons.check_circle_outline, const Color(0xFFEAF0FA), const Color(0xFF45658D))),
        ]),
        const SizedBox(height: 16),
        if (active.isEmpty) emptyState(Icons.no_crash_outlined, 'Aucun véhicule présent', 'Les nouvelles entrées apparaîtront ici.')
        else vehicleList(active),
      ]));

  Widget miniInfo(String label, String value, IconData icon, Color bg, Color fg) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFEBEFF5))),
        child: Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: fg, size: 19)),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 17)),
            Text(label, style: const TextStyle(color: muted, fontSize: 10)),
          ]),
        ]),
      );

  Widget vehicleList(List<VehicleRecord> list, {bool compact = false}) => Column(children: list.map((v) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: EdgeInsets.all(compact ? 12 : 15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFEBEFF5))),
        child: Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFEAF0FA), borderRadius: BorderRadius.circular(12)),
              child: Icon(v.kind == 'Moto' ? Icons.two_wheeler_rounded : Icons.directions_car_filled_rounded, color: const Color(0xFF45658D), size: 21)),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(v.plate, style: const TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 12)),
            const SizedBox(height: 3),
            Text(v.driver + ' • ' + v.slotCode, style: const TextStyle(color: muted, fontSize: 10)),
            if (!compact) Text(v.kind + ' • Entrée à ' + time(v.enteredAt), style: const TextStyle(color: muted, fontSize: 10)),
          ])),
          if (compact)
            Text(time(v.enteredAt), style: const TextStyle(color: muted, fontSize: 10))
          else
            FilledButton.tonal(onPressed: () => exitVehicle(v),
                style: FilledButton.styleFrom(backgroundColor: rose, foregroundColor: const Color(0xFFC65349), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10)),
                child: const Text('Sortie', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
        ]),
      )).toList());

  Widget historyPage() => body(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        pageIntro('Historique des sorties', 'Retrouvez les stationnements terminés et les montants calculés.'),
        const SizedBox(height: 15),
        miniInfo('Recettes enregistrées aujourd’hui', money(revenue), Icons.payments_outlined, amber, const Color(0xFFB77A19)),
        const SizedBox(height: 16),
        if (history.isEmpty) emptyState(Icons.receipt_long_outlined, 'Aucune sortie enregistrée', 'Les véhicules sortis seront affichés ici.')
        else ...history.map((v) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFEBEFF5))),
          child: Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: mint, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.check_rounded, color: teal)),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v.plate, style: const TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 12)),
              const SizedBox(height: 3),
              Text(v.driver + ' • ' + v.slotCode, style: const TextStyle(color: muted, fontSize: 10)),
              Text('Sortie : ' + time(v.exitedAt!), style: const TextStyle(color: muted, fontSize: 10)),
            ])),
            Text(money(v.fee), style: const TextStyle(color: teal, fontWeight: FontWeight.w900, fontSize: 12)),
          ]),
        )),
      ]));

  Widget pageIntro(String title, String subtitle) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
      ]);

  Widget emptyState(IconData icon, String title, String subtitle) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFEBEFF5))),
        child: Column(children: [
          Icon(icon, color: const Color(0xFF9AA9BA), size: 35),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 11)),
        ]),
      );
}
