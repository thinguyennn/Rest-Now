# RestNow project rules

## Mandatory performance and resource requirements

Every change must meet these requirements before you mark it complete.
This includes every new feature, bug fix, refactor, dependency update, and configuration change, regardless of size.
Before implementation, identify the work and resources that the change requires.
Use the most efficient implementation that preserves timer accuracy, correct operation, and a responsive interface.

- Keep CPU use and energy consumption near zero when RestNow is idle or paused.
  Stop countdown timers when paused. Do not poll or use busy loops.
- Schedule work for the next required event. Update a visible countdown only when its displayed value changes.
  Do not refresh hidden views.
- Keep memory use low and stable across repeated work and rest cycles.
  Release unused timers, observers, tasks, and break windows promptly.
- Avoid unnecessary allocations, disk access, network requests, and background processes.

## Mandatory verification

Review every change against all requirements above. Record the result in the change report.
If the change cannot affect runtime performance, explain why. Only then can you omit runtime measurements.

For all other changes, compare release builds before and after the change on the same Mac.
Use the same settings, display configuration, and measurement duration.
For each new feature, also measure resource use during operation and after the feature stops.
Check that resource use returns to the expected baseline.

1. Measure CPU use, wakeups, memory use, and energy impact while paused, during a countdown, and during a break.
2. Check timer accuracy and interface response. Repeat work and rest cycles to check for memory growth.
3. Record the results in the change report. Investigate differences that exceed normal measurement variation.

Correct any performance regression before you mark the change complete.
If measurements are unavailable, report the missing checks and the reason. Keep performance verification open until the checks pass.
