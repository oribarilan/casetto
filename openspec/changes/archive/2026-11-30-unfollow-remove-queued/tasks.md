## 1. Library

- [x] 1.1 Add `removingQueuedExcept:` to `Library.removeSubscription` and `FeedService.unsubscribe`, and add `Library.queuedKeys(of:)`. Verify: core tests for "Unsubscribe and remove queued episodes", "Playing episode stays" and "Bookmarks stay" pass, and the existing unsubscribe tests still pass.

## 2. The question

- [x] 2.1 Add the `unfollowQuestion` modifier and use it on the show page and the Shows tile. Read the count on tap, leaving out `player.episode`. Verify: in the simulator, a show with queued episodes gets the two buttons, a show without gets today's question, and both buttons do what they say.
- [x] 2.2 Add UI tests for "Unfollow question with queued episodes", "Unfollow and remove from the show page" and "Remove queued episodes from a tile", and update the tile test for the new question. Verify: they pass.

## 3. Words and release

- [x] 3.1 Change the unsubscribe line in `podcast_app_concept.md`, remove "Clear a show when unfollowing" from `BACKLOG.md`, set `MARKETING_VERSION` to 0.10, and add a `## 0.10` CHANGELOG section. Verify: testWhatsNew passes.
- [x] 3.2 Run the lint, the core tests and the UI tests. Verify: the lint shows no findings and all tests pass, apart from the known cold-start flakes.

## Workflow follow-up

- Archive `long-press-menus` before this change, because this change modifies its Shows tile requirement.
- Commit as version 0.10 only when the listener says to.
- Archive after the listener approves, then run `openspec validate --specs --strict`.
