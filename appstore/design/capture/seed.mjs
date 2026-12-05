#!/usr/bin/env node
// Prints a believable feedings.json for a capture scene: node seed.mjs day|night
// Times are local clock times today and on the days before, in the App Group file's shape (PLAN.md).
import { randomUUID } from 'node:crypto';

const scene = process.argv[2] ?? 'day';
const REFERENCE = Date.UTC(2001, 0, 1) / 1000;

// Today, ending on the side and time the main screen shows ("Left · 7:27 AM" by day, "Right · 7:27 PM" at night).
const today = {
  day: [['left', '1:52'], ['right', '4:39'], ['left', '7:27']],
  night: [['left', '0:53'], ['right', '3:22'], ['left', '6:18'], ['right', '8:51'], ['left', '11:42'],
    ['right', '14:04'], ['left', '16:49'], ['right', '19:27']],
}[scene];

// Earlier days: about every three hours, nights included, a little uneven like a real baby.
const earlier = [
  [['right', '1:10'], ['left', '3:58'], ['right', '6:40'], ['left', '9:25'], ['right', '12:06'], ['left', '14:51'], ['right', '17:30'], ['left', '20:02'], ['right', '22:58']],
  [['left', '0:35'], ['right', '3:31'], ['left', '6:12'], ['right', '9:04'], ['left', '11:47'], ['right', '14:20'], ['left', '17:15'], ['right', '20:31'], ['left', '23:22']],
  [['right', '2:02'], ['left', '4:55'], ['right', '7:38'], ['left', '10:16'], ['right', '13:05'], ['left', '15:44'], ['right', '18:29'], ['left', '21:40']],
  [['left', '1:24'], ['right', '4:10'], ['left', '6:58'], ['right', '9:41'], ['left', '12:33'], ['right', '15:12'], ['left', '18:02'], ['right', '20:47'], ['left', '23:39']],
  [['right', '2:27'], ['left', '5:19'], ['right', '8:03'], ['left', '10:52'], ['right', '13:36'], ['left', '16:21'], ['right', '19:10'], ['left', '22:05']],
  [['right', '0:58'], ['left', '3:46'], ['right', '6:31'], ['left', '9:18'], ['right', '12:02'], ['left', '14:49'], ['right', '17:41'], ['left', '20:26'], ['right', '23:12']],
  [['left', '1:59'], ['right', '4:44'], ['left', '7:30'], ['right', '10:14'], ['left', '13:01'], ['right', '15:50'], ['left', '18:37'], ['right', '21:28']],
];

function at(daysAgo, clock) {
  const [h, m] = clock.split(':').map(Number);
  const d = new Date();
  d.setDate(d.getDate() - daysAgo);
  d.setHours(h, m, 0, 0);
  return d.getTime() / 1000 - REFERENCE;
}

const feedings = [
  ...today.map(([side, clock]) => ({ side, date: at(0, clock) })),
  ...earlier.flatMap((day, i) => day.map(([side, clock]) => ({ side, date: at(i + 1, clock) }))),
].map((f) => ({ id: randomUUID().toUpperCase(), ...f }));

process.stdout.write(JSON.stringify({ version: 1, feedings }));
