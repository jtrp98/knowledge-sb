# Desktop project cards

<!-- migrated from old map 2026-12-16; add `commit:` after verifying against code -->

- Session project IDs: `App.tsx` and `ShellApi.activeProjectIds` in `app/frontend/src/shell.tsx`.
- Project lists: `HomeView.tsx`, `BlockWorkCards.tsx`, and `WorkCards.tsx` render the shared `ProjectCard` badge by project ID.
- Workspace status: `useBlockProject` and `ArmWorkspace` update the session as projects load, save, or start over.
