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
import {
  run,
  focused,
  panes,
  terminals,
  keys,
  shared,
  nextCommand,
} from "herdr";

const MOD = "smart-splits-backend-herdr";

const COMMANDS = {
  left: { direction: "left" },
  down: { direction: "down" },
  up: { direction: "up" },
  right: { direction: "right" },
  "resize-left": { direction: "left", resize: true },
  "resize-down": { direction: "down", resize: true },
  "resize-up": { direction: "up", resize: true },
  "resize-right": { direction: "right", resize: true },
};

function keyFor(command) {
  const bindings = keys().filter((b) => b.action === `${MOD}.${command}`);
  for (const section of ["terminal", `layout:${shared("layout")}`, "global"]) {
    const binding = bindings.find((b) => b.section === section);
    if (binding) return binding.keys;
  }
  return null;
}

// run() applies after it returns, so wait briefly before reading focus again.
const SETTLE_MS = 16;

function isNeovim(program) {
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
  if (key && terminal) run("terminal.send_key", { keys: key, terminal });
}

export default class SmartSplitsBackend extends View {
  init(_props, cx) {
    cx.spawn(async (cx) => {
      for (;;) {
        const command = await nextCommand();
        if (Object.hasOwn(COMMANDS, command)) {
          await this.handle(command, cx);
        }
      }
    });
  }

  async handle(command, cx) {
    const { direction, resize } = COMMANDS[command];
    const key = keyFor(command);
    const focus = focused();
    if (!focus) return;

    const passThrough = () => sendKey(key, focus.terminal);

    // Neovim, or a layout terminal block (pane commands fail there).
    if (!focus.pane || isNeovim(focusedProgram(focus))) return passThrough();

    if (resize) return this.resize(direction, focus, passThrough);
    return this.move(direction, focus, passThrough, cx);
  }

  resize(direction, focus, passThrough) {
    // A lone pane has nothing to resize against.
    const alone = panes().filter((p) => p.tab === focus.tab).length < 2;
    if (alone) return passThrough();
    run("pane.resize", { direction });
  }

  async move(direction, focus, passThrough, cx) {
    run("pane.go", { direction });
    await new Promise((resolve) => cx.timer.after(SETTLE_MS, () => resolve()));
    if (focused()?.pane === focus.pane) passThrough();
  }

  render() {
    return div().id(MOD).w(0).h(0);
  }
}
