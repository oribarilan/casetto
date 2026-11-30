# Design

## Context

`FeedService.unsubscribe` calls `Library.removeSubscription`, which deletes the subscription and moves the show's Inbox episodes to the archive with the reason "unsubscribed". The Queue is untouched. `Library.removeFromQueue` moves one queued episode to the archive. The show page (`ShowView.unfollow()`) and the Shows tile (`ShowsView.unfollow(_:)`, from 0.9) each have their own `confirmationDialog` with the same text. `player.episode` is the episode in Now Playing. Download sync keeps only the top Queue episodes downloaded and deletes other files, so removed episodes lose their files with no new code.

## Goals / Non-Goals

**Goals:**
- One place for the question's wording and buttons, used by the show page and the Shows tile.
- One library call that unfollows and removes, so a crash can't leave the show half cleared.

**Non-Goals:**
- A question on rule cards or in Find Shows.

## Decisions

- **`Library.removeSubscription(_:removingQueuedExcept:)`.** A new optional parameter. When it is given, the call also moves every queued episode of the show to the archive with the reason "unsubscribed", except the given key (the playing episode, or nil when nothing plays). It runs in the same save as the subscription delete. `FeedService.unsubscribe` passes it through. Alternative: call `removeFromQueue` once per episode from the screen. Rejected: many saves and many reloads, and a partial result if one fails.
- **The count is read when the listener taps.** `Library.queuedKeys(of: showKey)` returns the show's keys in the playable Queue. The screen leaves out `player.episode` and stores the count before it opens the question. The library call is fast, so the question opens with no visible wait. Alternative: keep the count loaded on the page. Rejected: the Shows tab would load counts for every tile.
- **A `unfollowQuestion` view modifier** (`Casterr/Screens/UnfollowQuestion.swift`) takes the binding, the count, and the two actions. It builds the text and the buttons, with "is" and "episodes" for one, so the show page and the tile can't drift. Both buttons use `role: .destructive`.
- **The save names `.following`**, which holds `.episodes`, so the Queue reloads.

## Risks / Trade-offs

- [The episode that plays changes between the tap and the confirm] → The playing key is read again at confirm and passed to the library, so the episode that plays then is kept. The count in the text may be off by one in that case, which is acceptable.
- [The Queue screen is open in another tab when episodes leave] → It reloads on `.episodes`, as with any removal.
