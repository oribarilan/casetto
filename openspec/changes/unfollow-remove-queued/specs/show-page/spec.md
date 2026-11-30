## MODIFIED Requirements

### Requirement: Follow and Star on the show page
The show page SHALL show Follow, or Following once followed, and Star, or Starred once starred, under the header. Star MUST work as in the directory: it stars the show, following it if needed, and tapping Starred removes only the star. Tapping Following MUST ask to confirm, then unfollow. The question MUST point at the Following button. The page's menu MUST NOT hold Unfollow.

When none of the show's episodes are queued, the question MUST say "Episodes you queued stay in your Queue." and offer Unfollow. When some are queued, it MUST say how many, as "3 of its episodes are in your Queue.", and offer Unfollow and "Unfollow and Remove". The count MUST leave out the episode that is playing. With 1 episode, the text MUST read "1 of its episodes is in your Queue."

#### Scenario: Star from the show page
- **WHEN** the listener follows Planet Money at the Inbox level and taps Star on its page
- **THEN** the star fills and the New episodes row reads Queue

#### Scenario: Unstar from the show page
- **WHEN** the listener taps the filled star on a show set to Queue
- **THEN** the star empties and the New episodes row still reads Queue

#### Scenario: Unfollow from the show page
- **WHEN** the listener taps Following on Planet Money's page and confirms Unfollow
- **THEN** Planet Money is no longer followed and its page shows the tangerine Follow and an empty star

#### Scenario: Unfollow question points at Following
- **WHEN** the listener taps Following on Planet Money's page, and no Planet Money episode is queued
- **THEN** the question "Episodes you queued stay in your Queue." opens pointing at the Following button

#### Scenario: Unfollow question with queued episodes
- **WHEN** 3 Planet Money episodes are queued, none of them playing, and the listener taps Following on its page
- **THEN** the question "3 of its episodes are in your Queue." opens with Unfollow and "Unfollow and Remove"

#### Scenario: Unfollow and remove from the show page
- **WHEN** the listener chooses "Unfollow and Remove"
- **THEN** Planet Money is no longer followed and its 3 episodes leave the Queue

#### Scenario: Unfollow and keep them
- **WHEN** 3 Planet Money episodes are queued and the listener chooses Unfollow
- **THEN** Planet Money is no longer followed and the 3 episodes stay in the Queue

#### Scenario: Playing episode not counted
- **WHEN** a Planet Money episode is playing, 2 more are queued, and the listener taps Following on its page
- **THEN** the question says "2 of its episodes are in your Queue."
