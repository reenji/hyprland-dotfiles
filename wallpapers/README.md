# Wallpapers

The videos here are 4K, or close to it. On a 1080p monitor, a 1080p copy looks
practically the same and uses much less video memory:

| Video | VRAM used by mpvpaper |
|---|---|
| 4K (3840x2160) | 1011 MiB |
| 1080p (1920x1080) | 356 MiB |

Measured with `nvidia-smi` on an RTX 5060 with a 1080p monitor, using
`haimiya-mio-manga-memories` (H.264, 30 fps) and the mpvpaper options from
`viegphunt/set_wallpaper.sh`. Other videos and GPUs will give different numbers.
