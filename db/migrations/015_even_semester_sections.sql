-- Sem 2 and 4 are section based, like Sem 3.
CREATE INDEX IF NOT EXISTS idx_sessions_even_section_time
ON sessions (department, semester, section_index, day, start_minute, end_minute)
WHERE status = 'active' AND section_index IS NOT NULL;

CREATE OR REPLACE FUNCTION guard_session_conflicts()
RETURNS TRIGGER AS $$
DECLARE
  conflict_id BIGINT;
BEGIN
  IF current_setting('app.seed_mode', true) = 'on' THEN
    RETURN NEW;
  END IF;

  IF NEW.status <> 'active' THEN
    RETURN NEW;
  END IF;

  SELECT s.id INTO conflict_id
  FROM sessions s
  WHERE s.id <> coalesce(NEW.id, 0)
    AND s.status = 'active'
    AND s.teacher_id = NEW.teacher_id
    AND s.day = NEW.day
    AND int4range(s.start_minute, s.end_minute, '[)') && int4range(NEW.start_minute, NEW.end_minute, '[)')
    AND NOT is_approved_sem3_dbms_oops_overlap(
      NEW.semester, s.semester, NEW.department, s.department,
      NEW.section_index, s.section_index, NEW.course_code, s.course_code
    )
  LIMIT 1;

  IF conflict_id IS NOT NULL THEN
    RAISE EXCEPTION 'teacher_conflict: conflicting session %', conflict_id
      USING ERRCODE = '23P01';
  END IF;

  IF NOT NEW.allow_room_conflicts THEN
    SELECT s.id INTO conflict_id
    FROM sessions s
    WHERE s.id <> coalesce(NEW.id, 0)
      AND s.status = 'active'
      AND s.room_id = NEW.room_id
      AND s.day = NEW.day
      AND s.allow_room_conflicts = false
      AND int4range(s.start_minute, s.end_minute, '[)') && int4range(NEW.start_minute, NEW.end_minute, '[)')
      AND NOT is_approved_sem3_dbms_oops_overlap(
        NEW.semester, s.semester, NEW.department, s.department,
        NEW.section_index, s.section_index, NEW.course_code, s.course_code
      )
      AND NOT (
        NEW.semester IN (2, 3, 4)
        AND s.semester = NEW.semester
        AND NEW.department = s.department
        AND NEW.section_index = s.section_index
        AND NEW.section_index IS NOT NULL
        AND NEW.is_co_scheduled = true
        AND s.is_co_scheduled = true
        AND NEW.source_course_instance_key = s.partner_course_instance_key
        AND NEW.partner_course_instance_key = s.source_course_instance_key
      )
    LIMIT 1;

    IF conflict_id IS NOT NULL THEN
      RAISE EXCEPTION 'room_conflict: conflicting session %', conflict_id
        USING ERRCODE = '23P01';
    END IF;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
