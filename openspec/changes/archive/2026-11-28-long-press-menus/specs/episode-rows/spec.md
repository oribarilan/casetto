## ADDED Requirements

### Requirement: Long-press menu on episode rows
A long press on an episode row in the Inbox, on the Inbox card, or on a show page SHALL open a menu with the row lifted above it. The menu MUST list Play, or Pause when that episode is playing, first, then the same actions as the row's tap line in the same order, with Remove last and in red. An action MUST do the same as its button in the line. The tap line, the swipes and the card's sideways drag MUST keep working.

#### Scenario: Menu on an Inbox row
- **WHEN** the listener long-presses the second episode in the Inbox
- **THEN** a menu opens with Play, Play Next, Add to Queue, Share, Show and Remove, in that order, with Remove in red

#### Scenario: Menu on the Inbox card
- **WHEN** the listener long-presses the Inbox card without moving their finger
- **THEN** the same menu opens, and the card does not fly off

#### Scenario: Action from the menu
- **WHEN** the listener long-presses an Inbox row and chooses Add to Queue
- **THEN** the episode moves to the Queue, as with the Add to Queue button in the line

#### Scenario: Pause from the menu
- **WHEN** the listener long-presses the row of the episode that is playing
- **THEN** the menu's first item is Pause, and choosing it pauses playback

#### Scenario: Menu on a show page row
- **WHEN** the listener long-presses an unqueued episode on a show page
- **THEN** the menu lists the same actions as that row's line, with Play first

#### Scenario: Tap still opens the line
- **WHEN** the listener taps a row that has the menu
- **THEN** the line of buttons opens under it, and no menu opens

### Requirement: Long-press menu in the Queue
In the Queue, a long press followed by a drag MUST move the row, as it does today. Queue rows SHALL have the same menu as other episode rows only if that drag still works with the menu. Otherwise Queue rows MUST NOT have the menu.

#### Scenario: Drag still reorders the Queue
- **WHEN** the listener long-presses the fourth Queue item and drags it to the second position
- **THEN** it moves to the second position
