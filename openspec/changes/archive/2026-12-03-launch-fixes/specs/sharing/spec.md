## MODIFIED Requirements

### Requirement: Shared Apple Podcasts links
For a shared Apple Podcasts episode link, the system SHALL find the show's feed and that episode through Apple's lookup, and put the episode next in the Queue without following the show. When a followed show already has an episode with the same GUID, the system MUST use that episode. When the episode can't be found, nothing MUST change. When the app can't reach the feed, the link MUST wait for the next time the app opens.

#### Scenario: Episode of a show you don't follow
- **WHEN** the listener shares a link to an ATP episode and doesn't follow ATP
- **THEN** that episode plays next and ATP stays unfollowed

#### Scenario: Episode of a show you follow
- **WHEN** the listener follows ATP through a different feed address and shares a link to one of its episodes
- **THEN** the episode they already have moves to play next, with no duplicate show or episode

#### Scenario: Episode not found
- **WHEN** the shared link points to an episode Apple's lookup doesn't list
- **THEN** the Queue doesn't change and the confirmation says the episode wasn't found

#### Scenario: Offline when the app picks it up
- **WHEN** the extension accepted a link, and the phone is offline when Casterr next opens
- **THEN** the link stays waiting, and the episode plays next once Casterr opens with a connection
