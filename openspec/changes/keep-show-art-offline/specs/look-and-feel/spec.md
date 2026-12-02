## MODIFIED Requirements

### Requirement: Show art on the device
Show art SHALL be kept on the device once loaded and shown from there without asking the server again, wherever it appears. It MUST show offline once it has loaded before. A followed show's art MUST also show offline at every size after iOS frees space on the device, once it has loaded or a refresh has run since the show was followed. While art downloads, its square MUST show a soft grey shimmer, still grey with Reduce Motion, and fade into the art. Art already on the device MUST appear with no shimmer. A show with no art, or art that fails to load, MUST show the tangerine square with its first letter.

#### Scenario: Offline grid
- **WHEN** the listener follows shows whose art has loaded, then opens the Shows tab offline
- **THEN** every show's art appears

#### Scenario: Offline after iOS frees space
- **WHEN** the listener follows 7 shows and has only seen their art in Queue rows, iOS then deletes the app's cached files, and the listener opens the Shows tab in flight mode
- **THEN** all 7 shows' art appears in the grid

#### Scenario: Followed without seeing the art
- **WHEN** the listener follows a show from a link without opening its page, a refresh runs, and the listener later opens the Shows tab offline
- **THEN** that show's art appears

#### Scenario: New art in the feed
- **WHEN** a followed show's feed changes its art and a refresh runs
- **THEN** the new art shows, offline too, and the old art is no longer kept

#### Scenario: Unfollowed show
- **WHEN** the listener unfollows a show and a refresh runs
- **THEN** its art is no longer kept outside the cache

#### Scenario: No reload
- **WHEN** the listener scrolls the Shows grid away and back
- **THEN** the art appears at once, with no letter placeholder in between

#### Scenario: First download
- **WHEN** Find Shows lists a show whose art isn't on the device yet
- **THEN** its square shimmers grey until the art arrives, then fades into it

#### Scenario: No art
- **WHEN** a show's feed has no art
- **THEN** its square is tangerine with the show's first letter
