# LocalMind first chat test · 1.13.5 (111)

Use a fresh install or a clean Android test profile for first launch. Updating
an existing install keeps its onboarding status, servers, language and theme.

## First launch

- Check that the app uses the device language and theme. Use the globe to change
  language and return to the three choices.
- Choose **On this device**. Verify the model name and download size before
  starting. A compatible installed model should offer **Start chatting** without
  another download. An unavailable built-in model should never be the suggestion.
- Tap **Download & chat**. Swipe through the ASCII slides, check they stay smooth
  and that they advance again about 12 seconds after a swipe.
- Wait for the mounting screen, then tap **Try Chatting** and send a prompt.
  Check that it receives a reply without opening the model picker. On another
  run tap **Unload** and check the model catalog opens.
- Force-stop the app during a download, reopen it and tap **Resume**. Progress
  should continue.
- Turn on reduced motion and check the slides and mounting screen hold still.
- Try canceling, switching to the catalog, or navigating back during a download.
  A late completion should leave the current screen alone. Check retry after
  network failure and after an engine load failure.
- Check **Browse all models** and **Import from device**. Verify installed
  models appear first and Back returns to the suggestion.
- Check **On my computer** for LM Studio and Ollama. Check **With a cloud
  provider** for OpenRouter, Ollama Cloud, Requesty, Standard Compute and
  QuickSilver Pro.
  Both lists should also offer an OpenAI-compatible endpoint. Save a test
  connection and verify it opens chat directly.

## Empty chat and returning users

- Choose **Explore first** and check that **Set up AI** and **Connect a server**
  work. The setup page should be reachable after onboarding.
- With a remote server, check the model picker when no model is selected and
  server management when disconnected. Ready chats should keep the animated
  logo, privacy note and starter prompts.
- Check a small screen, dark theme and right-to-left layout. Confirm the
  notification banner waits until there are messages.

## Automated checks

Run `fvm flutter analyze` and `fvm flutter test` with the local ObjectBox library
and MinIO test environment. The first-chat tests simulate download and engine
state. Physical-device playback, inference, downloads and server connections
need testing on the internal track.
