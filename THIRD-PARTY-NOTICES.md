# Third-party dependencies and release compliance

Status: preliminary inventory; not a redistribution clearance.

| Component | Build input | License to verify |
|---|---|---|
| Qt 6 | MSYS2 UCRT64 | LGPL-3.0 / GPL / module-specific terms |
| libmpv | MSYS2 UCRT64 | GPL or LGPL depending on configuration |
| FFmpeg | MSYS2 UCRT64 | GPL or LGPL depending on configuration |
| Runtime DLLs and plugins | MSYS2 UCRT64 | per-package terms; resolve binary ownership |

## Release gate

Before public binary distribution: record exact dependency versions and hashes, identify every shipped executable and DLL, preserve copyright and license texts, determine applicable corresponding-source and relinking obligations, and provide required source and notices with the release. Review historical Actions logs and artifacts before changing repository visibility. Do not treat a successful build as license clearance.

## Upstream references

- https://www.qt.io/development/open-source-lgpl-obligations
- https://ffmpeg.org/legal.html
- https://github.com/mpv-player/mpv/blob/master/Copyright
- https://packages.msys2.org/

The project source license has not yet been selected. This document does not grant additional rights.
