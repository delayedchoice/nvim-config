# Cheatsheet

Open with `<leader>hc` (Space h c). Close with `q`.
Forgot a key? `<leader>sk` searches all keymaps. Pause after a prefix for which-key.
Leader = Space. Local leader = `;`.

## Paredit (nvim-paredit, Clojure buffers)

### Slurp / barf (move a paren across a neighbour)
    >)   slurp forwards     (foo) bar   ->  (foo bar)
    <)   barf forwards      (foo bar)   ->  (foo) bar
    <(   slurp backwards    foo (bar)   ->  (foo bar)
    >(   barf backwards     (foo bar)   ->  foo (bar)

### Drag (swap with neighbour)
    >e  <e   element right / left
    >f  <f   form right / left
    >p  <p   key-value pair right / left

### Restructure
    ;@   splice: remove surrounding parens
    ;o   raise form (replace parent with form under cursor)
    ;O   raise element

### Motions
    W  B     next / previous element head
    E  gE    next / previous element tail
    (  )     parent form start / end
    T        top-level form head

### Text objects (use with d, y, c, v)
    af  if   around / inside form
    aF  iF   around / inside top-level form
    ae  ie   element
    e.g. daf = delete form, ciF = change inside top-level form
    vafo(    select a form, then o + ( to reach the enclosing form; af again selects it

## Collider keys (Clojure buffers, local leader `;`)
    ;.   silence the server          ;,   sound again (resume)
    ;u   undo last change            ;S   show the piece
    ;H   halt the session            ;lm  level meter / scope
    ;lv  Conjure log, vertical split ;K   docs for word under cursor
    ;X   clean slate: forget all defs + halt (two pieces at once? ;X, then eval ONE ns and (start!))
    ;ee  eval form   ;eb  eval buffer   ;er  eval root form

## Windows
    <leader>wm   zoom the current window (maximise); press again to restore
    <C-w>=       make all windows equal   <C-w>o  close all others

## Finding things
    <leader>sk   search keymaps
    <leader>sh   search help pages
    <leader>sg   grep text in project
    <leader>?    keymaps for current buffer
    :verbose nmap >)    where a key was defined

## My own
    jj   escape (insert mode)

<!-- Add your own notes below -->
