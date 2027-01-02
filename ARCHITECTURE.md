# Clozt architecture

> **Status:** Wardrobe add/edit/tag, local photo capture/import, laundry availability, mobile JSON persistence, web in-memory persistence, Riverpod state, and ID-based `go_router` navigation are implemented. Weather, calendar, AI tagging, and outfit recommendations remain proposed.

## Flutter layers

- **App** (`lib/main.dart`, `lib/router.dart`) - initializes Riverpod and configures the application router.
- **UI** (`lib/screens/`, `lib/widgets/`) - route-level screens and reusable presentation components.
- **State** (`lib/state/`) - hand-declared `NotifierProvider` and `AsyncNotifierProvider` state with shared application logic.
- **Data** (`lib/data/`) - wardrobe repository interfaces plus mobile JSON and web in-memory implementations.
- **Models** (`lib/models/`) - immutable domain entities and request/response models.
- **Services** (`lib/services/`) - persistence, permissions, weather, calendar, recommendation, and backend clients.

Dependencies point strictly downward: App -> UI -> State -> Data -> Models, with Services available to the layers that need external I/O. UI must not access repositories directly, and services return typed results without owning presentation state. Keep wardrobe state and recommendation constraints explicit and testable.

## Where state lives

| State | Owner | Location |
| --- | --- | --- |
| Shared wardrobe list | `WardrobeNotifier` exposes the list through `wardrobeProvider` | `lib/state/` |
| Stored garments and deterministic IDs | `LocalWardrobeRepository` persists garment metadata in app-private storage on mobile; web uses in-memory storage | `lib/data/` |
| Theme mode | `AppThemeModeNotifier` owns the current light/dark mode | `lib/state/` |
| Local form state | `_AddGarmentScreenState` owns its name and color controllers, form key, category/warmth/formality dropdown values, `_photoPath`, `_isSaving`, and `_isPickingPhoto` | `lib/screens/add_garment_screen.dart` |

## Routes

| Route | Screen | Purpose |
| --- | --- | --- |
| `/` | `WardrobeScreen` | Displays, searches, and filters the user's wardrobe. |
| `/outfits` | `OutfitsScreen` | Shows the planned outfit, weather, and calendar interface. |
| `/history` | `HistoryScreen` | Shows recent, worn, favorite, and reserved outfit sections. |
| `/preferences` | `PreferencesScreen` | Shows manual style tags and the Smart Discovery preview. |
| `/add` | `AddGarmentScreen` | Adds a garment through the shared notifier. |
| `/garments/:id/edit` | `GarmentEditRoute` | Watches `wardrobeProvider`, renders `AddGarmentScreen(garment: garment)` for an existing garment, or `NotFoundScreen` if the ID is missing. |
| `/garments/:id` | `GarmentDetailScreen` | Displays a garment by ID and toggles its laundry status. |
| `/profile` | `ProfileScreen` | Displays account and wardrobe summary fields. |
| Unknown paths | `NotFoundScreen` | Handles unmatched routes and invalid garment IDs. |

## Implemented data flow

1. Mobile uses `LocalWardrobeRepository`, which reads and writes a JSON file in app-private storage. Web uses `InMemoryWardrobeRepository`; the platform-specific repository is selected through `createWardrobeRepository()`. `WardrobeNotifier.build()` loads the initial list through `wardrobeRepositoryProvider`, and `wardrobeProvider` exposes the async result as `AsyncNotifierProvider<WardrobeNotifier, List<Garment>>`.
2. On add or edit, the form validates and submits local values, tags, and an optional photo path.
3. Selected photos are copied into app-private storage; no photo is sent to a server by the current implementation.
4. The repository writes garment metadata and photo paths locally. New garments receive a deterministic ID not already in use.
5. On laundry toggle, `WardrobeNotifier` copies the garment with the reversed availability value and persists it locally.
6. Add, update, and laundry operations await the repository and publish new immutable list values with `AsyncData`; loading and failure states remain represented by `AsyncValue`, and unknown garment IDs are ignored without changing state.

## Planned target data flow

1. The user captures/selects a garment photo. Save it in app-private device storage; keep the local path/reference in the wardrobe model.
2. A resized copy of the photo is sent transiently once to the backend proxy for multimodal AI tagging (category, color, warmth, formality) and is discarded immediately without server storage; the user confirms or edits the suggested tags.
3. The weather service requests the forecast from Open-Meteo using a user-selected/coarse location; cache only what's needed for the near-term forecast.
4. The calendar service, only when enabled and authorized, inspects event titles locally on-device for dress-code keywords (e.g., wedding, presentation) and outputs only an abstract occasion tag (such as formal or casual) without transmitting raw event details.
5. A deterministic rules layer filters the wardrobe by availability, weather suitability, and occasion constraints.
6. The recommendation service sends a minimal structured payload to the Clozt backend proxy. The backend holds provider credentials and calls the multimodal/model provider; the client validates the response and maps garment IDs to local items.

**Privacy constraint:** Garment photos are stored permanently on-device only. A downscaled image may be sent transiently once through the backend proxy for initial AI attribute extraction and must never be persisted or logged server-side; daily outfit recommendations transmit text attributes only.

## Security boundaries

- Never embed AI-provider/API secrets in the Flutter app. Treat all client binaries and configuration as inspectable.
- The backend proxy authenticates/limits requests as appropriate, stores secrets server-side, validates payloads, and avoids logging sensitive wardrobe or calendar data.
- Use TLS, least privilege, secure platform storage for any required tokens, and app-private photo storage. Define deletion, retention, and backup behavior before release.
- Request camera, photo-library, location, and calendar permissions only at the relevant user action; support denial and manual alternatives.
- Minimize and document each field sent to Open-Meteo, the Clozt backend, and any model provider. Review vendor retention and training settings.

## Deterministic constraints

Apply deterministic eligibility rules before model ranking; an AI response must not override them:

- Exclude garments marked **in laundry** or otherwise unavailable.
- Exclude or warn on items outside their supported temperature/precipitation range, based on explicit garment attributes and forecast conditions.
- Treat user-selected or locally mapped calendar dress code/occasion (e.g., formal) as a hard constraint; keep keyword matching on event titles strictly on-device and never send raw calendar text to the backend.
- Preserve user-locked items during regeneration and reject model output that replaces or duplicates them.
- If essential forecast/context is missing, disclose the limitation and fall back to a safe manual flow rather than inventing conditions.

Thresholds, layering logic, and the division between hard filters and model ranking are product assumptions to validate with users and tests.
