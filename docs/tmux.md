# tmux cheat sheet

tmux keeps your shells running when the terminal closes or an SSH connection drops.
A **session** holds **windows** (tabs), and a window holds **panes** (splits).

**Prefix** means: press Ctrl-b, let go, then press the next key.

## Learn these first

| Keys | Action |
|---|---|
| `t work` | Open or rejoin the session "work" (our alias) |
| Prefix `d` | Detach: everything keeps running |
| Prefix `\|` / `-` | Split side by side / top and bottom |
| Prefix arrow | Move between panes (or click) |
| Prefix `z` | Zoom a pane to full size and back |
| Prefix `c` | New window |
| Prefix `1`-`9` | Go to a window |
| Prefix `?` | List every key |

## Then these

| Keys | Action |
|---|---|
| Prefix `s` | Pick a session |
| Prefix `,` / `$` | Rename the window / session |
| Prefix `x` | Close the pane |
| Prefix `[` | Scroll and search: `/` to search, `q` to leave |
| Prefix `S` | Type into every pane at once. The bar shows SYNC; press again to stop |
| Prefix `r` | Reload the config |

Dragging with the mouse copies to the macOS clipboard.

## On a server

Run `tmux new -A -s work` on the **server** before a long job. If the connection drops, log in again and run the same command. Servers won't have this config: there, splits are Prefix `%` and `"`.
