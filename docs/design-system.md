# Studio Suite — Design System v0.1
Status: proposed implementation baseline, visual approval pending.
## Tokens
Dark neutral canvas #101619; panel #192327; raised #223034; border #344348; primary text #EDF2F2; secondary #A9B9BC; petrol #254248; coral #FA8978. Coral is reserved for active states and progress. Other suite products may substitute accent colors.
Typography: Segoe UI on Windows, 13–14 px body, 12 px metadata, 20 px product title; tabular numerals for time. Scale with DPI.
Spacing: 4, 8, 12, 16, 24, 32 logical px. Radius: 6–10 px. Icon grid: 24 px, consistent 1.75 px stroke, SVG assets with documented licenses. No emoji or text glyph substitutes in final controls.
## Video Studio
Header 56 px; playlist 280 px adjustable, collapsible; video canvas black, preserve aspect ratio; bottom transport 76 px with timeline, elapsed/duration, play/pause, volume, cinema and fullscreen. Overlay arrows 44x64 logical px, inset 12 px, disappear after 3 seconds, accessible via keyboard. Playlist rows include thumbnail, title and duration, active item visibly distinct. Empty state, loading, error and disabled states explicitly designed.
## Technology decision
Evaluate Qt Widgets custom-painted components versus Qt Quick with libmpv render integration. Keep current playback prototype intact until a visual spike demonstrates fidelity and acceptable performance. Native HWND overlay and Qt Quick rendering are distinct integration paths; do not assume interchangeability.
## Acceptance gate
Build success is not visual or functional acceptance. Capture actual running Windows app at 1280x720 and 1920x1080, 100% and 150% scaling where feasible, with playlist open/closed, empty state and active video, cinema/fullscreen. Use local synthetic media. Store screenshots as CI artifacts where possible; distinguish offscreen captures from interactive desktop tests. Compare to approved mockup; user approves real screenshots before release. Check keyboard navigation, focus, contrast, clipping, resize, video overlay stacking and latency. If CI cannot capture native video, require interactive Windows validation. No release without runtime and packaging tests.
