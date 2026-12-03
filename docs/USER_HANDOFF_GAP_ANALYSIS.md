# User app handoff (2 Dec 2026) against what exists: gap analysis

Written 3 Dec 2026 by Claude from the handoff doc the user pasted ("BottlesUp User App Handoff": five phases, 20 user-app features, a business-side table, a backend table, store rules, 6 bugs, an acceptance checklist, 9 open questions). **Read-only: nothing was built, changed, applied or built as an app.** Checked against customer repo `master` `3f87705`, website `main` (95 migrations, newest `20261126100000`) and vendor `main` `77137ea`, with `git grep` on 3 Dec. The doc's clickable prototype was NOT available to me (only the text), so every look-and-behaviour statement below is the doc's words, not the prototype.

Legend: **HAVE** = built and in `master`/`main`. **PART** = something close exists, the handoff wants it different or finished. **NEW** = nothing exists. **OFF** = built but switched off in production (the 16 social switches are OFF since 15 Nov).

## 0. Four things the handoff does not know (they change the plan)

1. **The social side already exists, large, and is OFF.** The customer app has `lib/features/social/` (feed, posts, reels, stories, comments, follow and follow requests, people search, inbox and conversations, message requests, block list, report, privacy settings, notifications, reviews, saved posts), and the website has the matching 11 migrations, **applied to production on 15 Nov, all 16 switches OFF**. The handoff's phases 4 and 5 are therefore mostly "restyle, add the missing pieces, switch on", not "build". Its table names (`follows`, `blocks`, `reports`, `conversations`, `messages`, `posts`, `post_likes`, `post_comments`) are the existing `site_follows`-style tables (`site_profiles`, follows, blocks, `site_dm_*`, `site_posts`, `site_post_tags`, likes, comments, reports); **do not create a second set**.
2. **Apple rejected the app on 25 to 27 Nov (guideline 2.3.6).** Social Media = Yes forces User-Generated Content = Yes and Age Assurance = Yes. Switching on phases 4 and 5 therefore needs a real age check (a self-declared date of birth is not accepted), and the social launch should be submitted to review before the switches go on (hidden features risk guideline 2.3.1). The handoff's "confirm 19 or older at setup" is self-declared. The app's own gate is **18** (`profile_gate.dart`), the handoff says events are **19+**.
3. **Two profile tables.** The handoff builds on `profiles` (username, bio, city, avatar_url). The customer app's `edit_profile_screen.dart` still writes the old `profiles` table, while the social side uses `site_profiles` (handle, city, interests, private flag). The handoff's "unique username" and "interests" already exist on `site_profiles`. **Decision needed: which table is the profile** (recommendation: `site_profiles`, and `profiles` stays for the account row).
4. **Three local, unpushed redesign branches** (`design/phase1-foundation`, `design/phase2-booking`, `design/phase3-prototype-match`) restyle the same screens from the November `prototype-web` branch (dark only, light tokens built but not switched on, five-tab layout, a UI kit). The handoff's look (Figma launch screen, light and dark, loading placeholders, photo-first profile) overlaps them. **Decision needed: build the handoff on top of those branches (push and merge them first) or discard them and start from `master`.**

## 1. Phase 1: first impression and account

| Feature | State | What exists / what is missing |
|---|---|---|
| Launch screen (bottle shakes, cork, splash) | NEW | `splash_screen.dart` is the static `app_logo.svg` and a 3 s delay. Needs the Figma "Bottle and splash" artwork (bottle path and 13 splash pieces) and a Reduce Motion path. The user must supply the artwork; I have not seen it. |
| Light and dark mode | PART | `main.dart` uses only `AppTheme.darkTheme`; Settings says there are "no themes". Light theme exists only on the local design branches. Needs a `themeMode` setting stored on the phone and every hard-coded colour (about 160) moved to the theme. |
| Sign in with Apple and Google | HAVE | `SocialSignInButtons` is on both the login and the sign-up screen; the services exist. To check: the Apple and Google providers are turned on in Supabase Auth (the user's console steps). "Finish your profile" for new Apple/Google accounts: only `complete_profile_screen.dart` (date of birth) exists. |
| Name and @username at sign-up | NEW (screen) | The sign-up screen has no username. The rules exist on `site_profiles` (handle, unique); `social_setup_screen.dart` already has a username field with a check. Needs the field at sign-up, a "Finish your profile" screen, and a clear sentence for a taken or invalid name. |
| Six-step setup walkthrough | NEW | There is no onboarding folder. Photo, city and interests exist as one form (`social_setup_screen.dart`); notifications and privacy preferences exist in part (private account switch; in-app notification kinds) but there is **no push** (below). |
| Profile photo (crop, show everywhere) | PART | `edit_profile_screen.dart` uses `image_picker` and writes `avatar_url` on the old table. There is no `avatars` bucket (the buckets are `business-media`, `event-media`, `social-media`, and `social-media` is private with signed addresses). Needs a decision on where avatars live (a public `avatars` bucket as the handoff says, or the private one) and a square crop. `image_cropper` is not in `pubspec.yaml`. |
| "Bookings" tab renamed "My Night" | NEW (small) | Label `Bookings` at `main_navigation_screen.dart:193` and the heading in `bookings_tab.dart`. Note a "My Night" card already exists on the social home feed (`my_night_card.dart`, model `my_night.dart`): decide that it is the same thing before renaming. |

## 2. Phase 2: event page

| Feature | State | What exists / what is missing |
|---|---|---|
| Square photo carousel | PART | `site_events.gallery` exists and the app's event model reads `gallery`, `coverImageUrl` and `bannerImageUrl`; organizers cannot set the gallery (`save_org_event` does not accept it). The full-flyer-in-a-square with a blurred backdrop was merged 23 Nov (customer #5, item 7 of the developer list): check it matches the handoff before redoing it. |
| Ticket box first, pinned button, "You're going" | NEW (layout) | The event page puts "Tickets" below "Good to know". Only `payment_screen.dart` says "You are going!". |
| Your night itinerary | NEW | No `itinerary` anywhere (database, app or business app). |
| Good to know and House rules | NEW | The event page has a "Good to know" block fed by the free-text description; `facts` and `house_rules` do not exist. The literal `*` bug is content rendered as plain text. |
| Organizer card and profile | PART | The page shows "By {organizer} (verified)" as a line of text; `organizer_name` and `organizer_verified` exist on events. `site_organizations` has only a name and a kind: no handle, logo, bio or public profile. Open: reuse the existing social profile for an organizer (a "group" profile) or add the handoff's `public_organizer_profiles`. |
| Add to calendar, Directions | NEW | No calendar or maps code in the app. `url_launcher` is already a dependency (Directions); a calendar needs a package or an `.ics` file. |
| Loading placeholders | NEW | The event page shows a bare `CircularProgressIndicator`; no skeleton widgets. |

## 3. Phase 3: private venue reveal (the whole phase is NEW)

Nothing exists: no `is_private_location`, `location_reveal_at`, private address table, `my_event_location` function, scheduled job, or push. **The address is public today** on `site_events.address`. Needs one migration (the handoff's design is sound: private table, no direct read, a function that checks a paid ticket and the time), a business-app form (mark private, reveal time, address), the app's countdown and prompt, and **push**: there is no `firebase_messaging` or local notifications package in the app and no device-token table. Push needs the user's Firebase project and the Apple push capability (still an open decision). An existing event made private must have its public address cleared by the migration, and a test must prove no response contains the address before the reveal (the handoff's checklist).

## 4. Phase 4: people and messaging

| Feature | State | What exists / what is missing |
|---|---|---|
| Who's going (guest list for ticket holders) | NEW | No `event_guest_list`. Orders are not linked to accounts (`site_orders` has no user link; account policies match by verified e-mail). Needs the link (with a backfill), the function (paid ticket only; hides people who opted out and blocked pairs; never e-mail or phone), a per-event switch, and a "show me on guest lists" preference. |
| Social profiles, follow | HAVE (OFF) | `social_profile_screen.dart`, `people_list_screen.dart`, follow and follow requests, `site_profiles`, follows. The handoff's layout (full-width photo, Following / Followers / Posts, round message button) is a restyle; "Posts / Going / Past events" on your own profile needs past events from orders (`my_night.dart` is a start). |
| Messages | HAVE (OFF), PART | Inbox, conversation, new message, message requests, group info exist, with the `site_dm_*` tables. **No realtime** (no stream or channel in the app; Supabase Realtime is not enabled on messages); I did not check for a typing state. "Who can message me" is not a setting: the existing model is message requests for people you do not follow. |
| Block and report | HAVE (OFF) | Block list screen; reporting of posts, stories, comments, profiles, messages and reviews; a BottlesUp-staff queue (`safety_moderation` migration) and a CMS page (`src/cms/pages/Moderation.tsx`). **Missing: a process that acts within 24 hours** (people and an agreed rota, not code), and published terms that forbid abusive content (legal text is a client item). |
| Account deletion of social content | PART | `delete-account` already touches `site_profiles`; the handoff's acceptance line (posts, comments, likes, messages gone) needs a test that proves it. |

## 5. Phase 5: posts

| Feature | State | What exists / what is missing |
|---|---|---|
| Posts with photo, caption, event tag, delete | HAVE (OFF), bigger | `site_posts` (post, reel and story), caption up to **2200** (the handoff says 300), media in the private `social-media` bucket (images and video, signed addresses), tags to people, events and venues (`site_post_tags`), saved posts. Align the caption limit and trim the screen to the handoff, or keep the larger feature set (decision). |
| Likes and comments | HAVE (OFF) | Likes, comments with delete, counts. "Liked by …" and double-tap like: restyle. |

## 6. Business side (the handoff's table), all checked

| Item | State |
|---|---|
| Photo carousel (organizer adds up to 10 photos) | NEW: `save_org_event` allows title, description, venue, address, dates, category, capacity and cover image only. |
| Itinerary, Good to know and House rules | NEW (database, vendor form, CMS). |
| Private venue reveal | NEW. |
| Organizer profile (logo, bio, handle, verified) | NEW (`site_organizations` has name and kind). |
| Organizer follows and an inbox | NEW in the vendor app (it has staff chat only). |
| Guest list on or off per event | NEW. |
| Reports and blocks (CMS Moderation) | HAVE: the CMS page and the queue exist. |
| Tagged posts tab in the business app | NEW (event tags exist in the database, nothing reads them in the vendor app). |

The vendor app's organizer event form (`lib/features/organizer_events/`) saves private drafts that the BottlesUp team publishes; a new event field means a new migration, a vendor form change and a CMS change together.

## 7. Backend table of the handoff, item by item

Phase 1 unique username, interests, preferences: **have** (on `site_profiles`; the handoff's `profiles` is the old table). Avatars bucket: **new** or decide to use `social-media`. Phase 2 itinerary, facts, rules, gallery in `save_org_event`, organizer public view: **new**. `follows`: **have**. Phase 3: **all new** (plus push). Phase 4 order-to-account link and `event_guest_list`: **new**; `blocks`, `reports`: **have**; conversations and messages: **have, no realtime**. Phase 5: **have**. Push (Firebase, APNs, device tokens): **new**; the `site_outbox` pattern exists for e-mail and the in-app notification table exists.

## 8. The six bugs

Not re-checked here (they come from screen recordings of 1 Dec). Two match the code: the event page shows a bare spinner while loading, and the description's `*` is content shown as text. The Stripe return page at `bottlesup.to`, the table deposit shown as $0.00 (it must show what the booking charges), the Sunday/Saturday date and the stray full stop are content or return-URL problems. The blank white launch screen is the iOS launch storyboard. I would fix these first, as the doc says.

## 9. What I recommend, in this order (each phase on its own branch and PR; nothing applied, deployed or built until you say)

1. **Answer the four decisions in section 0** (profile table, redesign branches, age and the Apple review, push). They block everything after phase 1.
2. **Bugs first**, then **Phase 1** the parts that need no backend: rename to My Night, sign-up username and Finish-your-profile, the six-step walkthrough (reusing the social setup form), light and dark with a Settings choice. The launch screen waits for the artwork.
3. **Phase 2** as one change in three places: one migration (`itinerary`, `facts`, `house_rules`, `gallery` accepted by `save_org_event`, an organizer public view), the vendor organizer form, and the event page. The page layout (ticket box first, carousel, calendar, directions, placeholders) can start before the migration.
4. **Phase 3** after push is decided: it is the only phase where a mistake leaks private data, so it needs its own review and a network-log test.
5. **Phase 4** needs the order-to-account link and the guest-list function; the rest is restyling and switching on, gated on the age check, terms, a moderation rota and a store review.
6. **Phase 5** is a trim and a restyle of what exists.

## 10. The handoff's nine questions (my recommendations)

Guest list on every event or only where the organizer turns it on: **per event, default off** until phase 4 is reviewed (the handoff says default on). Guests see each other only when both hold a ticket: **yes**. Who moderates and how fast: **a named person and 24 hours; this is yours, not code**. Organizers message first: **reply only** at first. Posts public or followers/going: **followers and people going to the same events** until moderation is staffed. Reveal time relative or fixed: **both** (relative is the default, a fixed time is an override). Push in version 1: **yes for the reveal only** (it is the one that cannot be done without push). Light mode: **offer it, default System**. Real legal texts: **the client's, not mine**.
