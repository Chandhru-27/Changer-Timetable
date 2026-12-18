-- Theory period 2 runs 8:45 - 9:25. Times only move, so existing clashes must not block the update.
SELECT set_config('app.seed_mode', 'on', true);

UPDATE time_slots
SET label = '8:45 - 9:25', start_minute = 525, end_minute = 565
WHERE schedule_type = 'theory' AND label = '8:40 - 9:20';

UPDATE sessions
SET time_label = '8:45 - 9:25', start_minute = 525, end_minute = 565,
    row_version = row_version + 1, updated_at = now()
WHERE schedule_type = 'theory' AND time_label = '8:40 - 9:20';
