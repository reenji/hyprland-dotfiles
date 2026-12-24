# Wallpapers

Os vídeos daqui são 4K, ou perto disso. Num monitor 1080p, uma cópia em 1080p fica
praticamente igual e gasta bem menos memória de vídeo:

| Vídeo | VRAM usada pelo mpvpaper |
|---|---|
| 4K (3840x2160) | 1011 MiB |
| 1080p (1920x1080) | 356 MiB |

Medido com o `nvidia-smi` numa RTX 5060 com monitor 1080p, usando o
`haimiya-mio-manga-memories` (H.264, 30 fps) e as opções do mpvpaper que estão em
`viegphunt/set_wallpaper.sh`. Outros vídeos e placas dão números diferentes.
