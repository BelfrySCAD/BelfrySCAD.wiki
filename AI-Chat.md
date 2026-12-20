# AI Chat

A chat assistant that can read your installed libraries and open scripts, look at the rendered viewport, measure the geometry, read the console, and propose edits — which you review as a diff before anything changes.

Open it with **Window ▸ Show AI Chat**. It is hidden by default and tabbed with Animate and Customizer.

**Nothing is ever written to disk unprompted.** Proposals are queued for your approval; accepted edits land as one undo step you can take straight back.

<img src="images/ai-chat.png" width="360" align="right">

The two dropdowns at the top pick the **provider** and the
[permission mode](#permission-modes); **Clear** starts a fresh conversation.

What makes the answer above useful is that it is not guessing from the text:
it read the script, found `hemi_r` and `hemi_rows` in the `[Skirt]` section,
and worked out the count from `panels` — then, when asked, made the edit and
re-rendered, reporting what it changed and how long the render took.

<br clear="right">

---

## Quick start: step by step

You need **one** way to reach an AI model. A subscription to a chat *website* (claude.ai, chatgpt.com) is **not** an API key: the website and the API are billed separately. The one exception is Claude, whose command-line tool can use a Claude Pro or Max subscription.

Open **Edit ▸ Preferences** (on macOS, in the **BelfrySCAD** menu, or ⌘,) and choose the **AI** tab. The steps for whichever service you pick are shown right there, with links; **Help ▸ AI Chat Setup Guide** opens this page.

### Claude, with a Pro or Max subscription (no API key)

1. Install the [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code/setup).
2. In a terminal, run `claude` once and sign in with your Claude account.
3. In **Preferences ▸ AI**, choose **Service: Claude (Anthropic)**. The line under the fields should say *Will connect through the Claude CLI*. Leave **Model** empty to use the CLI's default.
4. Press **Test**. You should see *✓ Connected through the Claude CLI*.

### Claude, with an API key

1. Create a key at [console.anthropic.com](https://console.anthropic.com/settings/keys). API use is billed pay-as-you-go, separately from any claude.ai subscription, so the account needs credit.
2. In **Preferences ▸ AI**, choose **Service: Claude (Anthropic)** and paste the key into **API key**.
3. Press **Fetch** and pick a model from the list.
4. Press **Test**. You should see *✓ Connected: … answered, and can use tools*.

If the Claude CLI is also installed, it is used first; the line under the fields says which way BelfrySCAD will connect.

### ChatGPT (OpenAI), Gemini (Google AI) or Kimi (Moonshot)

1. Create an API key: [OpenAI](https://platform.openai.com/api-keys) (billed separately from a ChatGPT subscription), [Google AI Studio](https://aistudio.google.com/apikey) (free tier available), or [Moonshot](https://platform.moonshot.ai/console/api-keys).
2. Choose the matching **Service** and paste the key into **API key**. Leave **Base URL** as it is.
3. Press **Fetch** and pick a model.
4. Press **Test**.

### Ollama: free, on your own computer

1. Install [Ollama](https://ollama.com/download) and start it.
2. Download a model that can use tools, e.g. `ollama pull qwen3`.
3. Choose **Service: Ollama (local)**, press **Fetch**, pick the model, then **Test**.

Nothing leaves your computer, but a local model is much slower than a hosted one.

### GitHub Copilot

1. Install GitHub's CLI: `npm install -g @github/copilot` (or `brew install copilot-cli`).
2. In a terminal, run `copilot login` once.
3. Choose **Service: GitHub Copilot (CLI)** and press **Test**.

### Any other OpenAI-protocol server

Choose **Service: Custom (OpenAI-protocol)**, set its **Base URL** (usually ending in `/v1`) and **API key**, press **Fetch**, pick a model, then **Test**.

### When Test fails

| Message | What to do |
|---|---|
| *refused the API key (401)* | Paste the key again in full; check the account has API access and credit. |
| *Not found (404)* | The model name is wrong: press **Fetch** and pick one from the list. |
| *too many requests or no credit left (429)* | Add credit to the account, or wait a minute. |
| *can't use tools* | Pick another model; the chat needs one that can call tools. |
| *Couldn't reach …* | Check the Base URL, and for Ollama that it is running. |
| *The Claude CLI failed* | Run `claude` in a terminal and sign in. |

Then open the chat with **View ▸ Show AI Chat**.

---

## Setting up a provider

**Preferences ▸ AI** has a **Service** dropdown of known providers — Claude, ChatGPT, Gemma/Gemini, Kimi, Ollama, GitHub Copilot and Custom.

Base URL, model and API key are stored **per service**, so you can configure several and switch between them without re-entering anything. The form follows the service: **Ollama** hides the API key field (a local server has no auth), and **GitHub Copilot** hides key, Base URL and Fetch alike — it reaches GitHub through its own CLI, so none of them apply.

**API keys go to the OS keychain**, never into the settings file. If the machine has no working keychain backend, it degrades to "no key set" rather than breaking.

### Model selection

The Model field is an editable combo with a **Fetch** button that lists the server's models.

Models **without tool support are omitted entirely**, because the pane always sends tools and such a model fails the whole request rather than merely working less well. Where capabilities are known, entries that can also use `view_viewport` are marked `(vision)` — display only; the real id is what gets saved.

For servers that report neither endpoint, the field stays free text.

### Reaching Claude

Three routes are tried in order, so a key is often unnecessary:

1. **`ANTHROPIC_API_KEY`** in the environment
2. **A `claude` CLI** — run as a persistent coprocess. It carries its own subscription login, so this needs **no API key at all**
3. **A key entered in Preferences**

On the CLI route, BelfrySCAD hosts a small local MCP server so the CLI sees exactly BelfrySCAD's own tools. The CLI's own `Read`/`Write`/`Edit`/`Bash` are explicitly disallowed — they can't see unsaved editor buffers, and writing would bypass the review dialog entirely.

### GitHub Copilot

Copilot runs **only** through the `copilot` CLI, which signs in with your existing GitHub account — there is no API key to enter.

```bash
brew install copilot-cli          # or: npm install -g @github/copilot
copilot login
```

Each turn is its own `copilot -p` process, chained by session id, so the conversation carries across turns even though nothing stays resident between them.

BelfrySCAD passes its MCP server inline for the session, leaving your own `~/.copilot/mcp-config.json` untouched, and restricts the model to BelfrySCAD's tools with an allowlist. Copilot's own `bash`, `create` and `edit` — and the bundled GitHub MCP tools — are not merely denied but **absent** from what the model is offered.

> **Two tools are named `copilot`.** AWS ships one for ECS deployment, and on a machine with both, whichever comes first on `PATH` wins — `gh copilot` itself gets this wrong. BelfrySCAD asks the binary its version and refuses anything that isn't GitHub's, so it can't silently launch the wrong tool. If yours isn't being found, point at it directly (below).

### When a CLI isn't on your PATH

For Claude and Copilot, **Preferences ▸ AI** shows a **Claude CLI** / **Copilot CLI** row with a **Choose…** button, and a line saying which binary will actually be used:

```
Copilot CLI:  [/opt/homebrew/bin/copilot          ] [Choose…]
              Using /opt/homebrew/bin/copilot
```

A path set here wins over `PATH`, which matters when several installs exist. It is checked rather than trusted: one that has been moved, deleted or left non-executable falls back to `PATH` and says so, instead of failing later with an error from inside the CLI.

### Local models (Ollama)

- Set Base URL to `http://localhost:11434` — a URL with no path gets `/v1` appended for you
- There is no API key field for Ollama; a local server needs none
- Pick a model with the **`tools`** capability

Verified end to end, including multi-round tool calling and the propose/review flow.

Two caveats worth knowing:

- **Tool capability is necessary but not sufficient.** Some small tool-capable models answer in prose instead of emitting a tool call.
- **Local inference can be slow enough to look hung.** On one 16 GB M1, a library-listing turn against a 9B Q4 model spent 66 s before the tool call appeared and another 38 s before the reply started streaming. That's one data point on one machine, not a general figure — but it's why there's a live elapsed-seconds counter.

---

## Permission modes

A dropdown beside the provider, mirroring Claude Code's. **Only proposals are gated** — reads, renders and measurements can't damage anything.

| Mode | Changes | Scheduled follow-ups |
|---|---|---|
| **Plan** | Refused; the model describes them in prose instead | capped |
| **Manual** *(default)* | Every change reviewed as a diff | capped |
| **Accept Edits** | Applied immediately | capped |
| **Auto** | Applied immediately | **uncapped — may loop unattended** |

Applied-immediately changes still go through the normal edit path, so Undo takes them back like anything else.

---

## What it can do

| Tool | |
|---|---|
| `list_library_files` / `read_library_file` | Browse and read your installed OpenSCAD libraries |
| `search_library` | Grep the libraries by regex, returning `file:line` |
| `bosl2_docs` | Read the BOSL2 wiki — an entry, a topic, or a tutorial |
| `list_project_files` / `read_project_file` | Read the .scad files beside your open scripts |
| `list_open_scripts` / `read_open_script` | See your open tabs, **including unsaved edits** |
| `propose_script_replace` | Change one exact passage of a script |
| `list_parameters` / `propose_parameter_change` | Read and change Customizer values |
| `propose_script_edit` / `propose_new_script` | Suggest changes — reviewed, never applied directly |
| `view_viewport` | Look at a rendered image of the model |
| `describe_geometry` | Measure volume, area, bounding box, triangle count, genus |
| `check_geometry` | Judge whether the model is a sound, printable solid |
| `evaluate_expression` | Evaluate an expression in a script's own scope |
| `read_profile` | See where a profiled render spent its time |
| `debug_start` / `debug_resume` / `debug_state` / `debug_stop` | Drive the debugger |
| `read_console` | Read errors, warnings and `echo()` output |
| `render` | Render a script so it can be measured or looked at |
| `schedule_followup` | Ask to be prompted again later |
| `ask_user` | Put a question to you, with choices, rather than guessing |

Every path-accepting tool enforces two guards: **`.scad` files only**, and library reads must stay **inside the library directory**.

### Your own project files

A script that says `include <common.scad>` is including a file next to it — not a library, and not necessarily open in a tab. Until `read_project_file` existed, that file was simply unreadable, and the assistant would reason about what it *probably* contained.

`list_project_files` lists the `.scad` files alongside your open scripts; `read_project_file` reads one, using the path as the include statement writes it.

**What it can reach is bounded by what you've opened.** Only the folder trees of currently-open, saved scripts are readable, and only `.scad` files. Opening a file is the consent; a session with nothing saved has no project directory at all and the tools say so. A path like `../secrets.scad` is refused even though it ends in `.scad` — the extension check and the containment check are separate, and both must pass.

### Reading live

`read_open_script` and `list_open_scripts` report your buffers **as they are now**, not as they were when the turn started. Keep typing while the model thinks and it sees your current text.

This matters most for what happens next: because every editing tool resolves the script the same way, an anchored edit is matched against what you actually have, so a stale quote fails cleanly instead of being applied somewhere plausible.

### Asking what a value is

`evaluate_expression` evaluates an OpenSCAD expression in a script's own top-level scope — `len(pts)`, a function's result, whether a variable is what the model assumed. Everything the script defines is in scope, including anything it includes.

It works by running the script with an `echo()` appended, so the semantics are exactly OpenSCAD's rather than a second implementation that could drift. That also means it **costs about what a render costs**, and the temp file is written beside your script so relative includes still resolve.

### Driving the debugger

The model can run a script under the debugger and step through it: `debug_start` runs to the first stop, `debug_resume` steps (`into`, `over`, `out`, `to_child`) or continues, `debug_state` looks without moving, and `debug_stop` ends the session.

Each call **blocks until the session next comes to rest** — a breakpoint, an error, or the end of the run — and returns where it stopped, the call stack, and the variables in each frame. That is what makes "step and tell me where you are" one tool call instead of a poll loop. A long stretch between breakpoints therefore takes as long as the script does.

Breakpoints it asks for become **real gutter breakpoints in the editor**, so you can see where it chose to stop. They are *added* to yours rather than replacing them — silently removing a breakpoint you placed by hand would be a rude thing for a tool to do. With no breakpoints at all it stops at the first line and steps from there.

The script's own variables are listed before the `$` specials, since a frame carries nine or so of those and the list is capped.

A session always pauses at the script's first statement before honoring any breakpoint, the same as pressing Debug. When breakpoints are given, `debug_start` steps past that stop for you and says so, so asking for a breakpoint lands on it in one call.

Two things about stepping that look like bugs and are not. **Stepping is expression-level**, so `into` on a line like `tall = step_height(n);` stops *within that line's expression* first and stays on the same line — entering the function takes a second `into`. And **`to_child` is refused when no children are bound at that moment**: it would otherwise degrade silently into `continue`, running to the next breakpoint or off the end of the script while looking like a successful step. That is about the moment rather than the source — a call whose children are written right there in the script has none attached until the call itself is entered, so the refusal can name a line that visibly does have children.

Two limits worth knowing: only one session at a time, and a script that has **never been saved** can't hold breakpoints — they're matched per file path — so the tool says so rather than stopping nowhere. Sessions are told to stop when finished; a paused one holds the evaluator.

### Why is it slow?

`read_profile` reports where the last profiled render spent its time — the slowest call sites by *self* time, with file and line.

The model starts one itself with `render(profile=true)`, then a `when="render"` follow-up, then `read_profile`. **Design > Render with Profiling** does the same thing from the menu. An ordinary render isn't instrumented, so if there's nothing to read the tool says how to get one.

The headline splits the render in two — time **running the script** versus time **building geometry** — because they have opposite answers. If Manifold's CSG dominates, no amount of rewriting the script's logic will help; the fix is a simpler model. Percentages are of the script time only, since that's the one figure the per-call self times honestly add up against, and any share spent in top-level code outside a call is named too.

An AI-triggered profile does **not** pop the report window at you — it would arrive unannounced mid-conversation. The console notes that a profile is ready, and **Design > Show Profile Report…** opens it. Profiling from the menu still opens it immediately, as before.

### Searching the libraries

`search_library` takes a regular expression and returns `file:line` for each match, optionally narrowed to a subdirectory.

It exists because library files are big. Finding `cuboid()` in BOSL2 by reading the file that defines it costs 290 KB; the search returns the one line that matters in about a tenth of a second. The model is told to search first and read only when it needs the surrounding code.

### BOSL2 documentation

`bosl2_docs` reads [the BOSL2 wiki](https://github.com/BelfrySCAD/BOSL2/wiki) — the library's own reference, which is more than its source comments say and much cheaper to read than the file around them. Ask it for a name (`cuboid`, `rounded_prism`, `$slop`) and it returns that entry's usage, arguments and examples; a partial name returns candidates. Ask for a `topic` (`Attachable`, `Chamfers`) and it returns everything filed under it, or for a `tutorial` (`VNF`, `Attachment-Align`) and it returns the walkthrough.

Pages are fetched as raw markdown and cached under `~/.cache/BelfrySCAD` for a week, so repeated questions cost nothing and a stale cache still answers when the network is down. The same lookup backs the editor's **BOSL2 Documentation for '…'** right-click item — see [Code Editor](Code-Editor).

### Customizer parameters

`list_parameters` returns what the [Customizer](Customizer) pane shows — every parameter's current value, type, group, description, and whatever range or option list constrains it. It reads through the same code the pane builds its widgets from, so the two can't drift apart.

`propose_parameter_change` sets values. When a script already exposes what you're asking for, changing a parameter beats rewriting the code around it, and the model is told to prefer it.

Values are checked before anything is proposed: a number outside its slider's range, an option that isn't in the list, a vector of the wrong length and a boolean where a number belongs are all refused with the reason. Catching those here means you never review a diff that writes nonsense into your script.

**It edits the script**, because that's where the values live — top-level assignments. So it goes through the same review-and-accept path as any other change, and the diff touches only the assignment lines.

Like an anchored edit, the change is re-applied to the live buffer on accept rather than taken as finished text. The Customizer is the pane you're most likely to be adjusting while the model thinks, and this is what stops accepting its proposal from rolling your own slider back.

### Is it printable?

`describe_geometry` measures; **`check_geometry` judges**. It reports whether each part is a closed manifold solid, and separately whether the *merged mesh an export would write* is one — not the same question, since parts are unioned on the way out, and a model whose parts are each perfect can still produce a bad file.

It names holes (boundary edges), seams where three or more faces meet an edge, pinched vertices, disagreeing winding, and degenerate or duplicated faces. Zero-area faces are called out as harmless, since export strips them for you.

**It writes no file.** Previously the only way to see this verdict was to export and read the console.

### Seeing the model

`view_viewport` hands the model a PNG of the render. It can request a named view (`front`, `iso`, …) or explicit `azimuth`/`elevation`, plus `projection`, `axes` and `edges` overrides for that one image.

Every setting it touches is restored afterward, including on failure — an AI-requested image never disturbs your camera, and the visible viewport doesn't even flicker, since the grab is offscreen. The caption records what was used, because a model can't tell orthographic from perspective by eye.

Orthographic is far better for judging true proportions and alignment. One image from one arbitrary angle is a poor way to read a 3D shape — which is why engineering drawings use several.

### Measuring the model

`describe_geometry` reports volume, surface area, bounding box, triangle count and **genus** (through-holes), per part and overall, straight from Manifold.

This answers what neither the source nor a picture can: *is this one solid or three?* *does that hole actually go through?* *how big is it really?* And it needs no vision support at all.

### Triggering a render

Applying an edit renders by itself, so most of the time the model doesn't need to ask. `render` covers the rest: a script that hasn't been rendered yet, or one that changed some other way.

Rendering is asynchronous — `render` returns the moment it starts, not when it finishes. The result only exists a render later, so the model pairs it with a `when="render"` follow-up and reads the geometry, console and viewport in the turn that follows.

It renders the active tab unless given an `id` from `list_open_scripts`. That matters with more than one script open: the geometry, console and viewport all describe *the last render*, whichever tab it came from, so rendering a different script switches what all of them are talking about — and the tab you're looking at follows along, rather than the app showing you one script and the model reading another.

Until then, the geometry and console tools describe the *previous* render. They say so: while one is running they report that it's in progress and point at the follow-up, rather than claiming nothing has been rendered. The console's `Rendered successfully at HH:MM:SS` line is there so the model can tell which render it's looking at.

### Reading the console

`read_console` gives it the render's errors, warnings and `echo()` output — where a failed render explains itself, usually with a line number. Capped to the last 200 lines / 20 KB.

Pairs naturally with a `when="render"` follow-up: apply an edit, wait for the render, then read why it failed.

### Asking you a question

When the answer would change what it builds and it can't settle the matter
from the script, the geometry or the conversation, the model can ask —
`ask_user` opens a dialog with the choices it would otherwise have guessed
between.

Each question is its own tab (**←/→** between them). Radio buttons for
one-of, checkboxes where the choices combine, and a free-text field on
every question for the answer that wasn't on the list. Where the options
need more explaining than a line, they move to a narrow column and the
selected one's description fills a pane beside them, so you can read about
one without losing sight of the others.

Keyboard throughout: **Space** toggles, **↑/↓** within a question, **←/→**
between tabs, **Escape** cancels.

Two things worth knowing:

- **It doesn't block.** The model stops and waits; your answer arrives as
  an ordinary message, exactly as though you had typed it. So the
  transcript reads as a conversation afterwards, not as a form you filled
  in.
- **Dismissing cancels the turn.** Letting it continue would mean
  proceeding with the very guess the question existed to avoid. Clicking OK
  without choosing anything counts the same way — an empty form isn't an
  answer.

The dialog is modeless: you can orbit the viewport and read the script it's
asking about while it's open.

### Scheduled follow-ups

The model can ask to be prompted again after a delay (5 s – 1 h), or **as soon as the next render finishes**.

The render trigger is the one that pairs with an applied edit: change it, render, then look — by then the viewport image and the measurements both reflect the new model. It fires 5 s after the render lands, which is both enough time for the viewport to settle and a visible window in which you can cancel.

Three guardrails, because a model that can schedule itself can also loop forever against a paid API:

- A pending follow-up is **always visible and cancelable** in its own countdown bar
- At most **5 turns may chain** without you saying anything — any typed message resets the counter
- A due follow-up **waits** rather than interrupting a turn already in flight

**Auto** mode is the only one that lifts the cap. That is what makes it genuinely autonomous rather than just quieter.

---

## Sending it files

Drop a file onto the message box, or paste one. Before this, a dropped
image left its `file://` path as text — which looks like an attachment and
is nothing of the sort, since the model can't open it.

| | |
|---|---|
| **Images** (`.png`, `.jpg`, `.gif`, `.webp`) | Sent as an image, on every provider that has vision |
| **Text** (`.scad`, `.md`, `.csv`, `.json`, `.py`, `.txt`, …) | Contents inlined into the message |
| **Anything else** | Falls back to pasting the path |

Attachments appear as removable chips above the box and go with your next
message. The transcript shows a one-line summary of each rather than the
whole file, but the model receives all of it — files over 60,000 characters
are truncated so one can't swallow the context window.

Large images are scaled to 1568 px on the long edge first. Anthropic
resizes anything bigger anyway, so a full-size phone photo costs megabytes
of request for no extra detail.

**Why text files are inlined rather than attached.** No provider accepts
arbitrary bytes. Anthropic's own guidance for formats it can't parse is to
convert them to text and include the content, and inlining works
identically across all five services and both CLI transports instead of
needing a separate path for each.

**What can't be sent.** PDFs would work on Claude alone — OpenAI's file
inputs live in an API this app doesn't use, and Ollama has none. **Audio
isn't supported by Anthropic at all**, and elsewhere only by
audio-specific models. Binary CAD files (`.stl`, `.3mf`) mean nothing to
any of them; open one in a tab instead and let the model use
`view_viewport` and `describe_geometry`.

---

## Review before apply

Proposal tools never mutate anything. They compute a unified diff, queue it in the review bar, and log it to the transcript as a collapsible block.

Clicking **Accept** applies it through the same path an "Edit as…" save or a gizmo drag uses — one clean undo step, followed by a re-render. An accepted **new** script opens as an unsaved tab.

### Partial edits and anchoring

`propose_script_replace` changes one passage rather than the whole file. The model quotes the text it wants to replace, and that text must appear **exactly once** — an ambiguous quote is refused rather than resolved by picking the first match.

The anchor matters at *accept* time, not just when the change is proposed. The model reads your script as it was when the turn started, so if you keep typing while it thinks, a whole-file replacement would quietly revert you. An anchored change is instead re-found in the live buffer and only that span is rewritten — so your other edits survive. If the anchor has vanished or become ambiguous in the meantime, nothing is applied and the console says so.

---

## Using BelfrySCAD from other AI apps

*BelfrySCAD 1.115.0 and later.*

Claude Code, the Copilot CLI, an IDE agent or any other app that speaks MCP can use the same tools as the chat pane: read your open scripts (unsaved edits included), render, look at the viewport, measure, drive the debugger and propose edits.

1. Tick **Preferences ▸ AI ▸ Let other AI apps use BelfrySCAD's tools (MCP)**. It is off by default.
2. Click **Copy** next to the command shown under it, and run it once in a terminal:

   ```bash
   claude mcp add --transport http belfryscad http://127.0.0.1:47823/mcp --header "Authorization: Bearer <your token>"
   ```

   Other MCP clients take the same URL and header.
3. Keep BelfrySCAD open while you use it: the tools are there only while it runs.

What to expect:

- **It works on the window you are using.** Each call sees the active BelfrySCAD window as it is at that moment.
- **Edits still come to you for review.** A proposed change appears in the chat pane's review bar, and the pane's [permission mode](#permission-modes) decides whether it waits for you, applies at once, or is refused (Plan).
- **Two tools are left out:** asking you a question and scheduling a follow-up, which only make sense inside the pane's own conversation.
- **The command holds a secret token.** Requests without it are refused, so another program on your computer can't use the tools unless you give it the token. Don't share it.
- **Port in use?** Change **Port** in the same place, then run the new command.

## Reporting a problem: the traffic log

*BelfrySCAD 1.116.0 and later.*

When the chat misbehaves, the most useful thing for a bug report is a record of exactly what BelfrySCAD sent to the AI service and what came back. The traffic log keeps one.

1. Tick **Preferences ▸ AI ▸ Log AI traffic to a file (for bug reports)**. It is off by default.
2. Repeat whatever went wrong.
3. Click **Show File** to open the folder holding `ai-traffic.log`, and attach that file to your [bug report](https://github.com/BelfrySCAD/BelfrySCAD/issues/new/choose).
4. Untick the box when you are done.

What to expect:

- **It covers every provider**, the Claude and Copilot command-line tools included.
- **It never holds API keys.** Pictures are shortened to a note of their size.
- **It does hold your conversation**: your messages, the AI's replies and the scripts it read. Read it before attaching it if any of that is private.
- **It stays small.** Past 5 MB it starts again, keeping the previous file as `ai-traffic.1.log`.

## Notes

- **Snapshots are per turn.** The context — open scripts, console tail, viewport image — is captured on the GUI thread when you press send. An edit you make mid-turn isn't visible until the next one.
- The transcript renders Markdown, so tables, lists and fenced code come out formatted. A reply streams in as plain text and is re-rendered once complete.
- An **activity line** under the transcript shows what the pane is waiting on (`Thinking…`, `Looking through your libraries…`, `Preparing an edit…`) with a live elapsed count. With a slow local model this is the only thing distinguishing "slow" from "stuck".
- Raw tool names are kept out of the transcript deliberately — they're an implementation detail.
- **Clear** ends the conversation, and on the CLI transport ends its session too. Chat sessions don't outlive the app.
