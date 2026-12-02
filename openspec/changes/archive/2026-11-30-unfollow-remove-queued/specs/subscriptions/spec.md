## MODIFIED Requirements

### Requirement: Unsubscribe
The system SHALL let the listener unsubscribe from a show. Episodes of that show that are in the Queue MUST stay in the Queue, unless the listener chooses to remove them when they unfollow. When the listener chooses to remove them, every queued episode of that show MUST leave the Queue, except the episode that is playing, which MUST keep playing and stay in the Queue. Episodes of that show that are in the Inbox MUST move to the archive with the reason "unsubscribed". Bookmarks and listening progress MUST stay.

#### Scenario: Unsubscribe with queued episodes
- **WHEN** the listener unsubscribes from a show that has 2 episodes in the Queue, and doesn't choose to remove them
- **THEN** the show leaves the subscription list and both episodes stay in the Queue in their positions

#### Scenario: Unsubscribe and remove queued episodes
- **WHEN** the listener unsubscribes from a show that has 3 episodes in the Queue and chooses to remove them
- **THEN** the show leaves the subscription list, the 3 episodes leave the Queue, and the other Queue episodes keep their order

#### Scenario: Playing episode stays
- **WHEN** an episode of a show is playing, 2 more of its episodes are queued, and the listener unsubscribes and chooses to remove them
- **THEN** the 2 episodes leave the Queue, and the playing episode keeps playing and stays first in the Queue

#### Scenario: Bookmarks stay
- **WHEN** the listener unsubscribes from a show with a bookmark and chooses to remove its queued episodes
- **THEN** the bookmark stays in Bookmarks

#### Scenario: Unsubscribe with Inbox episodes
- **WHEN** the listener unsubscribes from a show that has 3 episodes in the Inbox
- **THEN** those episodes move to the archive and the Inbox no longer lists them

#### Scenario: Feed stops refreshing
- **WHEN** the listener has unsubscribed from a show
- **THEN** the system no longer fetches that show's feed

### Requirement: Unfollow from a Shows tile
Unfollow in a Shows tile's menu SHALL ask the same question as the show page, with the same buttons, and MUST unfollow only after the listener confirms. Unfollowing MUST do the same as unfollowing from the show page.

#### Scenario: Unfollow asks first
- **WHEN** the listener chooses Unfollow from the Planet Money tile's menu, and no Planet Money episode is queued
- **THEN** the question "Episodes you queued stay in your Queue." opens, and Planet Money stays followed until the listener confirms

#### Scenario: Unfollow from the menu
- **WHEN** the listener chooses Unfollow from the Planet Money tile's menu and confirms
- **THEN** Planet Money is no longer followed and its tile leaves the Shows tab

#### Scenario: Remove queued episodes from a tile
- **WHEN** 2 Planet Money episodes are queued, and the listener chooses Unfollow from its tile's menu and then "Unfollow and Remove"
- **THEN** Planet Money is no longer followed, its tile leaves the Shows tab, and the 2 episodes leave the Queue
