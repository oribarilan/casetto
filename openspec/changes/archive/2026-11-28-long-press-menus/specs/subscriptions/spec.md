## ADDED Requirements

### Requirement: Long-press menu on Shows tiles
A long press on a show's tile on the Shows tab, also while searching, SHALL open a menu with the tile lifted above it. The menu MUST list Star, or Unstar when the show is starred, then Share Show, then Unfollow last and in red. Star and Unstar MUST work as Star on the show page, and Share Show MUST share the same message as Share Show on the show page. A tap on a tile MUST still open the show's page. The tile for files shared to Casterr MUST NOT have the menu.

#### Scenario: Menu on a tile
- **WHEN** the listener long-presses the Planet Money tile, which isn't starred
- **THEN** a menu opens with Star, Share Show and Unfollow, with Unfollow in red

#### Scenario: Star from the menu
- **WHEN** the listener chooses Star from the Planet Money tile's menu
- **THEN** Planet Money moves under "Starred"

#### Scenario: Unstar from the menu
- **WHEN** the listener long-presses a starred show's tile
- **THEN** the menu's first item is Unstar, and choosing it moves the show under "More Shows"

#### Scenario: Tap still opens the show
- **WHEN** the listener taps the Planet Money tile
- **THEN** Planet Money's page opens

#### Scenario: No menu on shared files
- **WHEN** the listener long-presses the tile for files shared to Casterr
- **THEN** no menu opens

### Requirement: Unfollow from a Shows tile
Unfollow in a Shows tile's menu SHALL ask the same question as the show page, "Episodes you queued stay in your Queue.", and MUST unfollow only after the listener confirms. Unfollowing MUST do the same as unfollowing from the show page.

#### Scenario: Unfollow asks first
- **WHEN** the listener chooses Unfollow from the Planet Money tile's menu
- **THEN** the question "Episodes you queued stay in your Queue." opens, and Planet Money stays followed until the listener confirms

#### Scenario: Unfollow from the menu
- **WHEN** the listener chooses Unfollow from the Planet Money tile's menu and confirms
- **THEN** Planet Money is no longer followed and its tile leaves the Shows tab
