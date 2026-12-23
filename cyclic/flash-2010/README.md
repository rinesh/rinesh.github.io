# Cyclic — Flash (2010)

Original ActionScript 3 game by Rinesh Thomas; original music by Vincent Thomas.
Preserved from a March 26, 2010 personal development backup, separately from the
[later iOS/Cocos2d-x edition](../source/) and modern web restoration.

[Original Kongregate listing (April 1, 2010)](https://www.kongregate.com/en/games/rinesht/cyclic)

The Flash edition rewards cubes reaching the center triangle before the rotating
timer expires. The red orbiting sphere destroys cubes on contact; press and
release the mouse button to vary its distance. The later iOS edition instead
rewards intercepting the incoming cubes.

- [Main.as](src/Main.as): original, unmodified game source (ActionScript 3).
- [assets](assets/): original embedded artwork and audio, including cyclicBGM.mp3.
- [thumbnails](thumbnails/): original game thumbnails.
- [Cyclic.swf](build/Cyclic.swf): original compiled March 26, 2010 snapshot, 2,065,094 bytes. SHA-256: `14d4bbb9dda6a18bb8022911e846653350dae76da5c98fcdb88b75530298d2a9`.
- Stats.as is a third-party utility distributed under its original MIT license; original attribution retained.

This is a historical source snapshot, not a complete modern build setup.
The original source imports Papervision3D, JigLib, Mochi Media's services and
SWFProfiler. The backup did not include Papervision3D or JigLib library sources
or a complete project configuration. Third-party code with unverified or
reserved rights (Mochi SDK/MochiBot and SWFProfiler) is not republished here.
Windows thumbnail cache and duplicate nested asset archive are excluded.
No additional license is granted for the original game or assets.

All active embedded-asset paths were verified present, and the compressed SWF
structure was checked. Compilation and playable execution have not been verified.
The Flash build contains historic network integrations; do not install a legacy
Flash plugin. Test in a supported, isolated/offline emulator instead.
