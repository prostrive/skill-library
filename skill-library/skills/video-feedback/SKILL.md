---
name: video-feedback
description: Turn a screen recording with spoken feedback into a feedback list with screenshots, then into tickets. A GPT-6.3 Astra agent watches and hears the video. Use when the user gives a video file of themselves talking through a product.
argument-hint: "<path to an mp4, mov or webm>"
---
<!-- Original skill for this library. -->

# Video feedback

Input: a video of someone who walks through a product and speaks feedback. Output: `feedback.md` with a screenshot per item, then tickets for the items the user approves.

## What it needs

Check these first. If one is missing, say which one and stop.

- T3 Code, for the `delegate_task` tool, with a Codex login that has the model `gpt-6.3-astra`. Do not switch to another model.
- `ffmpeg`, to save the screenshots and to convert `.mov`. Astra watches the video without it.
- For the tickets: the tracker in `docs/agents/tracker.md`. Without that file, use a connected MCP server with `create_ticket`. With no tracker, or more than one that fits, ask.

The video is uploaded to OpenAI, and there is no known way to delete it afterwards. If the user said a recording must stay private, ask before you continue.

## 1. Prepare the video

Get the path from the user's message. If there is none, ask for it. Use `<video name>-feedback/` next to the video as `<outdir>`, and create `<outdir>/screenshots/`.

Astra's video tool takes MP4 and WebM only. Convert a `.mov`, and use the new file from here on:

```bash
ffmpeg -v error -i "<video.mov>" -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac "<outdir>/video.mp4"
```

## 2. Let Astra watch it

Call `orchestrator_capabilities` once. Then call `delegate_task` with target `{"providerInstanceId": "codex", "model": "gpt-6.3-astra"}` and the brief in [references/astra-brief.md](references/astra-brief.md), with the paths filled in. End the turn. The result wakes the thread.

If `coveredSeconds` in `<outdir>/feedback.json` is well below `durationSeconds`, have Astra watch the missing part, or tell the user which part is missing. If the audio is missing or garbled, tell the user. Do not guess from the picture.

## 3. Cut the screenshots

Cut one per item, at its `screenshotAt`:

```bash
ffmpeg -v error -y -ss <screenshotAt> -i "<video>" -frames:v 1 -update 1 "<outdir>/screenshots/<NN>.png"
```

Open each one and check that it shows what the item describes. If it does not, move the time by a second or two and cut it again.

## 4. Show the list

Write `<outdir>/feedback.md`, grouped by screen or flow, with a `Questions` section at the end for anything unclear:

```
### <NN>. <short title>
- Time: mm:ss
- Type: bug | ux | design | copy | missing-feature | praise
- Said: "<exact quote>"
- On screen: <what the screenshot shows>
- Action: <one concrete change>
- Priority: high | medium | low
- Screenshot: screenshots/<NN>.png
```

Quote the speaker. Do not reword their opinion.

Show the user the numbered list with the screenshots. Ask which items become tickets, and in which product or project. Create no ticket before the user approves the list.

## 5. Create the tickets

1. List the open tickets there first. Point out a likely duplicate instead of creating it.
2. Create one ticket per approved item: title, priority, and a description with the action, the quote as a Markdown blockquote, what was on screen and the timestamp. Skip `praise`.
3. Attach the screenshot with the tracker's own upload. When the server has `create_ticket_upload_link`, call it with the ticket number and send the file before the link expires:

   ```bash
   curl -s -F "file=@<outdir>/screenshots/<NN>.png;type=image/png" "<uploadUrl>"
   ```

   Put the `markdown` from the answer at the end of the description with `update_ticket`. That replaces the whole description, so send the full text again. Do not show the link to the user: it works without a sign-in.
4. Read one ticket back and check that the image is in it.

If the tracker cannot take files, say that the screenshots are not on the tickets and give the folder. Never write a local path in a ticket. Never upload a screenshot to another host.

Reply with the ticket numbers.
