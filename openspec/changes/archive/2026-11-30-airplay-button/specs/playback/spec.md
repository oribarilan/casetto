## ADDED Requirements

### Requirement: AirPlay in Now Playing

Now Playing SHALL show an AirPlay button in the top left corner, across from Share, with the same round look. Tapping it MUST open the system list of audio devices, where the listener picks the iPhone, a speaker or headphones. While audio plays on another device, the icon MUST be tangerine; while it plays on the iPhone, it MUST be white. The button's spoken name MUST be "AirPlay".

#### Scenario: The button in Now Playing
- **WHEN** the listener opens Now Playing
- **THEN** an AirPlay button shows in the top left, across from Share, with the same round look

#### Scenario: Pick a device
- **WHEN** the listener taps the AirPlay button
- **THEN** the system list of audio devices opens, and the device the listener picks plays the episode

#### Scenario: Playing on another device
- **WHEN** audio plays on a speaker or headphones other than the iPhone's own
- **THEN** the AirPlay icon is tangerine

#### Scenario: Back on the iPhone
- **WHEN** the listener picks the iPhone again
- **THEN** the episode plays on, and the AirPlay icon is white
