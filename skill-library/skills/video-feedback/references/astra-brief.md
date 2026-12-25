# Brief for the Astra agent

Send this text with `<video>` and `<outdir>` filled in as absolute paths.

```
Do the work yourself and start no subagents. Write only inside <outdir>.

Watch and listen to <video>, a screen recording where someone walks through a product and speaks feedback. Use your video tools: mcp__codex_apps__video_understanding_video_tool_info, then get_metadata with the local path, then video_view with modalities ["frames","audio"]. You may upload this one file through those tools and nowhere else. If the tools are missing or fail, stop and report the exact error. Do not fall back to ffmpeg frames or local transcription.

Go through the whole recording in windows of about 60 seconds, 1 fps, with audio. Overlap the windows by a few seconds so no sentence is cut. For each piece of feedback, view that moment again at a higher resolution to read the UI text and see what the speaker points at. People often talk about a screen just before or after it is visible, so match on meaning, not only on time.

Write <outdir>/feedback.json: {"items": [...], "questions": [...], "coveredSeconds": <number>, "durationSeconds": <number>}. Each item has:
- title: short
- screen: the page or flow
- saidAt: seconds when the speaker starts the point
- screenshotAt: seconds when the thing they mean is clearly visible
- type: bug | ux | design | copy | missing-feature | praise
- said: the speaker's exact words
- onScreen: page, component and visible text
- action: one concrete change
- priority: high | medium | low, from the speaker's tone ("this is broken" is high, "maybe" is low)

Quote exactly. Do not invent feedback: a screen nobody comments on gets no item. Put anything you could not hear or place in questions. Merge repeats of the same point into one item.

Final reply: number of items, seconds covered out of the total, and any errors.
```
