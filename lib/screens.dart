import 'package:flutter/material.dart';

import 'models/campsite.dart';
import 'models/stay.dart';
import 'repositories/trip_repository.dart';
import 'services/services.dart';
import 'theme.dart';

part 'screens/welcome.dart';
part 'screens/explore.dart';
part 'screens/booking.dart';
part 'screens/trips.dart';
part 'screens/account.dart';
part 'screens/offline.dart';
part 'screens/recovery.dart';
part 'screens/registry.dart';

abstract class PageControls {
  void back();
  void goTo(String route, {Object? extra});
  void act(String label, [String? target]);
  Widget input(String label, String hint, String initial);
  Widget filter(String label);
  Widget alertSwitch(String label);
  Widget areaMap();
  Widget brandMark(String asset, Widget caption);

  /// Live forecast for the current campsite (and trip dates, if any).
  Widget forecast({bool details = false});
  /// The member's picture. With [edit], also take, choose and remove buttons.
  Widget profilePhoto({bool edit = false});

  Campsite get campsite;
  TripView? get trip;
  String get tripDates;
  String get draftDates;
  String? get bookingError;

  /// Price breakdown for the review screen as (item, amount), ending in Total.
  List<(String, String)> get priceLines;

  /// True while a new booking (campsite and dates) is waiting to be sent.
  bool get hasDraftBooking;
  bool get alertsOn;
  String get userName;
  String get userEmail;
  String get resetEmail;
  bool get plus;
  String get destination;
  List<Campsite> get results;
  List<Campsite> get savedSites;
  List<Campsite> get matches;
  List<TripView> get trips;
  List<TripView> get downloads;
  List<AppNotification> get notifications;
  AppNotification? get selectedNotification;
  String? distanceLabel(Campsite site);

  /// The campsite with this id or name, if it is in the catalog.
  Campsite? siteFor(String idOrName);
  String get locationMessage;
  String get shareLink;
  bool get showDemo;
  bool get localMode;
  bool get nearMe;
}

typedef PageWidgets = List<Widget> Function(PageControls ui);

class CampPage {
  const CampPage(
    this.route,
    this.name,
    this.header,
    this.body, {
    this.tabs = false,
  });
  final String route, name;
  final PageWidgets header, body;
  final bool tabs;
  List<String> get tabAssets => const [
    'assets/images/cbc170d6adb6bb4f.png',
    'assets/images/fd4ffee87d64d43e.png',
    'assets/images/1d68519b9523cef7.png',
    'assets/images/c742f97d6c4cfb46.png',
    'assets/images/0daa5e723ae733b3.png',
  ];
}

Widget _label(
  String value, {
  double size = 14,
  FontWeight weight = FontWeight.normal,
  Color color = ink,
}) {
  final lineHeight = size == 34
      ? 40
      : size >= 26
      ? 32
      : size >= 20
      ? 26
      : size == 12
      ? 16
      : 20;
  return Text(
    value,
    style: TextStyle(
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      color: color,
    ),
  );
}

Widget _lines(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (int i = 0; i < children.length; i++) ...[
      if (i > 0) const SizedBox(height: 6),
      children[i],
    ],
  ],
);

Widget _panel(
  List<Widget> children, {
  Color color = Colors.white,
  VoidCallback? onTap,
}) {
  final panel = Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: outline),
      boxShadow: onTap == null
          ? null
          : const [
              BoxShadow(
                color: Color(0x17263329),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
    ),
    child: _lines(children),
  );
  if (onTap == null) return panel;
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: panel,
  );
}

Widget _button(String label, VoidCallback onPressed) => FilledButton(
  onPressed: onPressed,
  child: Text(label, textAlign: TextAlign.center),
);

/// Small back link at the top left (instead of a full-width button).
Widget _back(PageControls ui) => Align(
  alignment: Alignment.centerLeft,
  child: TextButton.icon(
    onPressed: ui.back,
    style: TextButton.styleFrom(
      foregroundColor: forest,
      padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
    ),
    icon: const Icon(Icons.arrow_back_ios_new, size: 16),
    label: const Text('Back'),
  ),
);

Widget _photo(String path, double height, String label) => ClipRRect(
  borderRadius: BorderRadius.circular(16),
  child: Image.asset(
    path,
    height: height,
    width: double.infinity,
    fit: BoxFit.cover,
    semanticLabel: label,
  ),
);

/// A list row with a small photo on the left (campsites under the map,
/// trips on the Trips tab).
Widget _photoRow(
  String? image,
  String title,
  List<String> details,
  VoidCallback onTap,
) => InkWell(
  onTap: onTap,
  borderRadius: BorderRadius.circular(16),
  child: Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: outline),
    ),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: image == null
              ? Container(
                  width: 64,
                  height: 64,
                  color: softGreen,
                  child: const Icon(Icons.park_outlined, color: forest),
                )
              : Image.asset(
                  image,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  semanticLabel: title,
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _lines([
            _label(title, weight: FontWeight.w500),
            for (final line in details) _label(line, size: 12, color: muted),
          ]),
        ),
        const Icon(Icons.chevron_right, color: muted),
      ],
    ),
  ),
);

Widget _campsiteCard(
  String path,
  String name,
  List<Widget> description,
  VoidCallback onTap,
) => InkWell(
  onTap: onTap,
  borderRadius: BorderRadius.circular(20),
  child: Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: outline),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _photo(path, 142, name),
        Padding(padding: const EdgeInsets.all(16), child: _lines(description)),
      ],
    ),
  ),
);
