part of '../screens.dart';

List<Widget> _offlineHeader(PageControls ui) => [
  _back(ui),
  _label('You’re offline', size: 26, weight: FontWeight.bold),
  _label('Your trip can still come with you.', color: muted),
];

List<Widget> _offlineBody(PageControls ui) => [
  _panel([
    _label('Live updates are paused', weight: FontWeight.w500),
    _label('Reconnect to refresh weather and park advisories.'),
  ], color: softGreen),
  _button('Open downloaded trip', () => ui.act('Open downloaded trip')),
  _button('Try connection again', () => ui.act('Try connection again')),
];

List<Widget> _downloadedHeader(PageControls ui) => [
  _back(ui),
  _label('Offline trip summary', size: 26, weight: FontWeight.bold),
  _label('Saved snapshot · Conditions may be outdated.'),
];

List<Widget> _downloadedBody(PageControls ui) {
  final site = ui.campsite;
  final record = ui.trip?.record;
  final saved = record?.downloadedDates ?? '';
  return [
    _photo(site.image, 160, site.name),
    _panel([
      _label('Your trip', weight: FontWeight.w500),
      _label('${site.name} · ${site.area}'),
      _label(saved.isNotEmpty ? saved : ui.tripDates),
      if (record != null) _label(record.status, size: 12, color: muted),
      if (saved.isEmpty)
        _label('No offline copy saved yet', size: 12, color: muted),
    ], color: softGreen),
    _panel([
      _label('Find the site without signal', weight: FontWeight.w500),
      _label(
        'GPS ${site.latitude.toStringAsFixed(4)}, '
        '${site.longitude.toStringAsFixed(4)}',
      ),
      _label('Enter these in any maps app.', size: 12, color: muted),
    ]),
    _panel([
      _label('Site rules', weight: FontWeight.w500),
      _label(site.fireRule),
      _label(site.fireDetail, size: 12, color: muted),
      _label(site.closures, size: 12, color: muted),
      _label(
        site.petFriendly ? 'Pets welcome on a leash' : 'No pets at this site',
        size: 12,
        color: muted,
      ),
    ]),
    if (ui.trip != null)
      _panel([
        _label('Who’s coming', weight: FontWeight.w500),
        _label(ui.trip!.people),
      ]),
    _panel([
      _label('Packing checklist', weight: FontWeight.w500),
      for (final item in _packingList(site, record?.stay?.nights ?? 2))
        _label('•  $item'),
    ]),
    _panel([
      _label('Saved snapshot', weight: FontWeight.w500, color: _warning),
      _label(
        'Recheck weather, fire rules and road access when you have signal.',
        color: _warning,
      ),
    ], color: _warningSurface),
    _button('Refresh while online', () => ui.act('Refresh download')),
    _button('Delete downloaded copy', () => ui.act('Delete downloaded copy')),
    _button('All downloads', () => ui.act('Downloaded summaries')),
  ];
}

/// A short checklist built from the site's rules and the trip length.
List<String> _packingList(Campsite site, int nights) {
  final rule = site.fireRule.toLowerCase();
  final noFires =
      rule.contains('ban') ||
      rule.contains('prohibited') ||
      rule.contains('no campfires');
  return [
    site.siteType == 'Tent'
        ? 'Tent, stakes and ground cloth'
        : 'RV hookup cord and leveling blocks',
    'Sleeping bags and pads',
    noFires
        ? 'Propane stove (no wood or charcoal fires)'
        : 'Local firewood, matches and a bucket of water',
    'Meals and snacks for ${nights + 1} days',
    'Water: about 1 gallon per person per day',
    'Headlamp and spare batteries',
    'Warm layers for the night',
    'First aid kit',
    if (site.petFriendly) 'Leash, bowl and pet food',
    'Trash bags to pack everything out',
  ];
}

List<Widget> _loadingHeader(PageControls ui) => [
  _label('CAMPREADY', size: 12, color: forest),
  _label('Finding your outside', size: 26, weight: FontWeight.bold),
  _label('Checking campsites and trip conditions…', color: muted),
];

List<Widget> _loadingBody(PageControls ui) => [
  ui.brandMark(
    'assets/images/e2b5a5974f266a55.png',
    _label('A little more ready.', weight: FontWeight.w500, color: forest),
  ),
  _label('This will only take a moment.', color: muted),
];

List<Widget> _serviceerrorHeader(PageControls ui) => [
  _back(ui),
  _label('We couldn’t load campsites', size: 26, weight: FontWeight.bold),
  _label('Please try again in a moment.', color: muted),
];

List<Widget> _serviceerrorBody(PageControls ui) => [
  _panel([
    _label('Your saved plans are safe', weight: FontWeight.w500),
    _label('The campsite service is temporarily unavailable.'),
  ], color: softGreen),
  _button('Try again', () => ui.act('Try connection again')),
  _button('View saved trips', () => ui.act('View trips')),
];
