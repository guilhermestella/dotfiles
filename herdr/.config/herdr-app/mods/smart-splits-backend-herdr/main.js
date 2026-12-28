// smart-splits-backend-herdr: a herdr-app mod for smart-splits.nvim pane navigation and resizing.
//
// Bind in keys.json, "terminal" section:
//   "ctrl-h": "smart-splits-backend-herdr.left",
//   "ctrl-j": "smart-splits-backend-herdr.down",
//   "ctrl-k": "smart-splits-backend-herdr.up",
//   "ctrl-l": "smart-splits-backend-herdr.right",
//   "alt-left": "smart-splits-backend-herdr.resize-left",
//   "alt-down": "smart-splits-backend-herdr.resize-down",
//   "alt-up": "smart-splits-backend-herdr.resize-up",
//   "alt-right": "smart-splits-backend-herdr.resize-right"
//
// Neovim/Vim gets the key itself. Otherwise the mod moves or resizes the pane,
// and sends the key back to the terminal when there is nothing to act on.
//
// The mod only receives keys while the shown layout contains its block.
import { View, div } from "gpui-kit";
import { run, focused, panes, terminals, nextCommand } from "herdr";

const COMMANDS = {
  left: { key: "ctrl-h", direction: "left" },
  down: { key: "ctrl-j", direction: "down" },
  up: { key: "ctrl-k", direction: "up" },
  right: { key: "ctrl-l", direction: "right" },
  "resize-left": { key: "alt-left", direction: "left", resize: true },
  "resize-down": { key: "alt-down", direction: "down", resize: true },
  "resize-up": { key: "alt-up", direction: "up", resize: true },
  "resize-right": { key: "alt-right", direction: "right", resize: true },
};

// run() applies after it returns, so wait briefly before reading focus again.
const SETTLE_MS = 16;

function isNeovimProgram(program) {
  const key = String(program?.key ?? "").toLowerCase();
  const name = String(program?.name ?? "").toLowerCase();
  return (
    ["nvim", "vim"].includes(key) ||
    ["neovim", "nvim", "vim", "gvim"].includes(name)
  );
}

// Look up the terminal itself, so layout terminal blocks are covered too.
function focusedProgram(focus) {
  const terminal = terminals().find((t) => t.address === focus.terminal);
  if (terminal?.program) return terminal.program;
  return panes().find((p) => p.pane === focus.pane)?.program;
}

function sendKey(key, terminal) {
  // Mod panes have no terminal.
  if (terminal) run("terminal.send_key", { keys: key, terminal });
}

export default class SmartSplitsBackend extends View {
  init(_props, cx) {
    cx.spawn(async (cx) => {
      for (;;) {
        const command = await nextCommand();
        if (Object.hasOwn(COMMANDS, command)) {
          await this.handle(COMMANDS[command], cx);
        }
      }
    });
  }

  async handle({ key, direction, resize }, cx) {
    const focus = focused();
    if (!focus) return;

    // Neovim, or a layout terminal block (pane commands fail there).
    if (!focus.pane || isNeovimProgram(focusedProgram(focus))) {
      sendKey(key, focus.terminal);
      return;
    }

    if (resize) {
      // A lone pane has nothing to resize against.
      if (panes().filter((p) => p.tab === focus.tab).length < 2) {
        sendKey(key, focus.terminal);
      } else {
        run("pane.resize", { direction });
      }
      return;
    }

    run("pane.go", { direction });
    await new Promise((resolve) => cx.timer.after(SETTLE_MS, () => resolve()));

    if (focused()?.pane === focus.pane) {
      sendKey(key, focus.terminal);
    }
  }

  render() {
    return div().id("smart-splits-backend-herdr").w(0).h(0);
  }
}
