# Etapa 3: Caelestia com dock estilo Mac

**Objetivo:** o visual do vídeo de referência (caelestia-shell), com um dock igual ao do Mac embaixo.

## Abordagens
- **A. Caelestia + dock (escolhida pelo usuário):** fiel ao vídeo; depende do AUR.
- **B. Barra no topo + dock, só repositório oficial:** mais Mac, perde os menus e a moldura.
- **C. Só o Caelestia:** mais simples, sem dock.

## Dock
Pedido do usuário: "embaixo, igual ao Mac". Detalhes abaixo são propostas nossas.
- Centralizado, flutuando acima da moldura, fundo translúcido com blur, cantos arredondados.
- Ícones ampliam com o mouse, com efeito suave nos vizinhos.
- Fixos: menu de apps, Dolphin, Firefox, kitty, Configurações. Depois de um separador, os outros apps abertos.
- Ponto embaixo de cada app aberto. Clique abre ou foca; botão do meio abre outra janela.
- Sempre visível, reservando espaço; some em tela cheia. Fica uma camada abaixo do Caelestia, então o menu o cobre.
- Feito em Quickshell (já é dependência do Caelestia), em `~/dotfiles/quickshell/dock`, como processo separado.
  O nwg-dock-hyprland foi descartado: não encontramos ampliação de ícones nele.

## Convivência
- O menu do Caelestia sai do centro da borda de baixo, onde fica o dock: o dock precisa sair da frente enquanto ele estiver aberto.
- Temas de GTK, Qt e outros apps ficam desligados em `caelestia/cli.json`, para não afetar o KDE.
- Ociosidade: bloqueia em 10 min, apaga a tela em 15, sem suspender.
- `launcher.showOnHover` fica desligado (padrão), para o mouse no dock não abrir o menu.
- Barra e notificações são do Caelestia; `dunst` sai do autostart do Hyprland.
- `Super+R` abre o menu do Caelestia. Os demais atalhos não mudam.

## Janelas
Cantos arredondados, sombra suave, blur e animações com mola. Sem botões coloridos do macOS.

## Limites
- KDE não é alterado. Configs do Caelestia não são editadas em `/etc`; ajustes vão em `shell.json`.
- Cada parte (instalação, shell, dock, janelas) é um commit separado.

## Pronto quando
Uma sessão real abre com a barra, o dock amplia/abre/foca apps, o menu não fica coberto pelo dock,
e `check-session.sh` não mostra erros de config.
