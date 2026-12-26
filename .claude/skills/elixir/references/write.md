# Write and change Elixir

- Start at the normal caller. Preserve inputs, outputs, error contracts, and
  behavior for existing data. Use the project's API and error conventions.
- Use the smallest clear function or module boundary. Reuse an existing owner
  for a responsibility when it meets the same contract. Give effects and state
  one clear owner.
- Use a process when the behavior needs a lifecycle, concurrency, or state
  ownership. Define who supervises it and what occurs on timeout, cancellation,
  restart, and shutdown. Check cleanup and retries for effects they can repeat.
- Keep the patch focused. Add or improve a test when it captures a required
  behavior that current checks miss. Use local examples to show how to call
  a changed public API when its usage is part of the change.
- For framework code, apply the matching package guidance and follow the
  project's version and conventions. For a maintenance fix from review,
  preserve required behavior and check sibling paths for the same cause.
