# Animated wallpaper

The video is not included, and its site only offers it through a download button that may open an advert first.

1. Open <https://moewalls.com/vehicle/porsche-911-carrera-rsr-1973-retrowave-live-wallpaper/>.
2. Click **Download Wallpaper**. If an advert opens, close it and click again. The file is a video of about 50 MB; do not run anything else the page offers.
3. Install it, using the name of the file you downloaded:

```bash
~/.local/bin/porsche-wallpaper set ~/Downloads/<file>.mp4
```

This writes the path to `~/.config/porsche-rice/wallpaper.conf`, takes a still for the lock screen and starts playback. It loops without sound and pauses while hidden by windows. Without a GPU, a 15 fps copy is made and played instead; the original is kept.

The file is used where it is, so keep it there. You can also edit the path in `wallpaper.conf` yourself, then run `porsche-wallpaper restart`. Videos (mp4, webm, mkv, mov, gif) and images (png, jpg, webp, bmp, avif, jxl) work.

Other commands: `porsche-wallpaper start`, `stop`, `toggle`, `status`.
