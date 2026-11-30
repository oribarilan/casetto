## 1. Menu on episode rows

- [x] 1.1 Add a `menu` flag (on by default) and a `.contextMenu` on `EpisodeRow`'s header, built from the same Play-first list and Share filter as the line. Give the card a rounded preview shape. Verify: in the simulator, a long press on an Inbox row and on a show page row lists the line's actions in order with Remove in red, and Share from the menu opens the share sheet.
- [x] 1.2 Add UI tests for "Menu on an Inbox row", "Menu on the Inbox card", "Action from the menu", "Menu on a show page row" and "Tap still opens the line". Verify: they pass.

## 2. Queue drag check

- [x] 2.1 Turn the menu on for Queue rows and run the reorder step in `ShowsTests`. If the drag still moves the row, keep the menu. If not, pass `menu: false` in the Queue. Write the result in design.md. Verify: the reorder step passes, and the result is in design.md.

## 3. Menu on Shows tiles

- [x] 3.1 Add the feed address to the Shows tab's `Row`, and a `.contextMenu` on each tile with Star or Unstar, Share Show, and Unfollow, which asks the show page's question in a `confirmationDialog`. Leave the shared files tile without a menu. Verify: in the simulator, Star moves the tile under "Starred", Unstar moves it back, and Unfollow asks first, then removes the tile.
- [x] 3.2 Add UI tests for "Star from the menu", "Unfollow asks first" and "Unfollow from the menu". Verify: they pass.

## 4. Release bookkeeping

- [x] 4.1 Set `MARKETING_VERSION` to 0.9 and add a `## 0.9` CHANGELOG section. Verify: testWhatsNew passes.
- [x] 4.2 Run the lint, the core tests and the UI tests. Verify: the lint shows no findings and all tests pass, apart from the known cold-start flakes.

## 5. On the iPhone

- [x] 5.1 Add the Queue drag check to `openspec/device-checks.md`. The listener is away from the iPhone until 2026-12-02, and the drag passes in the simulator (task 2.1). Verify: the check is there.
- [x] 5.2 Add the menu and Share check to `openspec/device-checks.md`. Verify: the check is there.

## Workflow follow-up

- Commit as version 0.9 only when the listener says to.
- Archive after the listener approves, then run `openspec validate --specs --strict`.
