/**
 * @format
 * Flatten extracted career data into the typed entries persisted to
 * user_career_history. Pure: persistence (and the replace-by-identity rules)
 * live in `@tucaken/db` `PgCareerEntryRepository`.
 */
import type { CareerEntryWrite } from '@tucaken/db/contracts';
import type { ExtractedCareerData } from '../ai/outputs/agents/extract-career.js';

const asRaw = (entry: object): Record<string, unknown> => entry as Record<string, unknown>;

/**
 * One write per extracted item, in section order. display_order is the item's
 * index within its section; skills are unordered (0).
 */
export const toCareerEntryWrites = (data: ExtractedCareerData): CareerEntryWrite[] => {
  const entries: CareerEntryWrite[] = [];
  data.experience.forEach((e, i) =>
    entries.push({ entryType: 'experience', rawData: asRaw(e), displayOrder: i }));
  data.education.forEach((e, i) =>
    entries.push({ entryType: 'education', rawData: asRaw(e), displayOrder: i }));
  data.skills.forEach((e) =>
    entries.push({ entryType: 'skill', rawData: asRaw(e), displayOrder: 0 }));
  data.certifications.forEach((e, i) =>
    entries.push({ entryType: 'certification', rawData: asRaw(e), displayOrder: i }));
  data.projects.forEach((e, i) =>
    entries.push({ entryType: 'project', rawData: asRaw(e), displayOrder: i }));
  data.keyAchievements.forEach((e, i) =>
    entries.push({ entryType: 'achievement', rawData: asRaw(e), displayOrder: i }));
  return entries;
};
