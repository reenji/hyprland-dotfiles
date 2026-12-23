hl.config({
    input = {
        kb_layout    = "us",
        sensitivity  = 0,

        -- Focus as in KWin: only a click or a shortcut changes the active window.
        follow_mouse   = 2,
        focus_on_close = 2, -- on close, go back to the last used window
    },
    cursor = {
        no_warps = true, -- changing focus with the keyboard does not move the mouse
    },
})
