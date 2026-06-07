# Honda Accord (7th Gen, 2003–2007) Shop Manual — Modernized

This is the official Honda **Electronic Shop Manual (ESM)** for the **7th generation Honda Accord (2003–2007)**, modified so it runs in modern web browsers (Chrome, Edge, Firefox, etc.) instead of requiring Internet Explorer 5+ as originally designed.

It contains the full shop manual: specifications, maintenance schedules, repair procedures, wiring diagrams, DTC troubleshooting, and the body repair manual — all browsable through the original Honda viewer interface (model/year selector, system/component tree, keyword search).

## Why this exists

The original ESM is an old IE-only web app: it relies on legacy, non-standard browser behaviors (e.g. frames being addressable by their `id` instead of `name`, `document.all`, etc.) that modern browsers no longer support. Opening the original files directly would just show a blank "Now loading..." screen.

This version patches those compatibility issues so the manual runs correctly in any current browser, served from a small local web server (it needs to be served over `http://`, not opened directly as a `file://` page, because modern browsers restrict cookies and cross-frame access for local files).

## How to run it

### Easiest way (Windows)

Just double-click **[`Open Shop Manual.vbs`](Open%20Shop%20Manual.vbs)**.

It will automatically:
1. Start a small local web server in the background (if it isn't already running)
2. Wait for it to come up
3. Open the manual in your default browser

That's it — no installation required. The server keeps running in the background afterwards, so opening the manual again later is instant.

### Manual way (any OS with PowerShell, or for troubleshooting)

1. Start the local server:
   ```
   powershell -ExecutionPolicy Bypass -File "serve.ps1"
   ```
   (Optionally pass `-Port <number>` to use a different port; default is `8743`.)
2. Open your browser and go to:
   ```
   http://localhost:8743/esm7gen/HONDAESM.HTML
   ```

> **Note:** The manual must be accessed over `http://localhost:...`. Opening `HONDAESM.HTML` directly by double-clicking it (i.e. as a `file://` URL) will not work correctly in modern browsers.

## Using the manual

- **Model / Model Code** — choose your Accord's model year and chassis code (e.g. `CL7`, `CM2`, `CN1`...) at the top of the left panel.
- **Individual Search** — pick **Shop Manual** or **Body Repair Manual**. This loads the system/component tree below.
- **System/Component Selection** — browse the category tree (Engine, Brakes, Suspension, DTC Troubleshooting, etc.). Selecting a category and clicking the search (magnifying glass) icon loads matching articles into the right-hand pane.
- **Keyword Input** — type a keyword and search to filter results.
- **Language Selection** — choose the manual's display language (English by default).

## Project structure

```
Accord_ESM/
├── Open Shop Manual.vbs          ← double-click this to launch everything
├── serve.ps1                     ← local static file server (PowerShell)
├── README.md
└── Accord_esm7gen_2003_2007/
    └── esm7gen/
        ├── HONDAESM.HTML         ← main entry point / frameset
        ├── _COM/                 ← shared title bar, language data, scripts, styles
        └── en/                   ← English manual content (HTML pages, images, scripts, CSS)
```

## Compatibility fixes applied

For anyone curious what was changed to make this run on modern browsers (relative to the original Honda-distributed files):

1. **Frame naming** — `HONDAESM.HTML`'s `<frame>`/`<frameset>` elements only had `id` attributes. Old IE created global window references (`window.F10`, `window.F11`, `window.F12`, …) from `id` alone; modern browsers only do this for the `name` attribute. Added matching `name` attributes so the navigation code (`F10.location = ...`, `parent.F12.location = ...`, etc.) works.
2. **Iframe naming mismatch** — the system/component tree `<iframe>` in `ESMSELCT.HTML` had `id="iframeTree"` but `name="SelTree"`; the script references it as `document.iframeTree`, which (in modern browsers) resolves via `name`, not `id`. Fixed the `name` to match.
3. **`document.all` → `document.getElementById`**, removed hard-coded "Internet Explorer only" environment checks, and other small modernizations (these were already partially done before this round of fixes — see the diffs in the `.bak`/`.old` style edits if present in history).
4. **Startup re-initialization bug** — `HONDAESM.HTML` sets a cookie (`EsmStart=true`) on first load. On any subsequent load (reload, browser back/forward, reopening from history) the startup script took a branch that assumed it might be running inside a sub-frame (`document.ESM = parent.document.ESM`). Since this page is *always* the top-level window, that assumption is wrong and left the app's global state (`gESM`) `undefined`, breaking everything ("Now loading..." forever). This bug was always latent in the original code — it likely never surfaced under old IE because opening a local `file://` page produces an empty `document.referrer`, which happened to route around the bug. Serving the manual over HTTP (required for modern browsers) exposes a non-empty referrer on subsequent navigations and triggers it. Fixed by also checking that the window is the top-level window before taking that branch.

## Disclaimer

This repository is for personal/archival use of a manual for a vehicle the uploader owns. All shop manual content remains the copyright of Honda Motor Co., Ltd. No content has been altered — only the surrounding viewer code was patched for browser compatibility.
