# Fitting the lens profile to native glass

`LiquidGlassProfile.lens` is fitted to `../captures/mac-calibration.png`:
SwiftUI `.glass` circle buttons, 48 pt, over 54 flat grounds (24 greys and
30 colours, `CalibrationScene` in `../Sources/Shared/Scenes.swift`), captured
at 2x by `../capture-mac.sh` and converted to sRGB. The lab's
`calibration` scene draws the same grid with `GlassSurface.control`.

Run with Python 3 and numpy/scipy (`fit2d.py`, `verify.py`); the others
need only the standard library. `pngload.py` is a minimal PNG reader.

Run from this directory. `python3 calmeasure.py ../captures/mac-calibration.png native-cal.json` first: the two centre fits read its output.

| Script | Fits |
| --- | --- |
| `calfit2.py` | the grey transfer at the centre: a quadratic, 0.2 levels rms |
| `calfit6.py` | chroma gain as a linear function of luma (colour cells whose native values are not clipped to the sRGB gamut) |
| `shadowfit.py` | the drop shadow below the circle: alpha, blur and offset |
| `fit2d.py` | every pixel of the 24 grey circles' left halves (84,000): frost curve, rim line, inner glow, light dimming, dome, bottom shade, side shade |
| `verify.py <lab render>` | the lab's `calibration` render against the capture, per pixel |

The left halves only: macOS darkens the right side of its glass by up to 8
levels, and the iPhone captures show no such asymmetry.

Last fit (lab render, `LAB_SCENE=calibration`): greys 0.89 levels rms over
all pixels at least 1.5 px inside the rim, every centre within 1 level;
unclipped colour centres 2.9 rms. The iPhone capture
(`../captures/backdrops.png`, Display P3 converted to sRGB) matches the
fitted grey transfer within 2.4 levels over grounds 11, 27, 90 and 242.
