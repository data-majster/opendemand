# Demo video production kit (60-90 s)

Date: 2026-10-18. Purpose: one 60-90 second LinkedIn clip that shows the real OpenDemand workflow on synthetic data. The clip is enhanced through the local Kinocut MCP and reviewed by a human before any publication.

## Pipeline (verified on this Mac on 2026-10-18)

1. **Record**: `ffmpeg` with the `avfoundation` screen device. Tested: a 5 s capture produced a 4.97 s file at 3456x2234 with the cursor visible.
2. **Enhance**: the local `mcp-video` (Kinocut) MCP. Tested on a real capture: `video_export` (mov to mp4) and `video_trim` both succeeded.
3. **QC**: `ffprobe` plus `video_export_frames` stills, then a human review gate. Kinocut rules forbid publishing without QC and a human gate.

Capture alternatives, also tested:

- `screencapture -x -k -D1 -v -V120 raw.mov` works without extra tools, but drops idle frames: a 6 s wall-time capture produced a 2.27 s file. Use it only when the screen changes constantly.
- OBS Studio 32.2.2 is installed. Its `obs-mcp` control path needs setup (see Open items).
- The `playwright` and `kilo-playwright` MCP servers expose no video tools; they cannot record the Tauri desktop app.

## Before recording (about 10 minutes)

- Do Not Disturb ON. Close chat and mail windows. Hide personal files from the desktop.
- Plug in power. Fixed display scaling; no resolution changes during the shoot.
- Fresh demo workspace (for example `demo-linkedin`). Synthetic data only.
- Copy `examples/quickstart/first-import.csv` and `weekly-update.csv` to `~/Desktop/od-demo/`.
- Open the app (installed v0.5.3 or a dev build), position the window top-left, keep one size for the whole clip.
- Rehearse the full click path once without recording.

## Shot list (target 75 s, record about 120 s and trim)

| # | Time | Screen | Action | Title overlay |
|---|------|--------|--------|---------------|
| 1 | 0:00-0:08 | Home | Open the demo workspace | 1/5 Workspace |
| 2 | 0:08-0:22 | Guided import | Open `first-import.csv`, confirm mapping, Import | 2/5 Import CSV/XLSX |
| 3 | 0:22-0:38 | Forecast dialog, run progress, series chart | Generate forecast, choose the imputation option, open a series | 3/5 Forecast |
| 4 | 0:38-0:52 | Series view | Edit one week, set the reason, watch the chart update | 4/5 Adjust plan |
| 5 | 0:52-1:05 | Compare runs | Scroll through the changed weeks | 5/5 Compare |
| 6 | 1:05-1:15 | Export | Save CSV and XLSX, show the saved file | Export: CSV + XLSX |

LinkedIn autoplays muted. Titles must carry the story; the recording needs no voice.

## Record (exact commands)

```bash
T=~/Desktop/od-demo
mkdir -p "$T"
# Screen device index: verify once with
ffmpeg -f avfoundation -list_devices true -i ""
# On this Mac "1" is Capture screen 0.
ffmpeg -f avfoundation -framerate 30 -capture_cursor 1 \
  -i "1:none" -t 120 \
  -c:v libx264 -preset veryfast -crf 18 -profile:v high -level 5.2 \
  -pix_fmt yuv420p -video_track_timescale 30000 "$T/raw.mov"
```

- Verified on 2026-10-18: exit 0, 3456x2234, an exact 3.97 s file for `-t 4`, about 255 KB.
- Informational stderr lines about pixel-format fallback and `NSKVONotifying` are normal on this Mac; the command still exits 0.
- Substituting `1:0` records the built-in microphone together with the screen (optional voice-over; verify the audio index with the device list command).
- Start the command, wait 3 seconds, then begin the clicks.
- Quick alternative: `screencapture -x -k -D1 -v -V120 "$T/raw.mov"` (idle frames are dropped).

## Enhance with Kinocut MCP (tested tool set)

1. `video_info` on `raw.mov`; pick exact in and out points.
2. `video_trim {input_path, start, end, accurate: true, output_path}` - cut to about 75 s.
3. `video_crop` or `video_resize` to the target frame, for example 1920x1080 or 1080x1080.
4. Six title overlays: `video_add_text {input_path, text, position, size, start_time, duration, shadow}` per title, or one `video_add_texts` pass. `video_text_animated` offers fade and typewriter variants.
5. Optional music: `video_add_audio {mix: true, fade_in, fade_out}`. Royalty-free tracks only.
6. `video_export {input_path, quality: "high", format: "mp4"}` - publish-ready file.
7. Human review gate, then publication. Never publish without the gate.

## QC checklist

- `ffprobe` shows 60-90 s, the chosen resolution, and the intended audio track.
- `video_export_frames` gives 3-6 stills; check title placement, legibility, and that no personal window, notification, or file name is visible in any frame.
- Watch the clip once at normal speed before publishing.

## Open items (need explicit approval)

- **obs-mcp** (`royshil/obs-mcp`, 146 stars): precise MCP-driven start and stop of recording. Requires enabling the OBS WebSocket server (password) and adding an MCP server entry to the Kilo configuration. OBS 32.2.2 is installed.
- **Whisper** is missing, so Kinocut auto-captions are unavailable. Manual titles cover the clip; install only if wanted.
- Exact app window size stays manual (macOS scripting would need accessibility permissions and stays fragile).

## Result: first automated recording (2026-10-18)

Delivered: `~/Desktop/od-demo/opendemand-demo-75s.mp4` - 75.0 s, 1920x1080, 30 fps, about 3 MB, no audio. The owner did not click anything; the whole workflow was driven by scripts.

How it ran:

- The released v0.5.3 app ran from the extracted preview bundle on an isolated HOME (`od-demo-home`) with `OPENDEMAND_ENGINE` pointing at the bundled engine, so no real workspace or user data was touched. Direct binary launches need that environment override; without it the app falls back to the dev engine path and fails.
- UI control: a small PyObjC accessibility client (`ax.py` in the Kilo temp dir) found elements by name, scrolled them into view, moved the real cursor, and clicked. Dropdowns were set by focus plus arrow keys; text fields by clicking and typing; file dialogs by Cmd+Shift+G plus a path.
- The full flow ran scripted: create workspace, guided import with mapping and saved configuration, forecast, one manual override, second import, second forecast, run comparison, CSV export, XLSX export. Each critical step was verified by waiting for its on-screen confirmation before the next action.
- Recording: `ffmpeg` avfoundation, full screen, cursor visible, `-t 200`, allowed to finish naturally (killing it early leaves an unfinalized file without a moov atom). Take 7 was the clean run.
- Editing through Kinocut MCP: `video_trim` (2-122 s), `video_crop` to the window (0,50,3456,1944), `video_speed` 1.6x (75 s), `video_resize` to 1920x1080, then a single ffmpeg overlay pass for nine lower-third chapter bars, then `video_export` (quality high) for delivery.
- The installed ffmpeg build has no `drawtext` or `subtitles` filters, so Kinocut text tools cannot burn titles here. The bars were rendered as PNGs with `pango-view` and composited with the `overlay` filter instead. Reinstalling Homebrew ffmpeg would restore the built-in text path.

Still manual: watching the clip and approving it for publication (the human gate), plus any spoken narration or music if wanted.

## Evidence (disposable, in the Kilo temp directory)

- `od-rec-test/test.mov` - 3 s `screencapture` sample; `t6.mov` - 6 s wall time but a 2.27 s file (idle frames dropped).
- `od-rec-test/ff5.mov` - 5 s first `ffmpeg` sample, 4.97 s file.
- `od-rec-test/kit-native.mov` - the final `ffmpeg` command, exit 0, 3.97 s for `-t 4`, 3456x2234.
- `od-rec-test/kit-final.mov` - the same command with a live 1920x1242 scale (optional lighter variant).
- `od-rec-test/test-export.mp4`, `test-trim.mp4` - Kinocut export and trim over a real capture.
- `video_capabilities`: ffmpeg available; whisper and pillow missing; Hyperframes CLI missing (not needed for screen recordings).
