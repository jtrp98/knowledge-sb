# Desktop Arm Lab

<!-- updated 2026-12-18 -->

- Workspace split layout (stage 34% ↔ right panel capped 880px via `--panel-max` at ≥1381px): `app/frontend/src/modes/robot-control/workspace/template.tsx`, `workspace/components/StagePanel.tsx`, `workspace/components/WorkPanels.tsx`, `workspace/ArmWorkspace.tsx` (keyed so saving never remounts), `workspace/NativeWorkspace.tsx`.
- Connection screen, reconnect & serial recovery: `app/frontend/src/modes/robot-control/connect/NativeConnectScreen.tsx`, `NativeBoardPicker.tsx`, `NativeReconnectOverlay.tsx`, `connect/armPortSelection.ts` (`armPortCards`, `updateArmPortSelection`, `armPortDisplayLabel`), `app/internal/engine/zide_session*.go`, `engines/zide/src/transport_serial.cpp`.
- Engine adapter, RoboX calibration & integer degree codec: `app/frontend/src/modes/robot-control/engineAdapter.ts` (`ROBOX_REVERSED_JOINTS`, `roboxProfile`, `ROBOX_GRIPPER_PWM` min `1700`, `servoItem`, `parseServoPosition`, `nativeConnectError`), `armProjectCodec.ts`, `core/projectStore.ts`, `workspace/projectStore.ts`, `app/internal/project/codec_robotarm.go`, `backend/src/ServiceSchoolBot.Application/Services/Implementations/Projects/ProjectImportCanonicalizer.cs`.
- 2D Stage & Joint controls: `app/frontend/src/components/shared/ArmFigure.tsx`, `workspace/components/ArmStage.tsx` (clean figure + live gripper aperture from S6 + floor guard pill), `simulator/SimulatorStage.tsx`, `workspace/armKinematics.ts` (`checkFloorSafety`, `clampAngleToFloor`, radial reach check `basePosition.ts`), `workspace/components/JointCard.tsx` (baseline `>50°` warning, end zones, floor clamp), `workspace/components/AdvancedSettingsDialog.tsx` (`S6` closed PWM `1500..2100`).
- Sequence cards/table, hidden poses, direct drag, presets, G-code & playback:
  - `workspace/WorkspaceLogic.ts`, `workspace/poseEditing.ts` (`moveTo`, `moveGroupBlockTo`), `workspace/poseDragActions.ts` (`startDirectCardDrag`, `startDirectRowDrag`), `workspace/poseListActions.ts`
  - `workspace/components/SequenceToolbar.tsx` (unified `จัดการ` dropdown), `workspace/components/Overlays.tsx` (group/pose context menus, G-code copy `Ctrl+Shift+C`, hide/show toggle), `workspace/components/PoseCard.tsx` (`data-hide6`, `"ไม่เล่น"`), `workspace/components/PoseTable.tsx` & `PoseTableRow.tsx` (`data-row-hide6`, `⋮⋮` drag grip)
  - `workspace/components/PresetPosesModal.tsx` & `workspace/animalPoses.ts` (`crab` / `turtle` verified presets, 2-lap preview in `workspaceSampleMotion.ts`)
  - `workspace/components/PlaybackControls.tsx`, `PlaybackOptions.tsx`, `PlaybackSettingsPopover.tsx`, `workspace/playbackSummary.ts`, `workspace/armUploadPlan.ts` (filters `hidden` poses)
- Joint release countdown (`5s`) & dialogs: `workspace/components/ReleaseDialogs.tsx`, `Dialogs.tsx`, `ProjectDialogs.tsx`, `ToastBars.tsx` (`clipboard.ts` status feedback).

