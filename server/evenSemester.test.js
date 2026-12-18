import test from 'node:test';
import assert from 'node:assert/strict';
import { getSectionIndex, getSectionKey, resolveManualSectionIndex } from './section.js';
import { csvHeadersFor } from './legacyExport.js';

test('treats semesters 2 and 4 as section based, semester 6 as group based', () => {
  for (const semester of [2, 4]) {
    const session = { semester, department: 'IT', raw_payload: { course_instance_id: '207__s1' } };
    assert.equal(getSectionIndex(session), 1);
    assert.equal(getSectionKey(session), `IT:semester-${semester}:section-1`);
    assert.equal(resolveManualSectionIndex({ semester, sectionIndex: 0 }), 0);
  }
  assert.equal(getSectionIndex({ semester: 6, section_index: 1 }), null);
});

test('section semester CSV export keeps bundle and section columns', () => {
  for (const semester of [2, 4]) {
    for (const column of ['bundle_id', 'bundle_position', 'delivery_mode', 'section_id']) {
      assert.ok(csvHeadersFor('theory', semester).includes(column), column);
    }
    assert.ok(csvHeadersFor('lab', semester).includes('section_id'));
  }
});
