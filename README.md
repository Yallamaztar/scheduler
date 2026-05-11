# GSC Scheduler System for Plutonium T6 (Black Ops II)

## Overview
The GSC Scheduler System is a threaded task scheduler built for GSC scripting in Plutonium T6 (Black Ops II). It enables delayed execution, repeating tasks, and cancellable timers using a label based registry system.

---

## Features
- **One-time task scheduling** with `schedule()`
- **Repeating task scheduling** with `schedule_repeat()`
- **Task cancellation** with `schedule_cancel()`
- **Retrieve scheduler details** with `get_scheduler()`
- Supports delays in various formats: seconds, minutes, hours, and days (e.g., `"10s"`, `"45m"`, `"4h"`, `"3d"`)

---

## Dependencies
This library relies on the **strings utility library** for the following functions:
- `len()`
- `char_at()`

You can find the strings library [here](https://github.com/Yallamaztar/strings)

---

## API Reference
### `schedule(label, delay, callback)`
Schedules a one-time task.
- **label**: The label for the scheduled task.
- **delay**: The delay before execution (e.g., `10`, `"5m"`).
- **callback**: The function to execute when the task is triggered.

### `schedule_repeat(label, delay, callback)`
Schedules a repeating task.
- **label**: The label for the scheduled task.
- **delay**: The delay before execution (e.g., `10`, `"5m"`).
- **callback**: The function to execute when the task is triggered.

### `schedule_cancel(label)`
Cancels a scheduled task by its label.
- **label**: The label of the task to cancel.

### `get_scheduler(label)`
Returns a scheduler by its label.
- **label**: The label of the scheduler to retrieve.
- **Returns**: The scheduler if found, otherwise `undefined`.

---

## Example Usage
```cpp
#include scripts\scheduler;
#include scripts\strings;

init() {
    schedule("announcement", 10, ::announcement);    // delay can be an int, float or string
    schedule_repeat("heartbeat", "1m", ::heartbeat); // supported formats: "10s", "45m", "4h", "3d"

    sched = get_scheduler("heartbeat");
    printlnf("[%s] delay: %ds", sched.label, sched.delay);

    wait 10;
    schedule_cancel("heartbeat"); // cancels the heartbeat task
}

announcement() {
    println("Announcement triggered!");
}

heartbeat() {
    setdvar("heartbeat", true);
    wait 1;
    setdvar("heartbeat", false);
}
```