# Contributions

Group 2 · CSEN 268 Fall 2026 · Repository: https://github.com/Alex-Shirazi1/CampReady

We split the work evenly: the idea, the design, the coding, the debugging, the testing, the slides and the presentation. Alexander built the app's foundation (the coded UI for all 100 designed screens, the navigation and the first Firebase integration), then the CI pipeline and the final round of features and fixes. Atishay built the final-project layer on top of the foundation: BLoC architecture, sensors, the push backend, the mobile platforms and the automated tests. We debugged and tested together, so the git history shows who pushed a change more than who worked on it.

## By area

| Area | Alexander Shirazi (`Alex-Shirazi1`) | Atishay Jain (`Atishay8192261`) |
| --- | --- | --- |
| Idea and design | App idea, one-pager and Figma screens (shared) | App idea, one-pager and Figma screens (shared) |
| Coded UI | Built all 100 Figma screens in Flutter with named routes and working navigation; final UI pass: consistent photo cards, animated tab bar, iPhone-style swipe back, home heading | Animated splash, app icon, launch screens, clearer errors and copy |
| Firebase and push | Firebase Auth, Firestore data model and security rules, first FCM web push and service worker | Android and iOS Firebase config, emulator setup, Cloud Functions for user-specific push |
| Trips and sharing | Trip history and removal, trip sharing between accounts and the matching Firestore rules; price breakdown with tax and service fee, Plus fee waiver, invite alerts that clear once answered | Real date picker and booking flow, invite accept and decline, owner view of responses, revoke |
| Architecture | Repository layout and screen structure the final app builds on; Back goes to the parent screen, pages never open twice | BLoC and Cubits with RepositoryProvider, GoRouter paths, deep links and the auth gate |
| Sensors and live data | OpenStreetMap map with your live location, circular crop for the camera photo, more campsites, forecast for trip days past the 16-day window | GPS distance sort with permission fallbacks, camera profile photo, Open-Meteo forecast |
| Testing | CI pipeline that runs all 246 tests on every push, a Playwright web UI test, widget tests for the new features, and device testing on an iPhone, the iOS Simulator and the Android emulator | 238 automated tests, an on-device integration test, the live two-account test, and end-to-end push tests |
| Deployment | Repository owner, pull request reviews and merges, Blaze plan and Cloud Functions deploy | Firebase Hosting deploys of the web app |
| Presentation | Slides and speaker notes, App Store and README screenshots; presented half of the Dec 1 talk | Presentation outline and demo flow (`docs/PRESENTATION.md`), store listing and screenshots; presented half of the Dec 1 talk |

## From git

- **Alexander:** 21 commits (Oct 30–Dec 1), about 33,000 lines added and 1,000 removed: the original screens, navigation and Firebase integration, then the CI pipeline and the final features and fixes.
- **Atishay:** 68 commits (Nov 1–12), about 18,000 lines added and 29,000 removed: the codebase reworked for the final project.

### Main commits by area

Grouped the same way as the table above.

| Area | Alexander Shirazi | Atishay Jain |
| --- | --- | --- |
| Coded UI | Build CampReady screens and working navigation · Real photos and pull refresh · Fees map photos and navigation · Same cards and map location · Explore heading on home | Add CampReady app icon · Match launch screen colors · Clearer sign-in errors · Fix copy and web location retry |
| Firebase and push | Add Firebase Auth, Firestore, and messaging · Fix Firebase create, sharing, and notifications · Fix push, trip rules, and notifications · Remove stale push devices | Add Android Firebase config · Add iOS Firebase config · Pin iOS packages · Emulator host for Android tests · Use platform config in emulators · Add push cloud functions · Open trip from web push · Skip iOS push without APNs · Send pushes by FID · Register device for push · Enable FID push registration · Match push to its notice · Open tapped push once · Auto-hide push banner |
| Trips and sharing | Fix trip history and removal state handling · Add campsites and fix dates · Fix notification behavior | Open shared trip for invite links · Refresh lists on tab change · Fix night count · Hide alerts before invite |
| Architecture | iPhone style swipe back · Never open pages twice | Add bloc packages · Add campsite and stay models · Add repositories · Add cubits and blocs · Move screens to blocs · Fix web deep links · Send demo links to splash |
| Sensors and live data | Real map and photo crop · No duplicate map listing | Add photo repository · Add profile photo camera · Add platform permissions · Fix Android location fallback · Recheck location before settings · Add weather repository · Rain-aware forecast headline |
| Testing | Add CI build and tests · Add web UI test · Fix CI emulator test | Add bloc tests · Add repository tests · Update tests for blocs · Add route render tests · Add integration test |
| Docs and screenshots | Fix test count in docs · Update README screenshots | Add screenshot generator · Refresh screenshots · Add store screenshots · README and docs |
