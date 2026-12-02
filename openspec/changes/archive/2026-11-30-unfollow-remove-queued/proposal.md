# Proposal

## Why

When the listener unfollows a show, its episodes stay in the Queue, and the listener has to remove them one at a time. The listener asked for a way to clear a show when they unfollow it (backlog item "Clear a show when unfollowing", added 2026-11-26). The findings are in `docs/backlog/unfollow-clear.md`. The listener chose flow (b) from those findings: a second button in the Unfollow question.

This is a backlog item, not a numbered roadmap milestone.

## What Changes

- **The Unfollow question offers a second button when the show has queued episodes.** It says "3 of its episodes are in your Queue." and offers Unfollow, or "Unfollow and Remove", which also takes them out of the Queue. With no queued episodes, the question stays as it is today.
- **The question is the same on the show page and on a Shows tile.**
- **The episode that is playing is not counted and keeps playing.** It stays in the Queue until it ends, as any played episode does.
- Bookmarks, listening progress and the Inbox behavior don't change. Downloads of the removed episodes go the usual way, because only the top of the Queue stays downloaded.
- **Conflict with the concept:** `podcast_app_concept.md` says "Anything you queued stays". The listener decided to change this on 2026-11-28. The line changes to say that queued episodes stay unless the listener chooses to remove them.
- Version 0.10.

## Out of scope

- Unfollow from an Inbox rule card and from Find Shows. They unfollow without a question today and keep doing so.
- Removing the show's bookmarks, progress or played history.
- An Undo.
- The freeze reported around an unfollow on 2026-11-26. The bug report change (`bug-report`) adds the freeze reports that can explain it.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `subscriptions`: Unsubscribe can also remove the show's queued episodes, and the Shows tile's Unfollow question changes with the show page's.
- `show-page`: the Unfollow question names the queued episodes and offers the second button.

## Impact

- `CasterrCore/Sources/CasterrCore/Storage/Library+Subscriptions.swift` and `Feeds/FeedService.swift`: unsubscribe with an option to remove the show's queued episodes, keeping one episode.
- `Casterr/Screens/ShowView.swift` and `Casterr/Screens/ShowsView.swift`: the question, from one shared view modifier.
- `podcast_app_concept.md`: the unsubscribe line.
- `BACKLOG.md`: remove "Clear a show when unfollowing".
- Tests in `CasterrCore/Tests` and `CasterrUITests/`.
- `CHANGELOG.md` and `project.yml`: version 0.10.

The Shows tile requirement comes from the change `long-press-menus`. Archive that change before this one, so this change's delta finds the requirement in `openspec/specs/subscriptions/spec.md`.
