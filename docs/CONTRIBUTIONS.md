# Contributions

Group 2 · CSEN 268 Fall 2026 · Repository: https://github.com/Alex-Shirazi1/CampReady

We split the work evenly: the idea, the design, the coding, the debugging, the testing, the slides and the presentation. Alexander built the app's foundation (the coded UI for all 100 designed screens, the navigation and the first Firebase integration), then the CI pipeline and the final round of features and fixes. Atishay built the final-project layer on top of the foundation: BLoC architecture, sensors, the push backend, the mobile platforms and the automated tests. We debugged and tested together, so the git history shows who pushed a change more than who worked on it.

## By area

| Area | Alexander Shirazi (`Alex-Shirazi1`) | Atishay Jain (`Atishay8192261`) |
| --- | --- | --- |
| Idea and design | App idea, one-pager and Figma screens (shared) | App idea, one-pager and Figma screens (shared) |
| Coded UI | Built all 100 Figma screens in Flutter with named routes and working navigation; final UI pass: consistent photo cards, animated tab bar, iPhone-style swipe back, home heading | Animated splash, app icon, launch screens, clearer errors and copy |
| Firebase | Firebase Auth, Firestore data model and security rules, first FCM web push and service worker | Android and iOS Firebase config, emulator setup, Cloud Functions for user-specific push |
| Trips and sharing | Trip history and removal, trip sharing between accounts and the matching Firestore rules; price breakdown with tax and service fee, Plus fee waiver, invite alerts that clear once answered | Real date picker and booking flow, invite accept and decline, owner view of responses, revoke |
| Architecture | Repository layout and screen structure the final app builds on; Back goes to the parent screen, pages never open twice | BLoC and Cubits with RepositoryProvider, GoRouter paths, deep links and the auth gate |
| Sensors and live data | OpenStreetMap map with your live location, circular crop for the camera photo, more campsites, forecast for trip days past the 16-day window | GPS distance sort with permission fallbacks, camera profile photo, Open-Meteo forecast |
| Testing | CI pipeline that runs all 246 tests on every push, a Playwright web UI test, widget tests for the new features, and device testing on an iPhone, the iOS Simulator and the Android emulator | 238 automated tests, an on-device integration test, the live two-account test, and end-to-end push tests |
| Deployment | Repository owner, pull request reviews and merges, Blaze plan and Cloud Functions deploy | Firebase Hosting deploys of the web app |
| Presentation | Slides and speaker notes, App Store and README screenshots; presented half of the Dec 1 talk | Presentation outline and demo flow (`docs/PRESENTATION.md`), store listing and screenshots; presented half of the Dec 1 talk |

## From git

- **Alexander:** 21 commits (Oct 30–Dec 1). The first 5 added most of the original codebase: about 29,000 lines across the screens, navigation and Firebase integration. The other 16 (Nov 30–Dec 1) added the CI pipeline and the final features and fixes: about 2,900 lines.
- **Atishay:** 68 commits (Nov 1–12). They reworked that codebase for the final project: about 18,000 lines added and 28,000 removed.

### Alexander's commits

| Date | Commit |
| --- | --- |
| 2026-10-30 | Build CampReady screens and working navigation |
| 2026-11-01 | Fix trip history and removal state handling |
| 2026-11-05 | Add Firebase Auth, Firestore, and messaging |
| 2026-11-08 | Fix Firebase create, sharing, and notifications |
| 2026-11-08 | Fix push, trip rules, and notifications |
| 2026-11-30 | Add CI build and tests |
| 2026-11-30 | Remove stale push devices |
| 2026-11-30 | Fix test count in docs |
| 2026-11-30 | Add web UI test |
| 2026-11-30 | Fix CI emulator test |
| 2026-12-01 | Add campsites and fix dates |
| 2026-12-01 | Real photos and pull refresh |
| 2026-12-01 | Fees map photos and navigation |
| 2026-12-01 | Real map and photo crop |
| 2026-12-01 | Same cards and map location |
| 2026-12-01 | iPhone style swipe back |
| 2026-12-01 | Never open pages twice |
| 2026-12-01 | No duplicate map listing |
| 2026-12-01 | Explore heading on home |
| 2026-12-01 | Update README screenshots |
| 2026-12-01 | Fix notification behavior |

### Atishay's commits, by area

| Area | Commits |
| --- | --- |
| State management | Add bloc packages, Add campsite and stay models, Add repositories, Add cubits and blocs, Move screens to blocs |
| Routing | Fix web deep links, Send demo links to splash, Open shared trip for invite links, Add route render tests |
| Sensors | Add photo repository, Add profile photo camera, Add platform permissions, Fix Android location fallback, Recheck location before settings |
| Messaging backend | Add push cloud functions, Open trip from web push, Skip iOS push without APNs, Send pushes by FID, Register device for push, Enable FID push registration, Match push to its notice, Open tapped push once, Auto-hide push banner |
| Data and sync | Add weather repository, Rain-aware forecast headline, Refresh lists on tab change, Fix night count, Hide alerts before invite |
| Platforms | Add Android Firebase config, Add iOS Firebase config, Pin iOS packages, Emulator host for Android tests, Use platform config in emulators |
| Look and feel | Add CampReady app icon, Match launch screen colors, Clearer sign-in errors, Fix copy and web location retry |
| Testing | Add bloc tests, Add repository tests, Update tests for blocs, Add route render tests, Add integration test |
| Deliverables | Add screenshot generator, Refresh screenshots, Add store screenshots, README and docs |
