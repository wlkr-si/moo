#!/usr/bin/env node
// Sends the build in project.yml to the Family TestFlight group, so family testers
// get every upload. Waits for Apple to finish processing the build, adds it to the
// group and submits it for beta review. Safe to run twice.
//   release/send-to-family.mjs ["What to test" notes]
// Signs through HQ's App Store Connect helper, ~/hq/fleet/bin/asc.
import { execFileSync } from 'node:child_process';
import { readFileSync, writeFileSync, mkdtempSync, rmSync } from 'node:fs';
import { homedir, tmpdir } from 'node:os';
import { join } from 'node:path';

const APP = '6841666299';
const FAMILY = '9c4805c2-4106-45d3-b22d-003341ca97af';
const buildNumber = readFileSync('project.yml', 'utf8').match(/CURRENT_PROJECT_VERSION: "(\d+)"/)[1];
const notes = process.argv[2];
const scratch = mkdtempSync(join(tmpdir(), 'moo-family-'));

function asc(method, path, body) {
  const args = [method, path];
  if (body) {
    writeFileSync(join(scratch, 'body.json'), JSON.stringify(body));
    args.push(join(scratch, 'body.json'));
  }
  const res = JSON.parse(execFileSync(join(homedir(), 'hq/fleet/bin/asc'), args, { encoding: 'utf8' }));
  if (res.status >= 300) throw new Error(method + ' ' + path + ' -> ' + res.status + ' ' + JSON.stringify(res.body).slice(0, 400));
  return res.body;
}
const sleep = (ms) => new Promise((done) => setTimeout(done, ms));

async function processedBuild() {
  for (let minute = 0; minute < 30; minute++) {
    const found = asc('GET', '/v1/builds?filter[app]=' + APP + '&filter[version]=' + buildNumber + '&fields[builds]=version,processingState').data[0];
    if (found?.attributes.processingState === 'VALID') return found.id;
    if (found && found.attributes.processingState !== 'PROCESSING') throw new Error('Build ' + buildNumber + ' is ' + found.attributes.processingState);
    console.log('Build ' + buildNumber + ' is not ready at Apple yet; checking again in a minute.');
    await sleep(60_000);
  }
  throw new Error('Build ' + buildNumber + ' was still not ready after 30 minutes.');
}

try {
  const build = await processedBuild();
  if (notes) {
    const localization = asc('GET', '/v1/builds/' + build + '/betaBuildLocalizations').data[0].id;
    asc('PATCH', '/v1/betaBuildLocalizations/' + localization, { data: { type: 'betaBuildLocalizations', id: localization, attributes: { whatsNew: notes } } });
  }
  const inGroup = asc('GET', '/v1/betaGroups/' + FAMILY + '/builds?fields[builds]=version&limit=200').data.some((b) => b.id === build);
  if (!inGroup) asc('POST', '/v1/betaGroups/' + FAMILY + '/relationships/builds', { data: [{ type: 'builds', id: build }] });
  const state = () => asc('GET', '/v1/builds/' + build + '/buildBetaDetail').data.attributes.externalBuildState;
  if (state() === 'READY_FOR_BETA_SUBMISSION') {
    try {
      asc('POST', '/v1/betaAppReviewSubmissions', { data: { type: 'betaAppReviewSubmissions', relationships: { build: { data: { type: 'builds', id: build } } } } });
    } catch (error) {
      // Apple reviews one build per version at a time. The build is already in the group, so run `make family` again once the other one clears.
      if (!String(error.message).includes('ANOTHER_BUILD_IN_REVIEW')) throw error;
      console.log('Apple is still reviewing an earlier build of this version. Run make family again once it clears.');
    }
  }
  console.log('Build ' + buildNumber + ' for Family: ' + state());
} finally {
  rmSync(scratch, { recursive: true, force: true });
}
