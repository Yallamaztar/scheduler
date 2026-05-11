/*
 * ==================================================================
 * GSC Scheduler System for Plutonium T6 (Black Ops II)
 *
 * Threaded task scheduler built for GSC, enabling delayed 
 * execution, repeating tasks, and cancellable timers using a
 * label-based registry system.
 * ==================================================================
 * Dependencies:
 *   Requires the strings utility library:
 *   https://github.com/Yallamaztar/strings
 *
 *   This library relies on the following functions:
 *     - len()
 *     - char_at()
 * ==================================================================
 * API Reference (refer to each function implementation for detailed documentation and usage)
 *
 * Core Scheduler API:
 *   - schedule(label, delay, callback)
 *   - schedule_repeat(label, delay, callback)
 *   - schedule_cancel(label)
 *   - get_scheduler(label)
 *
 * Internal Core:
 *   - _create_scheduler(label, delay, callback, repeat)
 *   - _create_scheduler_task(label)
 *
 * Utility:
 *   - _parse_delay(delay)
 * ==================================================================
 * Example Usage:
 * ```
 * #include scripts\scheduler;
 * #include scripts\strings;
 *
 * init() {
 *     schedule("announcement", 10, ::announcement);    // delay can be an int, float or string
 *     schedule_repeat("heartbeat", "1m", ::heartbeat); // supported formats: "10s", "45m", "4h", "3d"
 *     
 *     sched = get_scheduler("heartbeat");
 *     printlnf("[%s] delay: %ds", sched.label, sched.delay);
 *
 *     wait 10;
 *     schedule_cancel("heartbeat"); // cancels the heartbeat task
 * }
 *
 * announcement() {
 *     println("Announcement triggered!");
 * }
 *
 * heartbeat() {
 *     setdvar("heartbeat", true);
 *     wait 1;
 *     setdvar("heartbeat", false);
 * }
 * ```
 * ==================================================================
 */

#include scripts\strings;

/*
 * schedule(label, delay, callback) Schedules a one-time task
 *
 * Params:
 *   label - The label for the scheduled task
 *   delay - The delay before execution
 *   callback - The function to execute when the task is triggered
 */
schedule(label, delay, callback) {
    delay = _parse_delay(delay);
    _create_scheduler(label, delay, callback, false);
    thread _create_scheduler_task(label);
}

/*
 * schedule_repeat(label, delay, callback) Schedules a repeating task
 *
 * Params:
 *   label - The label for the scheduled task
 *   delay - The delay before execution
 *   callback - The function to execute when the task is triggered
 */
schedule_repeat(label, delay, callback) {
    delay = _parse_delay(delay);
    _create_scheduler(label, delay, callback, true);
    thread _create_scheduler_task(label);
}

/*
 * schedule_cancel(label) Cancels a scheduled task by its label
 *
 * Params:
 *   label - The label of the task to cancel
 */
schedule_cancel(label) {
    if (!isdefined(level._schedulers[label])) {
        return;
    }

    if (isdefined(level._schedulers[label])) {
        level._schedulers[label].active = false;
    }
}

/*
 * get_scheduler(label) Returns a scheduler by its label
 *
 * Params:
 *   label - The label of the scheduler to retrieve
 *
 * Returns:
 *   The scheduler if found, otherwise undefined
 */
get_scheduler(label) {
    return level._schedulers[label];
}

// _create_scheduler(label, delay, callback, repeat)
// Creates a new scheduler instance with the specified parameters
_create_scheduler(label, delay, callback, repeat) {
    s = SpawnStruct();

    s.label = label;
    s.delay = delay;
    s.callback = callback;
    s.repeat = repeat;
    s.active = true;
    level._schedulers[s.label] = s;

    return s.label;
}

// _create_scheduler_task(label)
// Creates a new task for the specified scheduler
_create_scheduler_task(label) {
    s = level._schedulers[label];
    if (!isdefined(s)) {
        return;
    }

    for (;;) {
        s = level._schedulers[label];
        if (!isdefined(s) || !s.active) {
            break;
        }

        // Wait for the delay while checking if the scheduler is still active
        remaining = s.delay;    
        while (remaining > 0 && isdefined(s) && s.active) {
            step = min(remaining, 0.1);
            wait step;
            
            remaining -= step;
            s = level._schedulers[label];
        }

        // Check if the scheduler is still active before executing the callback
        s = level._schedulers[label];
        if (!isdefined(s) || !s.active) {
            break;
        }

        [[s.callback]]();
        if (!s.repeat) break;
    }

    // Cleanup the scheduler instance
    if (isdefined(level._schedulers[label])) {
        level._schedulers[label] Delete();
    }
}

// _parse_delay(delay)
// Parses a delay value into seconds
_parse_delay(delay) {
    if(IsInt(delay) || IsFloat(delay)) {
        return delay;
    }

    if(IsString(delay)) {
        last = char_at(delay, len(delay) - 1);
        value = int(substr(delay, 0, len(delay) - 1));

        switch(last) {
            case "s": return value;
            case "m": return value * 60;
            case "h": return value * 3600;
            case "d": return value * 86400;
            default: return int(delay);
        }
    }

    return 0;
}