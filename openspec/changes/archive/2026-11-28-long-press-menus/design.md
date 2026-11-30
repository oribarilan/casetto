# Design

## Context

`EpisodeRow` draws every episode row and the Inbox card. Its `header` is one `Button` whose label is the card or the plain row, and its `actionLine` shows `[playAction] + actions`, leaving out Share for shared files. Each screen passes `actions` in line order, with Remove last where it is offered. The Queue reorders with `.onMove`, which starts on a long press, and `ShowsTests` already checks that a 1.5-second press and a drag moves a row. The Inbox card moves through `CardDrag` (`SidewaysPan`), which starts only on sideways movement. The Shows grid is a `LazyVGrid` of `NavigationLink` tiles built from a private `Row`. The show page stars with `library.setStarred`, shares with `ArtShareLink(share: ShareText.show(...))`, and asks before it unfollows with a `confirmationDialog`. No `contextMenu` exists in the app yet.

## Goals / Non-Goals

**Goals:**
- One list of actions for each row, used by both the line and the menu, so the two can't drift.
- No new action code. The menu calls the same `RowAction.run` and the same library calls as today.

**Non-Goals:**
- A shared menu type for episodes and shows. The two menus have different items and live in different files.

## Decisions

- **`.contextMenu` on `header` in `EpisodeRow`.** It builds its items from the same `[playAction] + actions` list and filter as `actionLine`, so the line and the menu stay the same. A `RowAction` becomes a `Button(title, systemImage: symbol, role: destructive ? .destructive : nil)`. Share becomes the same `ArtShareLink` with a `Label`. A menu action does not open or close the line. Alternative: a long press that opens the line (`onLongPressGesture`). Rejected: it gives Shows tiles nothing, and it would take the Queue's long press away from dragging.
- **The lifted row is the system's default preview.** For the card, a `.contentShape(.contextMenuPreview, .rect(cornerRadius: 24))` makes the lift follow the card's corners.
- **An `EpisodeRow` flag, `menu`, defaults to on.** The Queue sets it from the drag check (task 2.1). If the drag breaks, the Queue passes `menu: false` and the code stays in one place.
- **The drag check runs twice.** First the existing reorder step in `ShowsTests` runs with the menu on, in the simulator. Then the listener tries a drag on the iPhone, because a finger and the simulator's pointer can behave differently. If the drag fails in either check, the Queue has no menu. Result in the simulator (task 2.1): with the menu on, the reorder step in `testScreens` passes, and a still press on a Queue row opens the menu. So the Queue keeps the menu until the iPhone check (task 5.1).
- **Shows tile menu in `ShowsView`.** A `.contextMenu` on each `NavigationLink` holds Star or Unstar (`library.setStarred` in `model.change(.follows)`), Share Show (`ArtShareLink` with `ShareText.show`), and Unfollow (`role: .destructive`). `Row` gains the feed address that Share Show needs. Unfollow sets a `@State` with the show, and one `confirmationDialog` on the grid asks the show page's question, then calls `feeds.unsubscribe` in `model.change([.follows, .episodes])`, as the show page does. The shared files tile gets no menu.

## Risks / Trade-offs

- [The menu takes the Queue's long press, and dragging stops working] → The drag check decides. The Queue keeps no menu if it fails.
- [A long press on the card fires the card's tap or its sideways drag] → The UI test for the card checks that the card stays and no line opens. If the press opens the line, the line can close when the menu opens.
- [`ShareLink` inside a menu doesn't open the share sheet] → Checked in the simulator in task 1.1. If it fails, the menu leaves Share out, and Share stays in the line.
- [VoiceOver doesn't list menu items as actions] → No action is lost: the line keeps every action, and the card keeps its VoiceOver actions.
- [The card's turned card behind lifts with the preview] → Checked in the screenshot. If it looks wrong, hide it while the menu shows.
