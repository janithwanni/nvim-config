# Neovim Guide for New Interns

This guide explains the editor setup in this folder (`~/.config/nvim`) and how to use
the features that were added or fixed. You do **not** need to know how the config
works to use it — read the first two sections, then use the cheat sheets.

> **Leader key:** everywhere below, `<leader>` means the **Space** bar.
> So `<leader>ff` = press `Space`, then `f`, then `f`.
>
> **Forgot a key?** Press `<leader>sk` and type what you want to do (see
> [Finding keys you forgot](#finding-keys-you-forgot)).

---

## 1. First start (do this once)

1. Open a terminal and run:

   ```sh
   nvim
   ```

2. The first launch installs plugins, language servers, and tree-sitter parsers.
   Wait for it to finish, then quit (`:q`), and open Neovim again.

3. Check that everything is healthy:

   ```vim
   :checkhealth
   :Lazy
   :Mason
   ```

   `:Lazy` shows plugins. `:Mason` shows installed language servers/formatters.
   If something looks broken, run `:Lazy sync` and restart Neovim.

4. Basics, in case you are new to Vim:

   | Keys | What it does |
   |---|---|
   | `i` | start typing (insert mode) |
   | `Esc` | stop typing (normal mode) |
   | `:w` + Enter | save |
   | `:q` + Enter | quit |
   | `:wq` + Enter | save and quit |
   | `u` | undo |
   | `Ctrl-r` | redo |

---

## 2. Autocomplete (the popup while typing)

The completion engine is **blink.cmp**. It suggests words from:

- the language server (functions, variables, types),
- other words already in the file,
- file paths,
- snippets.

### How to use it

| Keys | What it does |
|---|---|
| just type | suggestions appear automatically |
| `Ctrl-Space` | open the suggestion menu manually |
| `Ctrl-n` / `Ctrl-p` | move down / up the list |
| `Ctrl-y` | accept the selected suggestion |
| `Ctrl-e` | close the menu |

While you move through the list, the **documentation** for the selected item
(signature, docstring) opens next to the menu after a short pause, like in
VS Code.

**Try it:** open a Python file and type `pri` — you should see `print`.
In an R file, type `mea` inside a chunk — you should see `mean`.

If nothing appears:

1. Make sure you are in **insert mode** (`i`).
2. Wait a second — the language server may still be starting.
3. Check `:LspInfo` (or `<leader>cl`) to see whether a server is attached.

---

## 3. Language intelligence (LSP)

These work in Python, R, Lua, Quarto, Markdown, JSON, YAML, shell, and more.
They are provided by language servers installed through Mason.

| Keys | What it does |
|---|---|
| `gd` | go to definition |
| `gr` | show all references |
| `gI` | go to implementation |
| `K` | show documentation/type of the thing under the cursor |
| `<leader>cr` | rename a symbol everywhere |
| `<leader>ca` | code actions (fixes, refactors, imports) |
| `<leader>co` | organize imports (Python) |
| `<leader>cf` | format the current file |
| `<leader>cd` | show the diagnostic for the current line |
| `[d` / `]d` | jump to previous / next error or warning |
| `<leader>xx` | open a list of all diagnostics (Trouble) |
| `<leader>cl` | show LSP information |
| `<leader>cp` | **peek** the definition in a floating window (you stay where you are) |
| `<leader>cP` | peek all references in a floating window |
| `<leader>uU` | turn the "N usages" counts on/off |

### Peek and usage counts

`<leader>cp` opens the definition in a floating window: a preview on the left,
a list of matches on the right. Read it, edit it in place, or press `Enter` on
a match to go there for real. `q` or `Esc` closes it and you are back where
you were. `<leader>cP` does the same for every place the symbol is used.

Above each function, method and class you will see a dimmed line such as
`󰌹 3 usages`. That is how many places in the project use it (the
definition itself is not counted). It comes from the language server, so it
may say `loading...` for a moment after you open a file. Counts are hidden in
Markdown and Quarto prose. Toggle them with `<leader>uU`.

### Scrollbar

The thin bar on the right edge of a window (when the file is longer than the
window) is a **scrollbar with marks**: it
shows where you are in the file, plus coloured ticks for errors/warnings, git
changes, and search matches. Glance at it to see whether a file has problems
further down.

### Error messages and fixes

Errors and warnings are underlined. Put the cursor on one and:

- press `K` to read the full message,
- press `<leader>ca` to see available fixes (for Python, Ruff offers
  "fix all auto-fixable problems" and "organize imports"),
- press `]d` to jump to the next problem.

### Formatting

Files are formatted **automatically when you save** (Python: Ruff, R: Air,
Quarto/Markdown: injected formatters). You can also format manually with
`<leader>cf`.

### Colour swatches

Hex colour codes such as `#ff8800` or `#f80` are shown with that colour as
their background, in any file type, so you can see the colour without leaving
the editor.

---

## 4. Working with projects that have multiple folders

Neovim finds the **root** of a project by looking for marker files. Supported
markers include:

- `.git`
- `pyproject.toml`
- `DESCRIPTION`, `renv.lock`, `*.Rproj` (R projects)
- `_quarto.yml`, `quarto.toml`
- `package.json`
- `Project.toml` (Julia)

This means opening `project-a/analysis.qmd` and `project-b/report.qmd` in the same
session keeps their files, search, and language servers separate — each uses its
own folder as the root.

### Moving around a project

| Keys | What it does |
|---|---|
| `<leader>ff` | find files in the current project |
| `<leader>sg` | search text in the current project (grep) |
| `<leader>sw` | search for the word under the cursor |
| `<leader>fb` | switch between open buffers (files) |
| `<leader>fp` | switch project folder (Snacks) |
| `<leader>fw` | switch **workspace** and restore its session |
| `<leader>fW` | add the project root of the current file as a workspace |
| `<leader>E` | open the file explorer (Snacks) |
| `<leader>e` | open the Oil file explorer as a floating window |
| `<leader>eq` | close the Oil explorer |
| `<leader>cs` | toggle the outline (functions, classes, headings in this file) |

In the file explorer: `Enter` opens, `-` goes to the parent folder, and normal
Vim keys work for navigation.

The status line also shows a **breadcrumb** (for example
`M.setup › create_user_command`): the function or class the cursor is in. It
appears in files that have a language server and hides in narrow windows.

### Workspaces: one Neovim, many projects

A **workspace** is a named project folder. You can keep working in a single
Neovim session and jump between projects instead of opening a terminal and a
new `nvim` for each one. Switching workspaces changes the project folder and
restores that workspace's open files, tabs, and window layout.

| Keys / commands | What it does |
|---|---|
| `<leader>fw` | pick a workspace (shows name + path) and switch to it |
| `<leader>fW` | add the project root of the current file as a workspace |
| `:WorkspacesAddDir ~/code/demo` | add **that folder** as a workspace (sub-folders are not added) |
| `:WorkspacesAddTree ~/code` | add every project sub-folder of `~/code` (bulk scan) |
| `:WorkspacesList` | list all registered workspaces |
| `:WorkspacesRemove name` | remove a workspace from the list |
| `:WorkspacesRename old new` | rename a workspace |
| `:WorkspacesClear` | empty the workspace list (saved sessions are kept) |

### Reopening where you left off

Run `nvim` with **no file names** inside a project folder and Neovim reopens
that folder's last session: the same files, tabs, splits and cursor positions,
like an IDE reopening its last workspace. The session is saved automatically
when you quit.

- If the folder has no saved session yet, you get the dashboard as usual.
- `nvim some-file.py` opens just that file and does not restore anything.
- Your home folder (`~`) is never restored, because it is not a project.
- To start fresh once, run `NVIM_NO_RESTORE=1 nvim`.

How switching behaves:

1. Before leaving, the current workspace's session is saved automatically
   (open buffers, tabs, and window layout).
2. Neovim changes to the selected project folder.
3. That workspace's saved session is restored. If it has no session yet, the
   dashboard appears instead of an empty buffer.
4. The session also saves again when you quit Neovim, so quitting and reopening
   works the same way.

On first use, common project locations are scanned for folders containing the
project markers listed above (`.git`, `DESCRIPTION`, `*.Rproj`, `_quarto.yml`,
`pyproject.toml`, `package.json`, etc.) and registered automatically. After
that the list is yours: add missing folders with `<leader>fW` or
`:WorkspacesAddDir <one folder>`, and remove ones you do not want. If a bulk
command filled the list with sub-folders (`.git`, `src`, `data`, ...), run
`:WorkspacesClear` and add the project roots you actually want.

### Multi-root workspaces (several folders, one entry)

If one project lives in several folders (analysis + shared scripts + paper),
group them into one named workspace:

| Command | What it does |
|---|---|
| `:MWAdd name path1 path2 ...` | create a group, or add folders to an existing one |
| `:MWList` | list groups and their folders (`*` marks the active one) |
| `:MWOpen name` | open a group (`:MWOpen` alone lets you pick) |
| `:MWRemove name` | delete a group and its session |
| `:MWRemoveRoot [path]` | drop one folder from a group (default: current folder) |
| `:MWCd [folder]` | within a group, change the working folder to another root |
| `:MWClear` | delete every group and its session files |

Groups appear in `<leader>fw` with a `[multi]` marker. Opening one changes the
folder to the group's **primary** folder (the first path added and still on
disk), restores all buffers from that group's own session, and saves the
session when you switch away or quit. `:MWCd` jumps to another folder of the
active group without changing which files are open — useful when you want the
project root, terminal, or grep to point at the paper folder instead of the
analysis folder. Single-folder workspaces and groups can be mixed in the same
picker. LSP still attaches per file/root; the group only groups buffers, tabs,
and layout.

Folders that no longer exist are skipped when a group opens (with a warning
listing them); `:MWRemoveRoot` removes them from the group for good.

> **Important:** a session restores files and layout, not unsaved text. Save
> modified buffers (`:wa`) before quitting if you want those edits on disk.
> Hidden buffers with unsaved changes are kept while Neovim is running, but are
> not written to the session file.

**Try it:** press `<leader>fw`, pick a project, open a file, then press
`<leader>fw` again and switch to another project. Switch back — your file and
layout should still be there.

---

## 5. Quarto / R Markdown workflow

This is the part that changed the most. Open a `.qmd` file normally.

### Writing

- Code chunks are recognised automatically (`{r}`, `{python}`, etc.).
- Inside a chunk you get **completion and diagnostics** for that language
  (for R chunks, R completion; for Python chunks, Python completion).
- The whole document is highlighted with tree-sitter.
- Inline `$…$` and block `$$…$$` LaTeX render as Unicode math in the buffer
  (`render-markdown.nvim`). Headings, pipe tables, bullets, checkboxes and
  code-fence labels are rendered the same way; the file text itself is never
  changed, so it stays selectable and diffable.
  The LaTeX rendering needs `latex2text` on `PATH`:
  `uv tool install pylatexenc` (already installed on this machine).
- Quarto/Pandoc constructs cannot be seen by tree-sitter, so Panache's semantic
  tokens colour them instead: `[@citation]`, `@fig-x` cross-references,
  `::: {.callout-note}` div classes, `{{< shortcodes >}}`, footnote refs and
  `{#id .cls}` attributes.
- `.Rmd`/`.rmd` files open as Quarto, with the same highlighting, chunks and
  preview support as `.qmd`.
- `\begin{equation}…\end{equation}` is plain text to the parser, so it is not
  rendered; wrap the body in `$$…$$` if you want it converted.
- `gcc` comments the current line (`gc` in visual mode for a selection).
  In Markdown/Quarto commenting is language-aware per line: prose and headings
  get `<!-- ... -->`, R/Python/Julia/Bash chunk lines get `#`, HTML chunks get
  `<!-- ... -->`, and code fences are left untouched so chunks stay valid.

### Navigation

| Keys | What it does |
|---|---|
| `]]` / `[[` | next / previous heading |
| `<leader>rn` | next code chunk (any language) |
| `<leader>rp` | previous code chunk (any language) |
| `<leader>qh` | pick a heading from a list (fuzzy search) |

### Preview and run

| Keys | What it does |
|---|---|
| `<leader>qp` | preview the document (Quarto) |
| `<leader>qP` | close the preview |
| `<leader>qa` | re-activate chunk features (rarely needed; chunks activate automatically) |
| `<leader>rr` | send the chunk under the cursor to the REPL (any language) |
| `<leader>ra` | send every chunk in the document, top to bottom |
| `<leader>ri` | insert a new chunk (pick the language) |

> **Note:** the Quarto preview needs the `quarto` command-line tool installed.
> It is already available on this machine; if not, install it from
> <https://quarto.org/docs/get-started/>.

### Chunk languages

R, Python, Julia, Bash, and HTML chunks are supported. If you use another
language, it will not have completion until its parser/server is installed.

---

## 6. Python workflow

| Keys | What it does |
|---|---|
| `<leader>cv` | choose a virtual environment for this project |
| `<leader>co` | organize imports |
| `<leader>ca` | Ruff fixes / refactors |
| `<leader>cf` | format with Ruff |
| `<leader>db` | toggle a debugger breakpoint |
| `<leader>dc` | start/continue debugging |
| `<leader>tt` | run the current test file (Neotest) |
| `<leader>tr` | run the test nearest the cursor |

Debugging uses `debugpy`; the adapter is installed automatically.
For tests, the adapter is **pytest** — write normal pytest tests and use the
Neotest keys above.

---

## 7. R workflow

- Language server: `r_language_server` + `air` (formatting).
- Completion works in `.R` files and inside Quarto R chunks.
- Formatting happens on save; `<leader>cf` also works.
- Tests use `testthat` through Neotest: `<leader>tt` / `<leader>tr`.

---

## 8. Other useful keys

### Finding keys you forgot

You do not have to memorise this guide. Neovim can show you the keys itself.

| Keys | What it does |
|---|---|
| `<leader>sk` | **search every keymap**: type a word such as `paragraph`, `outline` or `rename`, then `Enter` runs it |
| `<leader>?` | show the keys for the current file, including ones only some files have (code, markdown chunks) |
| `<leader>sC` | search every `:` command |
| `<leader>sh` | search Neovim's built-in help (try `scroll` or `motion`) |
| `<leader>s"` | show what is stored in each register (copies, deletes, macros) |

**Wait and look:** press `<leader>` and pause. After a moment a popup lists every
key that can come next, grouped by topic (`s` search, `c` code, `g` git, ...).
Press a letter to open a group, `Backspace` to go back, `Esc` to cancel. The same
popup appears after `g`, `z`, `]`, `[` and `"`.

### More keys

| Keys | What it does |
|---|---|
| `<leader>gg` | open Lazygit (requires being inside a git repository) |
| `<leader>P` | open pi in a floating terminal (project root) |
| `<leader>xt` | list all TODO/FIXME comments in the project |
| `<leader>qs` | restore the session for the current folder (open buffers/layout) |
| `<leader>z` | Zen mode (distraction-free writing) |
| `s` | Leap: jump to a character/word on screen (type 2 characters) |
| `S` | Leap to a match in another window |
| `gs` | Leap "visit": jump somewhere, do something, jump back |
| `gcc` | toggle comment on the current line |
| `gc` (visual) | toggle comment on the selection |
| `<leader>sy` | clipboard (yank) history: pick anything you copied earlier and paste it |

### Surround: quotes, brackets and tags

Add, change or remove the pair of characters **around** some text. All the keys
start with `gz` (`gs` is taken by Leap).

| Keys | What it does | Example |
|---|---|---|
| `gza` + motion + char | add a pair around the motion | on `word`, `gzaiw"` → `"word"` |
| select, then `gza` + char | wrap the selection | select `a, b`, `gza)` → `(a, b)` |
| `gzd` + char | delete the surrounding pair | inside `"word"`, `gzd"` → `word` |
| `gzr` + old + new | replace the pair | inside `'word'`, `gzr'"` → `"word"` |
| `gzf` / `gzF` | jump to the next / previous surrounding char | |
| `gzh` + char | briefly highlight the surrounding pair | |

`(`, `[`, `{` add spaces inside (`( word )`); `)`, `]`, `}` do not (`(word)`).
`t` means an HTML tag: `gzaiwt` asks for the tag name.

### Clipboard history

Everything you yank (copy) or delete goes into a history, including text
copied from other apps. That means you can paste something you copied a few
copies ago:

- `<leader>sy` opens the history in a picker; `Enter` pastes the selected entry.
- Right after pasting with `p`, press `[y` repeatedly to swap the pasted text
  for older entries in the history (`]y` goes back towards newer ones).
- `]p` / `[p` paste on the line below / above, matching the current indent.

### Git

`<leader>gg` opens Lazygit in a floating window. Inside Lazygit: `space`
stage/unstage, `c` commit, `P` push, `p` pull, `d` diff, `?` help, `q` close.

For hunk-level work from the editor: `<leader>ghs` stage hunk, `<leader>ghr`
reset hunk, `<leader>ghp` preview hunk, `<leader>ghd` diff this file,
`<leader>ghb` blame line, and `]h` / `[h` jump between hunks.

### Merge conflicts

When a merge or rebase stops with a conflict, open the file: each conflict is
coloured (your version in one colour, the incoming one in another). Put the
cursor inside a conflict and press:

| Keys | What it does |
|---|---|
| `co` | keep **o**urs (your current branch) |
| `ct` | keep **t**heirs (the incoming branch) |
| `cb` | keep **b**oth |
| `c0` | keep neither (delete the whole conflict) |
| `]x` / `[x` | jump to the next / previous conflict |
| `<leader>gx` | list every conflict in the project (quickfix list) |

These keys only exist in files that contain a conflict; everywhere else `c`
works as usual. When no conflicts are left, save, then stage and continue in
Lazygit (`<leader>gg`).

### Reviewing changes

Use these to review a whole set of changes instead of one hunk at a time. Each
one opens a new tab with a file list on the left and a side-by-side diff on the
right. `<tab>` / `<s-tab>` move to the next/previous file, and `q` closes the
review.

| Keys | What it does |
|---|---|
| `<leader>gv` | review all uncommitted changes, including edits made by pi |
| `<leader>gV` | review the current branch against `origin` (like a pull request) |
| `<leader>gH` | history of the current file: each commit shown as a diff |
| `<leader>gR` | history of the whole repository |
| `<leader>gd` | quick list of every changed hunk (picker) |

A typical loop after pi (or you) has changed code: `<leader>gv` → step through
the files → close with `q` → stage/commit in `<leader>gg`.

### Leap in one sentence

Press `s`, then type the first two characters of where you want to go; labels
appear on screen — press the label. It is much faster than scrolling.

### Reading with just the left hand

| Keys | What it does |
|---|---|
| `Ctrl-g` / `Ctrl-t` | next / previous paragraph, then centre the screen on it (`3 Ctrl-g` skips 3) |
| `Ctrl-f` / `Ctrl-b` | page down / up |
| `Ctrl-d` / `Ctrl-e` | half page down / nudge one line down |
| `<leader>vt` / `vc` / `vb` | cursor to top / centre / bottom of the screen |
| `s` + 2 chars | leap to anything visible |

---

## 9. How the config is organised (for the curious)

```text
~/.config/nvim/
├── init.lua                     -- entry point
├── lua/config/
│   ├── lazy.lua                 -- plugin manager setup
│   ├── options.lua              -- editor options + root markers
│   ├── keymaps.lua              -- custom keybindings
│   ├── autocmds.lua             -- automatic behaviour (format, spell, ...)
│   └── multiworkspaces.lua      -- multi-root workspace store + sessions
│   └── workspaces.lua           -- workspace list command fixes (clear, one-folder add)
└── lua/plugins/                 -- one file per plugin/feature
    ├── lspconfig.lua            -- language servers
    ├── blinkcomplete.lua        -- autocomplete
    ├── treesitter.lua           -- syntax highlighting, headings picker
    ├── quarto.lua               -- Quarto + R chunk LSPs
    ├── qol.lua                  -- tests, debugger, venv, pickers
    ├── workspaces.lua           -- project/workspace switching + sessions
    ├── pi.lua                   -- pi floating terminal + context bridge
    ├── dashboard.lua            -- pastel pixel-art dashboard + theme accents
    ├── explorer.lua             -- file explorers (Oil + Snacks)
    ├── review.lua               -- diffview + merge-conflict buttons
    ├── ide.lua                  -- surround/yank keys, usage counts, peek, scrollbar
    ├── session.lua              -- reopen the last session on plain `nvim`
    └── ...
```

You normally **do not** edit these files unless you want to change behaviour.
If you do, keep a backup and run `:checkhealth` afterwards.

---

## 10. Troubleshooting

| Problem | What to try |
|---|---|
| No autocomplete | `<leader>cl` to see if a server attached; wait a few seconds; `:LspRestart` |
| No syntax colours | `:TSUpdate`, then restart; check `:checkhealth treesitter` |
| No errors shown | Save the file; some servers check on save |
| Quarto preview does nothing | Run `quarto --version` in a terminal; make sure you are in a `.qmd` file |
| Chunk completion missing | `<leader>qa` to activate chunks; check the chunk language is supported |
| `<leader>fw` says there are no workspaces | Press `<leader>fW` to add the current project root, or run `:WorkspacesAddDir ~/your-project` (one folder) |
| Workspace list is full of `src`, `data`, `.git` … | `:WorkspacesClear`, then add project roots with `<leader>fW` or `:WorkspacesAddDir` |
| Workspace switch did not restore files | Save and quit once so the session is written; check `:WorkspacesList` and `:messages` |
| Lost unsaved edits after switching | Sessions do not store unsaved text — work with `:wa` or save before switching |
| Multi-root group missing from picker | Run `:MWList`; create it with `:MWAdd name path1 path2` |
| Group opens in the wrong folder | `:MWCd <folder>` to switch within the group, or `:MWRemoveRoot` the stale primary |
| `nvim` reopened old files I didn't want | Close them and quit (the new layout is saved), or start once with `NVIM_NO_RESTORE=1 nvim` |
| No "N usages" above functions | Needs a language server that supports references; `<leader>cl` to check; toggle with `<leader>uU` |
| Plugin errors after an update | `:Lazy sync`, then `:checkhealth` |
| Something is very broken | Quit Neovim, run `:Lazy restore` (needs the lock file), or ask a teammate |
| See recent errors | `:messages` |

### Handy commands

| Command | Purpose |
|---|---|
| `:Lazy` | plugin manager UI (`U` update, `S` sync, `X` clean) |
| `:Mason` | installed language servers and tools |
| `:LspInfo` | which servers are attached to this buffer |
| `:checkhealth` | overall diagnostics |
| `:TSUpdate` | update tree-sitter parsers |
| `:WorkspacesList` | list registered workspaces |
| `:WorkspacesAddDir <folder>` | add that one folder as a workspace |
| `:WorkspacesAddTree <folder>` | add every project sub-folder of a folder |
| `:WorkspacesClear` | empty the workspace list |
| `:MWAdd <name> <path...>` | create a multi-root workspace, or add folders to it |
| `:MWList` | list multi-root workspaces |
| `:MWOpen [name]` | open a multi-root workspace |
| `:MWCd [folder]` | switch folder inside the active group |
| `:MWRemoveRoot [path]` | drop one folder from a group |
| `:MWClear` | delete all multi-root workspaces |
| `:messages` | recent messages/errors |

---

## 11. Practice checklist

Work through this on your first day:

- [ ] Open a Python file, type `pri`, accept `print` with `Ctrl-y`.
- [ ] Introduce a typo, save, jump to it with `]d`, fix it with `<leader>ca`.
- [ ] Rename a variable with `<leader>cr`.
- [ ] Open a `.qmd` file, jump headings with `]]`, open `<leader>qh`.
- [ ] Inside an R chunk, type `mea` and accept `mean`.
- [ ] Press `<leader>qp` to preview the document.
- [ ] Use `<leader>ff` and `<leader>sg` to find a file and a word.
- [ ] Open `<leader>gg` in a git repository and stage a file.
- [ ] Press `s` and leap to a word on screen.
- [ ] Put the cursor on a word and press `gzaiw"` to wrap it in quotes, then `gzd"` to remove them.
- [ ] Yank three different lines, then use `<leader>sy` to paste the first one.
- [ ] On a function call, press `<leader>cp` to peek at its definition, then `q`.
- [ ] Press `<leader>sk`, type `outline`, and open the outline from the list.
- [ ] Quit Neovim inside a project, run `nvim` again, and check your files came back.

If any of these do not work, check `:messages` and `:LspInfo` first, then ask.
