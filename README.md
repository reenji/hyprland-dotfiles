<p align="center">
  <a href="https://github.com/reenji/hyprland-dotfiles">
    <img src="https://readme-typing-svg.demolab.com?font=JetBrains+Mono&weight=700&size=40&duration=3500&pause=1200&color=E85D9E&center=true&vCenter=true&width=600&height=80&lines=reenji+dotfiles" alt="reenji dotfiles">
  </a>
</p>

Este repositório contém todos os meus dotfiles pessoais

[English](https://github.com/reenji/hyprland-dotfiles/tree/main) · **Português**

Minha configuração do Hyprland (0.57, em Lua) no Arch Linux. A barra, o
Alt+Tab, o terminal e o mixer de som são de vidro fosco e mudam de cor sozinhos
conforme o wallpaper.

![A barra com quatro wallpapers diferentes](docs/barra.png)

![Alt+Tab](docs/alttab.png)

## O que tem

- **Barra em três ilhas** (Waybar): workspaces, apps abertos no centro como um
  dock, e bandeja, rede, volume e relógio.
- **Alt+Tab** com ícones, da janela mais recente à mais antiga. Inclui as
  minimizadas e as dos scratchpads.
- **Mixer de volume por app**, que desce da barra ao clicar no volume: volume de
  cada app com o ícone, saída de som e as chaves do
  [EasyEffects](https://github.com/wwmm/easyeffects) (equalizador) e do
  [SwayOSD](https://github.com/ErikReider/SwayOSD) (volume na tela). Os dois já
  vêm ligados, com um equalizador leve pronto (predefinição `Vidro`). O mixer
  completo (pavucontrol) fica em `Super+A`.
- **Cor do wallpaper:** a cada troca, a cor principal da imagem tinge o vidro.
- **Tema do Spotify** (opcional, com [Spicetify](https://spicetify.app)): o mesmo
  vidro, com o wallpaper desfocado ao fundo. Para ligar, troque de wallpaper uma
  vez e rode `spicetify config current_theme Vidro color_scheme Wallpaper` e
  `spicetify backup apply`. Depois disso, a cor nova aparece ao reabrir o Spotify.
- **Minimizar janelas**, que o Hyprland não tem: `Super+Z`, ou clique na barra.
- **Scratchpads** para Spotify, Discord e btop.
- **Wallpaper animado:** imagem, GIF ou vídeo.
- **Specs do PC no terminal** (fastfetch), ao lado de um GIF à sua escolha.
- Menu de apps, histórico de cópias, emojis, gravação de tela, central de
  notificações, tela de bloqueio e menu de saída.

## Como instalar

Precisa do Arch Linux (ou derivado) e do Hyprland 0.57 ou mais novo, porque a
configuração é em Lua.

```bash
git clone -b portugues https://github.com/reenji/hyprland-dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --portuguese
```

Sem `--portuguese`, tudo fica em inglês: menus, avisos, barra e, pela branch
`main`, os comentários do código. Com ele, os apps
abertos no Hyprland também passam a usar português. Para trocar depois, rode
`./install.sh --links` (inglês) ou `./install.sh --links --portuguese` e entre
de novo na sessão.

O instalador atualiza o sistema, instala os pacotes (oficiais e quatro do AUR)
e cria links em `~/.config` para esta pasta, então **não apague a pasta
depois**. O que já existia vai para `~/.config/backup-dotfiles-<data>`.

Se já tem os pacotes, `./install.sh --links --portuguese` só liga as
configurações.

Depois:

1. Os meus wallpapers (`wallpapers/`, cerca de 325 MB) já são copiados para
   `~/Pictures/Wallpapers`. Ponha lá também as suas imagens, GIFs ou vídeos.
2. Ajuste `hypr/modules/monitors.lua`: está para um monitor 1920x1080 a 165 Hz
   na saída `DP-3`. Os outros usam a resolução preferida.
3. Reinicie o PC e entre no Hyprland. Sem reiniciar, programas com som podem fechar
   sozinhos.
4. Escolha o wallpaper com `Super+W`.

### GIF do terminal

Coloque um GIF, vídeo ou imagem em `~/Videos/gif terminal` e rode `gif-terminal`
com o nome dele:

```bash
gif-terminal            # lista o que tem na pasta
gif-terminal gato       # usa gato.gif, gato.mp4, gato.png...
gif-terminal gato 1.3   # o mesmo, 1,3x mais rápido
```

Ele converte o arquivo (os primeiros 20 segundos), que passa a aparecer em toda
janela nova do kitty. Enquanto você não escolher um, aparece o logo do Arch.

### Para desfazer

Apague os links de `~/.config` (`colors`, `hypr`, `rofi`, `swaync`, `viegphunt`,
`waybar`, `wlogout`, `kitty/kitty.conf`, `fastfetch` e os `app-icons.conf` de
`pipewire`) e a linha do `fastfetch/shell.sh` no `~/.bashrc`, e mova de volta o
que está no backup.

## Atalhos

`Super+H` mostra a lista completa na tela.

| Atalho | O que faz |
|---|---|
| `Super` | Menu de apps |
| `Super+Enter` / `E` / `B` | Terminal / arquivos / navegador |
| `Alt+Tab` | Alternar janelas (`Shift` volta, `Esc` cancela) |
| `Super+Q` | Fechar a janela |
| `Super+Z` / `Super+Shift+Z` | Minimizar / restaurar a última |
| `Super+Shift+Enter` | Maximizar |
| `Super+F11` | Tela cheia |
| `Super+F` | Janela flutuante |
| `Super+setas` | Mudar o foco (`Shift` troca de lugar, `Ctrl` redimensiona) |
| `Super+1` a `0` | Ir para o workspace (`Shift` leva a janela) |
| `Super+M` / `D` / `Tab` | Spotify / Discord / btop |
| `Super+W` / `Super+Shift+W` | Escolher wallpaper / aleatório |
| `Super+V` / `Super+.` | Histórico de cópias / emojis |
| `Print` / `Super+Print` | Capturar uma área / a tela |
| `Super+Shift+R` | Gravar a tela (liga e desliga) |
| `Super+L` / `Super+Shift+M` | Bloquear / sair |

`Page Down` liga e desliga o microfone do Discord em qualquer lugar. Se usa essa
tecla para rolar páginas, apague a última linha de `hypr/modules/binds.lua`.

## Onde mexer

| Quero mudar | Arquivo |
|---|---|
| Atalhos | `hypr/modules/binds.lua` |
| Textos dos menus | scripts em `viegphunt/` (`t "English" "Português"`) |
| Bordas, espaços, animações, desfoque | `hypr/modules/look.lua` |
| Visual da barra | `waybar/style.css` |
| O que aparece na barra | `waybar/config` |
| Specs do PC no terminal | `fastfetch/config-pt.jsonc` |
| Menu de desligar | `wlogout/style.css`; tamanho em `viegphunt/power_menu.sh` |
| Tela de bloqueio | `hypr/hyprlock.conf`; textos em `viegphunt/lock.sh` |
| Visual do Alt+Tab | `CSS` em `viegphunt/alttab.py` |
| Mixer que desce da barra | `viegphunt/volume_panel.py` (visual em `CSS`) |
| Visual do mixer completo | `viegphunt/themes/Vidro/gtk-4.0/gtk-dark.css` |
| Equalizador que vem pronto | `viegphunt/easyeffects/Vidro.json` (só na primeira vez; depois, no EasyEffects) |
| Visual do volume na tela | `viegphunt/osd.css` |
| Vidro e cores do terminal | `kitty/kitty.conf` |
| Força da cor do wallpaper | `glass_colors.py` em `viegphunt/` |
| Tema do Spotify | `spotify_theme.css` em `viegphunt/`; cores em `spotify_theme.py` |

A pasta `kde/` é à parte: um visual de macOS para o Plasma, que o instalador não
aplica.

## Créditos

Baseado nos [dotfiles do ViegPhunt](https://github.com/ViegPhunt/Dotfiles)
(licença MIT, em `licenses/`), convertidos para Lua. Cores do
[Catppuccin Mocha](https://github.com/catppuccin/catppuccin). O pinguim Tux é de Larry
Ewing (lewing@isc.tamu.edu) e do GIMP, vetorizado por Simon Budig e Garrett LeSage
(avisos em `licenses/Tux.txt`). Os wallpapers não são meus: pertencem aos
respectivos artistas.
