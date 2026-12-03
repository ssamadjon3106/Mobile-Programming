# Ilm AI — build plan for 5 team members

**Course:** Mobile Programming (Citizenship midterm → final project)
**Team:** Samadjon 240474 · Zayniddin 240469 · Davron 240471 · Shaxzodbek 240433 · Abror 240432

Each person's build role continues the role they already took at the midterm,
so nobody is learning a new area from zero.

| Member | ID | Midterm role | Build role |
| ------ | -- | ------------ | ---------- |
| Samadjon | 240474 | Team and presentation lead | App shell, navigation, theme, Profile + Study plan screens, integration, submission |
| Zayniddin | 240469 | Data model | The six Dart classes, mock data, repository providers, Quiz screen |
| Davron | 240471 | Flutter plan | Riverpod architecture, shared widgets, AI chat screen |
| Shaxzodbek | 240433 | User flow and screens | Login + Discover screens |
| Abror | 240432 | Problem research | Group chat + Files screens |

---

## 0. What we are building, and what we are not

The midterm presents the design; a working app is not required there. This plan
builds **the app the midterm describes**: seven screens, six model classes,
Riverpod `AsyncValue` state, and **mock data held in memory**.

Backend API, real authentication, file storage and processing, real AI answers,
live chat, speech input and persistent progress are **final-project scope**.
Nobody blocks on them. Every screen reads from a provider; swapping the mock
source for a real API later is one file per area, which is exactly why the
repository layer exists.

> **Note on the existing repository.** There is a second, backend-connected
> Flutter client already written (real HTTP client, token refresh, live API).
> It is useful as a reference for the final project, but it does **not** match
> what this course asks for: it uses `ChangeNotifier` rather than Riverpod and
> calls a live server rather than mock data. For the graded work, follow this
> plan. Borrow from the other repo only where a piece fits unchanged — its
> colour and type tokens, for instance.

### Stack, fixed for everyone

- Flutter (stable), Dart 3, `flutter_riverpod`
- State: `ProviderScope`, `ConsumerWidget`, `AsyncValue` with loading / data /
  error / retry on every screen that loads something
- Navigation: `BottomNavigationBar` + `IndexedStack` for the five tabs;
  `Navigator.push` / `pop` passing an id for group, quiz and plan details
- No other packages without the lead's agreement. Every widget we use must be
  one a team member can explain.

---

## 1. Repository layout and ownership

```
lib/
  main.dart                  ProviderScope + MaterialApp          → Samadjon
  app/
    shell.dart               BottomNavigationBar + IndexedStack    → Samadjon
    theme.dart               colours, text styles, spacing         → Samadjon
  models/                    the six classes                       → Zayniddin
    user_profile.dart  study_group.dart  study_material.dart
    message.dart  quiz_question.dart  study_plan_day.dart
  data/
    mock_data.dart           seed lists for every model            → Zayniddin
    repositories.dart        repository classes + providers        → Zayniddin
  state/
    providers.dart           screen-level providers, AsyncValue    → Davron
  widgets/
    message_bubble.dart      shared chat bubble                    → Davron
    source_chip.dart         file + page citation chip             → Davron
    section_header.dart  empty_state.dart  error_retry.dart        → Davron
  screens/
    login_screen.dart                                              → Shaxzodbek
    discover_screen.dart                                           → Shaxzodbek
    group_chat_screen.dart                                         → Abror
    files_screen.dart                                              → Abror
    ai_chat_screen.dart                                            → Davron
    quiz_screen.dart                                               → Zayniddin
    study_plan_screen.dart                                         → Samadjon
    profile_screen.dart                                            → Samadjon
test/                        each member tests their own area
```

**Rule: you edit your own files.** If you need a change in someone else's file,
ask them in the group chat — do not edit it and do not copy their code into
yours. Two copies of `MessageBubble` is the failure mode that makes the demo
look inconsistent and wastes a day merging.

**Git.** Branch per task: `feat/<name>-<screen>`, e.g. `feat/abror-files`.
Pull request into `main`, Samadjon reviews and merges. Never push to `main`
directly. Small pull requests, one screen at a time.

---

## 2. Member 1 — Samadjon (240474): shell, theme, integration

You own the frame everyone else's screens sit inside, and the submission.

### Build

1. **`main.dart`** — `ProviderScope` wrapping `MaterialApp`, theme applied,
   `debugShowCheckedModeBanner: false`, Login as the first screen.
2. **`app/shell.dart`** — `BottomNavigationBar` with five destinations
   (Discover, Groups, AI chat, Files, Profile) over an `IndexedStack`, so
   switching tabs keeps each screen's scroll position and local state. Be ready
   to explain why `IndexedStack` and not a plain `switch` on the index: the
   `switch` rebuilds and loses state.
3. **`app/theme.dart`** — one `ThemeData`: the navy header, blue action colour,
   light-blue surfaces and the type scale used in the mockups. Everyone pulls
   colours and text styles from here. **No colour literals in a screen file.**
4. **Study plan screen** — progress bar, `ListView.builder` of days with
   `ValueKey(dayNumber)`, each day a `ListTile` with title, task and a
   completion tick; tapping a day marks it done through the provider. Be ready
   to explain `ValueKey`: without it Flutter can reuse the wrong row's state
   when the list changes.
5. **Profile screen** — `CircleAvatar` with the `initial` getter, name, email,
   language, Telegram-linked row, `Divider`s between sections.

### Lead duties

6. **Integration branch.** Merge every pull request, keep `main` always
   runnable. If `main` is broken, nothing else matters that day.
7. **Weekly 20-minute sync.** Each person: what merged, what is next, what is
   blocked. Blocked items go to you.
8. **Submission.** Final PDF and slides, the demo recording, and the
   AI-use disclosure the course requires. Confirm the deadline for the final
   submission with the instructor the same way the midterm was confirmed.
9. **Quality gate before any merge:** `flutter analyze` with no issues,
   `flutter test` green, and the screen checked on a real phone, not only in
   the simulator.

---

## 3. Member 2 — Zayniddin (240469): data model, mock data, Quiz

You already designed the model at the midterm. Now make it real — and do it in
**week 1**, because every other screen imports your classes.

### Build

1. **The six classes**, exactly the fields presented at the midterm:

   ```dart
   class UserProfile {
     final String id, name, email, language;   // language: uz | ru | en
     final bool telegramLinked;
     String get initial => name.isEmpty ? '?' : name[0].toUpperCase();
   }
   class StudyGroup   { String id, name, topic; int memberCount, fileCount; bool isJoined; }
   class StudyMaterial{ String id, title, fileType, topic; int pageCount; bool isReady; }
   class Message {
     String id, text, time; bool isMine, isAi;
     String? authorName, attachmentName, replyToAuthor, replyToText, sourceTitle;
     int? sourcePage;
     bool get hasCitation  => sourceTitle != null && sourcePage != null;
     bool get hasAttachment=> attachmentName != null;
     bool get isReply      => replyToAuthor != null;
     bool get mentionsAi   => text.toLowerCase().contains('#ilmai');
   }
   class QuizQuestion { String id, prompt; List<String> options; int correctIndex;
                        String explanation, topic, sourceTitle; int sourcePage; }
   class StudyPlanDay { String id; int dayNumber; String title, task; bool isDone; }
   ```

   Make every field `final`, add `const` constructors with `required` named
   parameters, and a `copyWith` on the three that change at runtime
   (`StudyGroup.isJoined`, `StudyPlanDay.isDone`, `StudyMaterial.isReady`).
   Immutable objects plus `copyWith` is what lets Riverpod notice a change.

2. **`mock_data.dart`** — realistic seed data matching the mockups: 4 groups
   (Biology, Programming, English, Mathematics), 3 files with one still
   `Processing`, a Biology group conversation that includes an `#ilmai`
   question and its cited answer, 8 quiz questions on Research Methods with
   explanations and sources, a 7-day plan with the first three days done.
   Good mock data is what makes the demo convincing — treat it as real work.

3. **`repositories.dart`** — one repository per area, each returning a
   `Future` with a small artificial delay so the loading state is visible and
   testable:

   ```dart
   class GroupRepository    { Future<List<StudyGroup>> fetchGroups(); Future<void> join(String id); }
   class MaterialRepository { Future<List<StudyMaterial>> fetchMaterials(); }
   class MessageRepository  { Future<List<Message>> fetchMessages(String groupId); Future<Message> send(...); }
   class QuizRepository     { Future<List<QuizQuestion>> fetchQuestions(String topic); }
   class PlanRepository     { Future<List<StudyPlanDay>> fetchDays(); Future<void> setDone(int day, bool v); }
   class ProfileRepository  { Future<UserProfile> fetchProfile(); }
   ```

   Expose each as a `Provider`. This is the seam the final project replaces
   with real HTTP calls: **no screen may touch `mock_data.dart` directly.**

4. **Quiz screen** — progress bar (`3 / 8 questions`), prompt, four options as
   `InkWell` rows, a Check answer button, then the explanation with the source
   title and page. Selected option is local state; the question list comes from
   a provider. Lock the options after checking, and show the correct one when
   the answer was wrong.

### Tests you own
`test/models_test.dart` — every getter (`initial`, `hasCitation`,
`mentionsAi`, `isReply`), `copyWith` leaving other fields untouched, and
quiz scoring (`correctIndex` matching).

---

## 4. Member 3 — Davron (240471): Riverpod architecture, shared widgets, AI chat

You presented the Flutter plan, so you own the state pattern the other four
follow. Land it in **week 1** with one screen as the worked example.

### Build

1. **`state/providers.dart`** — the providers every screen watches:
   `groupListProvider`, `messageListProvider(groupId)` (family),
   `aiChatProvider`, `materialListProvider`, `quizProvider(topic)`,
   `planProvider`, `profileProvider`. Use `AsyncNotifierProvider` where the
   screen also *changes* data (join a group, send a message, tick a day), and a
   plain `FutureProvider` where it only reads.

2. **The one state pattern everyone copies.** Document it in the file header
   and in the group chat:

   ```dart
   ref.watch(groupListProvider).when(
     loading: () => const Center(child: CircularProgressIndicator()),
     error: (e, _) => ErrorRetry(onRetry: () => ref.invalidate(groupListProvider)),
     data: (groups) => ListView.builder(...),
   );
   ```

   Be ready to explain in the defence: `AsyncValue` is one object that is
   always in exactly one of three states, so a screen cannot show a spinner and
   stale data at the same time, and nobody has to hand-write
   `isLoading` / `error` booleans that drift out of sync.

3. **Shared widgets** — these must look identical everywhere, so only you
   write them:
   - `MessageBubble` — mine vs theirs alignment and colour, optional author
     name, optional quoted reply block, optional attachment row, optional
     citation chip, timestamp.
   - `SourceChip` — `Research notes.pdf · page 12`, the blue evidence chip.
     This is the product's core claim made visible; make it precise.
   - `SectionHeader`, `EmptyState`, `ErrorRetry` — so no screen invents its own.

4. **AI chat screen** — the flagship screen in the demo:
   - source bar at the top (`1 source selected`)
   - reversed `ListView.builder` of messages
   - the AI answer carrying a `SourceChip`
   - input row with attach, text field, mic icon and send
   - a visible pending state while the mock answer is being produced, then the
     answer replacing it. Use a 1–2 second delay in the repository so the
     loading state is real rather than theatre.

### Tests you own
`test/providers_test.dart` — a provider moving loading → data, the error path
producing `AsyncError`, and `ref.invalidate` re-fetching. Use
`ProviderContainer` with an overridden repository.

---

## 5. Member 4 — Shaxzodbek (240433): Login and Discover

You own the first thirty seconds of the app — the part the instructor sees
first.

### Build

1. **Login screen**
   - `Scaffold` → `SingleChildScrollView` → `Form` with a `GlobalKey<FormState>`
   - `TextFormField` for email and password, `obscureText` on the password
   - validators: email must contain `@` and a dot; password at least 8
     characters. Validation happens **before** any request, and the error shows
     under the field.
   - `Continue with Google` as an `OutlinedButton.icon` (final-project
     feature — wire it to a snackbar saying it arrives with the backend; do not
     pretend it works)
   - `ElevatedButton` submit, `TextButton` for "No account? Create one"
   - the navy header block with the logo mark, as in the mockup
   - Be ready to explain `Form` + `GlobalKey<FormState>` + `validator`, and why
     the password field is not stored in a provider.

2. **Discover screen**
   - search `TextField` filtering the list **locally** (local state, not a
     provider — say why in the defence: it is screen-local UI state that no
     other screen needs)
   - horizontal `FilterChip` row: All, Biology, Programming
   - `ListView.builder` → `ListTile` with `CircleAvatar` initial, group name,
     `12 members · 4 files`, and a `Join` `TextButton` on the right
   - joining updates the provider and the row turns to `Joined`; the group then
     appears under the Groups tab
   - empty state when a search matches nothing — use Davron's `EmptyState`,
     never a blank screen

### Tests you own
`test/login_validation_test.dart` — invalid email blocked, short password
blocked, valid input accepted. A widget test for Discover: typing in the
search box filters the visible rows.

---

## 6. Member 5 — Abror (240432): Group chat and Files

You researched the two problems these screens answer — questions getting lost
in chat, and files being scattered. Build the answers.

### Build

1. **Group chat screen**
   - `AppBar` with back button, group name and topic underneath
   - reversed `ListView.builder` of `MessageBubble` (Davron's widget — use it,
     do not write your own)
   - date separator (`Today`), author names on other people's messages
   - a message with an attachment chip (`Cells.pdf`)
   - a reply message showing the quoted original above the text
   - an `#ilmai` question followed by the AI answer visible to the whole group —
     this is the feature that distinguishes the product; make sure it reads
     clearly in the demo
   - input row with `+`, `TextField` hinted `Message · #ilmai`, and a send
     `IconButton`; sending appends through the provider and the list scrolls

2. **Files screen**
   - `FilterChip` row with counts (`All · 3`, `Research · 1`, `Biology · 2`)
   - `ListView.builder` → `ListTile` with a file-type badge (PDF / TXT), title,
     `Research · 12 pages` or `Shared in Biology`, and a status on the right:
     `Ready` in green, `Processing` in grey
   - an Upload file action: mock picker → the file appears as `Processing` and
     flips to `Ready` after a few seconds. That transition demonstrates the
     real pipeline without a backend.
   - Be ready to explain why `ListView.builder` rather than `ListView` with a
     `children:` list — builder only builds the rows on screen.

### Tests you own
`test/files_filter_test.dart` — chip filtering returns the right subset and the
counts match. `test/message_test.dart` — `mentionsAi` detects `#ilmai`,
`hasCitation` is true only when both title and page are present.

---

## 7. Schedule

| Week | Samadjon | Zayniddin | Davron | Shaxzodbek | Abror |
| ---- | -------- | --------- | ------ | ---------- | ----- |
| 1 | Repo, `main.dart`, theme, shell skeleton | **Six classes + mock data** | **Provider pattern + shared widgets** | Login screen | Group chat layout |
| 2 | Study plan screen | Repositories + providers | AI chat screen | Discover + filtering | Files screen + upload mock |
| 3 | Profile screen, integration pass | Quiz screen | Pending/error states polish | Join flow into Groups tab | `#ilmai` thread flow |
| 4 | Demo recording, slides, report | Model tests | Provider tests | Validation tests | Filter tests |

Week 1 has the project's only hard dependency: **Zayniddin's classes and
Davron's provider pattern gate everyone else.** Both land by the end of week 1,
even if they are rough — the other three cannot start against nothing.

Until the models exist, the other three build their screens against a local
`const` list with the same field names, and delete it the day the real classes
merge.

---

## 8. Definition of done (every screen)

- [ ] Loading, data, error and empty states all implemented — no screen that
      can only show the happy path
- [ ] All colours and text styles come from `theme.dart`
- [ ] All data comes from a provider, never from `mock_data.dart` directly
- [ ] `flutter analyze` reports nothing
- [ ] At least one test for the screen's logic
- [ ] Runs on a real Android phone and in the iOS simulator; no overflow
      warnings, works on a small screen
- [ ] The owner can explain, without notes, every widget on it and why it is
      that widget rather than an alternative

The last line is the one the course actually grades. Each member must be able
to defend their own screens: **the team member explains the code, not the tool
that helped write it.** Keep the AI-use disclosure accurate in the final
report, as it was in the midterm draft.

## 9. Final-project backlog (after this app runs)

Real backend API, authentication with real tokens, file storage and text
extraction, real AI answers with retrieval, live chat, speech input, persistent
progress, Telegram linking. The backend-connected Flutter client mentioned at
the top already covers a large part of this and is the natural starting point
for that phase — but only once the graded midterm app is finished and
defensible.
