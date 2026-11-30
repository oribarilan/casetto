# Proposal

## Why

Listeners expect a long press on an iOS list item to show its actions, as in Mail, Photos and other podcast apps. In Casterr a long press does nothing on most items, and a tile on the Shows tab has no actions at all besides opening the show. This came from the listener's backlog (long press actions, added 2026-11-26). The findings are in `docs/backlog/long-press.md`.

This is a backlog item, not a numbered roadmap milestone.

## What Changes

- **A long press on an episode row opens a menu** in the Inbox (rows and the card), on show pages, and in the Queue. The menu lists Play (or Pause when that episode is playing) first, then the same actions as the row's tap line in the same order, with Remove last in red. The row itself lifts as the preview.
- **The Queue gets the menu only if dragging to reorder still works.** Dragging is the Queue's long press today and has priority. If the menu stops a drag, the Queue keeps no menu.
- **A long press on a Shows tile opens a menu** with Star (or Unstar), Share Show, and Unfollow last in red. Unfollow asks the same question as the show page before it unfollows.
- **Nothing moves into the menu only.** The tap line, the swipes, the card's sideways drag and the show page keep every action they have today.
- Version 0.9.

## Out of scope

- Menus on Bookmarks, Now Playing, the mini player, rule cards, and the tiles in Find Shows.
- A custom preview, for example the episode's description or the show page.
- Changes to the tap line, the swipes or the actions themselves.
- Changing what unfollowing does (that is the separate backlog item "Clear a show when unfollowing").

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `episode-rows`: a new requirement for the long-press menu on episode rows.
- `subscriptions`: a new requirement for the long-press menu on Shows tiles.

## Impact

- `Casterr/Screens/EpisodeRow.swift`: the menu on the row header, built from Play and the row's `actions`.
- `Casterr/Screens/QueueView.swift`: the menu turned on only if a drag still works.
- `Casterr/Screens/ShowsView.swift`: the menu on each tile, with the Unfollow question.
- `CasterrUITests/`: tests for a menu on an Inbox row, a show page row, a Shows tile, and a drag in the Queue.
- `CHANGELOG.md` and `project.yml`: version 0.9.
