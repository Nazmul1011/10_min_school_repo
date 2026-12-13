# Notice Board

A one-screen notice board for students, built with Flutter. Unread notices stand out. Tapping one opens it in place and marks it read straight away. If the save fails, the notice goes back to unread and you can retry.

It works in English and Bangla, in light and dark mode. All data is fictional.

## Run it

You need Flutter 3.41 or newer. iOS builds need iOS 15 or later.

```bash
flutter pub get
flutter run
```

The generated code is included. If you change a provider or a model, run `dart run build_runner build`.

To run the tests: `flutter test`

## See each state

The button at the top right opens Settings, which has the debug switches.

| State | How to see it |
|---|---|
| Loading | Start the app. The mock API takes 5 seconds to answer. |
| Error | Turn off the internet and restart the app. Reconnect and tap Retry. |
| Failed save | Turn on "Fail the next save", then open an unread notice. |
| Empty | Comment out the line under `EMPTY STATE` in `mock_notice_adapter.dart`, then hot restart. |
| All caught up | Tap "Mark all read", then choose the Unread filter. |

## Structure

```
lib/
  core/                 theme, router, storage, debug switch
  features/
    notices/
      data/             mock API, JSON models, repository
      domain/           notice model, repository interface
      presentation/     state, screen, widgets
    settings/
  bootstrap.dart        connects the layers
```

Screens never import the data layer. They use the repository interface, and `bootstrap.dart` supplies the real one.

## Key decisions

- **The mock sits inside Dio.** The app makes normal requests and an adapter answers them, so most of the code won't change when there is a real server.
- **Saves run one at a time.** The screen updates first and the saves follow in order. An old failure can't undo something you did later.
- **An open notice stays in the Unread list until you close it.** Otherwise it would disappear while you were reading it.
- **Unread doesn't rely on colour.** It also has a "New" label and a bold title.
- **Times are compared with the server's clock.** The sample data has times without dates, so each one is read as the latest time that isn't in the future.
- **Text uses a darker shade of the suggested cyan.** The original is hard to read at small sizes on white.

The mock API also has one extra call, `POST /notices/{id}/unread`, which swiping needs.

## What I left out

- Paging and search, since there are only 12 notices.
- An offline copy of the notices. Only the read state is saved on the phone.
- A server call for the Unread filter. The mock API supports it, but filtering on the phone is instant.

## With more time

- Save notices for offline reading.
- Queue failed saves and send them when the connection returns.
- Open a notice from a push notification.
- Test with TalkBack and VoiceOver on real phones.

## AI usage

I built this with Claude Code. It wrote most of the code and tests from my brief, and I directed and reviewed the work. Every prompt is listed in order in [docs/AI_PROMPTS.md](docs/AI_PROMPTS.md).
