import 'package:equatable/equatable.dart';

import '../services/services.dart';

/// Where the profile photo sits in its circle: the zoom, and the offset as
/// a fraction of the circle's width (from the crop screen).
class PhotoCrop extends Equatable {
  const PhotoCrop({this.zoom = 1, this.x = 0, this.y = 0});

  static const none = PhotoCrop();

  final double zoom;
  final double x;
  final double y;

  factory PhotoCrop.fromList(Object? value) {
    if (value is! List || value.length != 3) return none;
    final numbers = value.whereType<num>().map((n) => n.toDouble()).toList();
    if (numbers.length != 3) return none;
    return PhotoCrop(zoom: numbers[0], x: numbers[1], y: numbers[2]);
  }

  List<double> toList() => [zoom, x, y];

  @override
  List<Object?> get props => [zoom, x, y];
}

class ProfileSettings extends Equatable {
  const ProfileSettings({
    this.alertsEnabled = true,
    this.plus = false,
    this.photo,
    this.photoCrop = PhotoCrop.none,
  });

  final bool alertsEnabled;

  /// CampReady Plus. The upgrade is simulated; no payment is taken.
  final bool plus;

  /// Profile photo: a download URL or a base64 JPEG thumbnail.
  final String? photo;
  final PhotoCrop photoCrop;

  factory ProfileSettings.fromMap(Map<String, dynamic> map) => ProfileSettings(
    alertsEnabled: map['alertsEnabled'] as bool? ?? true,
    plus: map['plan'] == 'plus',
    photo: map['photo'] as String?,
    photoCrop: PhotoCrop.fromList(map['photoCrop']),
  );

  @override
  List<Object?> get props => [alertsEnabled, plus, photo, photoCrop];
}

class ProfileRepository {
  ProfileRepository(this._firestore);

  final FirestoreService _firestore;

  Future<ProfileSettings> load(String uid) async =>
      ProfileSettings.fromMap(await _firestore.userSettings(uid));

  Future<void> setAlerts(String uid, bool enabled) =>
      _firestore.updateUserSettings(uid, {'alertsEnabled': enabled});

  Future<void> setPlus(String uid, bool plus) =>
      _firestore.updateUserSettings(uid, {'plan': plus ? 'plus' : 'free'});

  Future<void> setPhoto(
    String uid,
    String? photo, [
    PhotoCrop crop = PhotoCrop.none,
  ]) => _firestore.updateUserSettings(uid, {
    'photo': photo,
    'photoCrop': crop.toList(),
  });
}
