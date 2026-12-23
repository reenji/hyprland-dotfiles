hl.config({
    input = {
        kb_layout    = "us",
        sensitivity  = 0,

        -- Foco como no KWin: só clique ou atalho troca a janela ativa.
        follow_mouse   = 2,
        focus_on_close = 2, -- ao fechar, volta para a última janela usada
    },
    cursor = {
        no_warps = true, -- mudar o foco pelo teclado não move o mouse
    },
})
