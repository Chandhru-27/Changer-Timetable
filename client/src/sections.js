// Keep in sync with server/section.js
export function isSectionSemester(semester) {
  return [2, 3, 4].includes(Number(semester));
}
