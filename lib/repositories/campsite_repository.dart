import '../models/campsite.dart';
import '../services/services.dart';

const campsiteCatalog = [
  Campsite(
    id: 'redwood-grove',
    name: 'Redwood Grove',
    area: 'Santa Cruz, California',
    image: 'assets/images/a1bf3d0137c87172.png',
    description: 'A quiet clearing beneath the redwoods. Set up your tent, explore nearby trails, and slow down.',
    latitude: 37.0397,
    longitude: -122.0628,
    pricePerNight: 65,
    siteType: 'Tent',
    maxGuests: 2,
    petFriendly: true,
    conditionsKnown: true,
    fireRule: 'Fire ban in effect · No campfires',
    fireDetail: 'Avoid wood and charcoal fires. Ask the campsite host which cooking equipment is permitted before packing.',
    closures: 'No trail or road closures reported near this campsite.',
  ),
  Campsite(
    id: 'sunset-ridge',
    name: 'Sunset Ridge',
    area: 'Boulder Creek, California',
    image: 'assets/images/5b5ffeae6b8241ad.png',
    description: 'Open mountain views, RV-friendly spaces and room for up to 4 travelers.',
    latitude: 37.1263,
    longitude: -122.1222,
    pricePerNight: 55,
    siteType: 'RV',
    maxGuests: 4,
    petFriendly: false,
    conditionsKnown: false,
    fireRule: 'Fire rules not confirmed',
    fireDetail: 'We couldn’t confirm current fire rules for this site. Check with the host before travelling.',
    closures: 'Closure notices are unavailable for this site.',
  ),
];


/// Twelve more sample campsites shown in the app (tests use [campsiteCatalog]).
const moreCampsites = [
  Campsite(
    id: 'pine-hollow',
    name: 'Pine Hollow',
    area: 'Boulder Creek, California',
    image: 'assets/images/site-pine-hollow.jpg',
    description: 'Tall pines, soft needles underfoot and a creek you can hear from your tent.',
    latitude: 37.1720,
    longitude: -122.2220,
    pricePerNight: 45,
    siteType: 'Tent',
    maxGuests: 4,
    petFriendly: true,
    conditionsKnown: true,
    fireRule: 'Campfires allowed in fire rings',
    fireDetail: 'Use the metal fire ring at your site and keep a bucket of water nearby. Put fires out fully before bed.',
    closures: 'No trail or road closures reported near this campsite.',
  ),
  Campsite(
    id: 'cypress-cove',
    name: 'Cypress Cove',
    area: 'Big Sur, California',
    image: 'assets/images/site-cypress-cove.jpg',
    description: 'Clifftop tent sites above the Pacific with sunsets straight out to sea.',
    latitude: 36.2704,
    longitude: -121.8081,
    pricePerNight: 85,
    siteType: 'Tent',
    maxGuests: 2,
    petFriendly: false,
    conditionsKnown: true,
    fireRule: 'Fire ban in effect · No campfires',
    fireDetail: 'High winds on the bluffs. Campfires and charcoal are not allowed; gas stoves only.',
    closures: 'Highway 1 has a one-lane section south of the campsite. Expect short waits.',
  ),
  Campsite(
    id: 'granite-meadow',
    name: 'Granite Meadow',
    area: 'Yosemite, California',
    image: 'assets/images/site-granite-meadow.jpg',
    description: 'A wildflower meadow under granite domes, with big group sites near the trailhead.',
    latitude: 37.7520,
    longitude: -119.8060,
    pricePerNight: 36,
    siteType: 'Tent',
    maxGuests: 6,
    petFriendly: true,
    conditionsKnown: true,
    fireRule: 'Campfires allowed 5 pm – 10 pm',
    fireDetail: 'Fires only in provided rings between 5 pm and 10 pm. Collect only dead and down wood.',
    closures: 'Tioga Road is closed for the season east of the campground.',
  ),
  Campsite(
    id: 'lakeview-pines',
    name: 'Lakeview Pines',
    area: 'South Lake Tahoe, California',
    image: 'assets/images/site-lakeview-pines.jpg',
    description: 'RV spaces among the pines, a short walk from the lake shore and the snowy peaks.',
    latitude: 38.9350,
    longitude: -120.0400,
    pricePerNight: 70,
    siteType: 'RV',
    maxGuests: 6,
    petFriendly: true,
    conditionsKnown: true,
    fireRule: 'Campfires allowed in fire rings',
    fireDetail: 'Fires in the rings at each site only. Keep water nearby and put fires out completely.',
    closures: 'No trail or road closures reported near this campsite.',
  ),
  Campsite(
    id: 'fogline-bluffs',
    name: 'Fogline Bluffs',
    area: 'Half Moon Bay, California',
    image: 'assets/images/site-fogline-bluffs.jpg',
    description: 'Ocean-view RV spots on the coastal bluffs. Mornings are foggy, afternoons clear.',
    latitude: 37.4680,
    longitude: -122.4460,
    pricePerNight: 60,
    siteType: 'RV',
    maxGuests: 4,
    petFriendly: true,
    conditionsKnown: true,
    fireRule: 'Beach fires prohibited',
    fireDetail: 'No fires on the beach or bluffs. Fire rings at the RV pads are allowed when winds are low.',
    closures: 'The bluff trail is closed north of the campsite for erosion repair.',
  ),
  Campsite(
    id: 'oak-ridge',
    name: 'Oak Ridge',
    area: 'Mount Diablo, California',
    image: 'assets/images/site-oak-ridge.jpg',
    description: 'Golden hills, shady oaks and wide views across the bay at sunset.',
    latitude: 37.8810,
    longitude: -121.9140,
    pricePerNight: 30,
    siteType: 'Tent',
    maxGuests: 4,
    petFriendly: false,
    conditionsKnown: true,
    fireRule: 'Fire ban in effect · No campfires',
    fireDetail: 'Dry grass season. No wood or charcoal fires; gas stoves only, away from dry vegetation.',
    closures: 'Summit Road closes at sunset.',
  ),
  Campsite(
    id: 'pinnacle-rocks',
    name: 'Pinnacle Rocks',
    area: 'Pinnacles, California',
    image: 'assets/images/site-pinnacle-rocks.jpg',
    description: 'Red rock spires, talus caves and dark night skies for stargazing.',
    latitude: 36.4930,
    longitude: -121.1460,
    pricePerNight: 40,
    siteType: 'Tent',
    maxGuests: 6,
    petFriendly: false,
    conditionsKnown: true,
    fireRule: 'Fire ban in effect · No campfires',
    fireDetail: 'Dry season in the park. No wood or charcoal fires; gas stoves only.',
    closures: 'No trail or road closures reported near this campsite.',
  ),
  Campsite(
    id: 'driftwood-dunes',
    name: 'Driftwood Dunes',
    area: 'Marina, California',
    image: 'assets/images/site-driftwood-dunes.jpg',
    description: 'RV sites behind the dunes, steps from a wide, quiet beach.',
    latitude: 36.7010,
    longitude: -121.8070,
    pricePerNight: 75,
    siteType: 'RV',
    maxGuests: 2,
    petFriendly: true,
    conditionsKnown: true,
    fireRule: 'Campfires allowed in fire rings',
    fireDetail: 'Fires only in the rings at each pad. No fires on the dunes or the beach.',
    closures: 'The beach boardwalk is closed for repairs; use the north access path.',
  ),
  Campsite(
    id: 'coastal-fern',
    name: 'Coastal Fern Camp',
    area: 'Point Reyes, California',
    image: 'assets/images/site-coastal-fern.jpg',
    description: 'Walk-in tent sites in a misty fern forest, a short hike from the coast.',
    latitude: 38.0400,
    longitude: -122.8000,
    pricePerNight: 50,
    siteType: 'Tent',
    maxGuests: 2,
    petFriendly: false,
    conditionsKnown: true,
    fireRule: 'Fire ban in effect · No campfires',
    fireDetail: 'Wood fires are not allowed at walk-in sites. Bring a gas stove.',
    closures: 'No trail or road closures reported near this campsite.',
  ),
  Campsite(
    id: 'river-bend',
    name: 'River Bend',
    area: 'Guerneville, California',
    image: 'assets/images/site-river-bend.jpg',
    description: 'Redwoods along the Russian River, with a sandy bank for swimming and paddling.',
    latitude: 38.5020,
    longitude: -123.0030,
    pricePerNight: 48,
    siteType: 'Tent',
    maxGuests: 4,
    petFriendly: true,
    conditionsKnown: true,
    fireRule: 'Campfires allowed in fire rings',
    fireDetail: 'Fires in rings only. Keep fires small on windy evenings.',
    closures: 'River access is closed downstream of the bridge after recent storms.',
  ),
  Campsite(
    id: 'henry-creek',
    name: 'Henry Creek Hollow',
    area: 'Morgan Hill, California',
    image: 'assets/images/site-henry-creek.jpg',
    description: 'A quiet creekside hollow under oaks. Bring water; the nearest town is 30 minutes away.',
    latitude: 37.1870,
    longitude: -121.5460,
    pricePerNight: 25,
    siteType: 'Tent',
    maxGuests: 2,
    petFriendly: true,
    conditionsKnown: true,
    fireRule: 'No campfire restrictions',
    fireDetail: 'Campfires are allowed in the fire ring. Keep a bucket of water nearby and put fires out completely.',
    closures: 'No trail or road closures reported near this campsite.',
  ),
  Campsite(
    id: 'desert-star',
    name: 'Desert Star Camp',
    area: 'Joshua Tree, California',
    image: 'assets/images/site-desert-star.jpg',
    description: 'Wide-open desert sites among Joshua trees, with some of the darkest skies in the state.',
    latitude: 33.8810,
    longitude: -115.9010,
    pricePerNight: 35,
    siteType: 'RV',
    maxGuests: 6,
    petFriendly: true,
    conditionsKnown: true,
    fireRule: 'Campfires allowed in fire rings',
    fireDetail: 'Fires in the provided rings only. Bring your own firewood; gathering is not allowed.',
    closures: 'No trail or road closures reported near this campsite.',
  ),
];

/// Sunset Ridge as shown in the app, with confirmed sample conditions.
/// (Tests keep the original entry with unknown conditions.)
const _sunsetRidgeConfirmed = Campsite(
  id: 'sunset-ridge',
  name: 'Sunset Ridge',
  area: 'Boulder Creek, California',
  image: 'assets/images/5b5ffeae6b8241ad.png',
  description: 'Open mountain views, RV-friendly spaces and room for up to 4 travelers.',
  latitude: 37.1263,
  longitude: -122.1222,
  pricePerNight: 55,
  siteType: 'RV',
  maxGuests: 4,
  petFriendly: false,
  conditionsKnown: true,
  fireRule: 'No campfire restrictions',
  fireDetail: 'Campfires are allowed in the fire rings. Keep a bucket of water nearby and put fires out completely.',
  closures: 'No trail or road closures reported near this campsite.',
);

/// Every campsite in the app: the original two, then the rest.
final allCampsites = <Campsite>[
  campsiteCatalog.first,
  _sunsetRidgeConfirmed,
  ...moreCampsites,
];

/// Campsite catalog plus each user's saved campsites in Firestore.
class CampsiteRepository {
  CampsiteRepository(this._firestore, {this.catalog = campsiteCatalog});

  final FirestoreService _firestore;
  final List<Campsite> catalog;

  List<Campsite> get all => catalog;

  /// Accepts the id or, for older saved data, the display name.
  Campsite? byId(String? idOrName) {
    if (idOrName == null) return null;
    for (final site in catalog) {
      if (site.id == idOrName || site.name == idOrName) return site;
    }
    return null;
  }

  List<Campsite> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return catalog;
    return catalog
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.area.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<Set<String>> savedIds(String uid) async {
    final saved = await _firestore.savedCampsites(uid);
    return {
      for (final item in saved)
        if (byId(item.siteId) != null) byId(item.siteId)!.id,
    };
  }

  Future<void> save(String uid, Campsite site) => _firestore.saveCampsite(
    uid,
    SavedCampsite(siteId: site.id, name: site.name, pricePerNight: site.price),
  );

  Future<void> remove(String uid, Campsite site) async {
    await _firestore.removeCampsite(uid, site.id);
    // Older saves used the name as the document id.
    if (site.name != site.id) {
      await _firestore.removeCampsite(uid, site.name);
    }
  }
}
