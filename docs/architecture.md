# Video Studio

Windows 10/11 x64, portable, offline, Italian UI. Proposed native stack: Qt 6 Widgets (C++) and libmpv, subject to Windows integration and license validation. Keep playback engine behind an interface; UI must not block on media metadata.

## UX
Petrol Coral palette, Audio Studio-inspired logo (asset pending). Open file discovers sibling videos; open folder discovers supported files without recursion by default. Natural filename ordering. Left/right overlay arrows select previous/next file, not seek. Playlist toggle persists locally; preserve aspect ratio. Fullscreen overlays hide on inactivity. Separate seek controls. No file modifications.

## Performance
Start playback before thumbnail generation; bounded asynchronous thumbnail queue and cache. Hardware decoding with software fallback. Handle corrupt and missing files without crashing. No network requirement.

## Acceptance
Test MP4, MKV, AVI, MOV, WMV, WebM, M4V, FLV, MPEG, TS, M2TS, 3GP with representative codecs; verify navigation, folder changes, Unicode paths, fullscreen, playlist toggle, portable settings and startup latency on Windows. Verify third-party binary provenance, redistribution terms and notices before packaging. No claims of compatibility until tested.
