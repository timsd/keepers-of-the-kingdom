#!/usr/bin/env node
// Automated Google Play Store AAB Uploader for Keepers of the Kingdom (`com.aliveng.keepersofthekingdom`).
// Usage: node scripts/upload_play_store_release.mjs [production|internal|alpha|beta] [--check]

import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

if (fs.existsSync('.env')) {
  for (const raw of fs.readFileSync('.env', 'utf8').split(/\r?\n/)) {
    const line = raw.trim();
    if (!line || line.startsWith('#')) continue;
    const eq = line.indexOf('=');
    if (eq > 0) {
      const k = line.slice(0, eq).trim();
      const v = line.slice(eq + 1).trim();
      if (!process.env[k]) process.env[k] = v;
    }
  }
}

const PACKAGE_NAME = process.env.ANDROID_PACKAGE_NAME || 'com.aliveng.keepersofthekingdom';
const TRACK =
  process.argv[2] && !process.argv[2].startsWith('--')
    ? process.argv[2]
    : process.env.PLAY_STORE_TRACK || 'production';
const CHECK_ONLY = process.argv.includes('--check');
const UPDATE_LISTING_ONLY = process.argv.includes('--update-listing');
const UPLOAD_ASSETS_ONLY = process.argv.includes('--upload-assets');
const AAB_PATH = path.resolve(
  process.env.ANDROID_AAB_PATH || 'build/app/outputs/bundle/release/app-release.aab',
);

function getVersionName() {
  try {
    const content = fs.readFileSync('pubspec.yaml', 'utf8');
    const match = content.match(/^version:\s*([^\s+]+)/m);
    return match ? match[1] : '1.0.0';
  } catch {
    return '1.0.0';
  }
}

function loadServiceAccount() {
  if (process.env.PLAY_STORE_SERVICE_ACCOUNT_JSON) {
    return JSON.parse(process.env.PLAY_STORE_SERVICE_ACCOUNT_JSON);
  }
  const candidates = [
    process.env.PLAY_STORE_SERVICE_ACCOUNT_PATH,
    'android/play-store-service-account.json',
    '../alive-ng-app/android/play-store-service-account.json',
    '../../alive-ng-app/android/play-store-service-account.json',
  ].filter(Boolean);
  for (const candidate of candidates) {
    const resolved = path.resolve(candidate);
    if (fs.existsSync(resolved)) {
      return JSON.parse(fs.readFileSync(resolved, 'utf8'));
    }
  }
  throw new Error(
    'Play Store service account JSON not found. Place it at android/play-store-service-account.json or set PLAY_STORE_SERVICE_ACCOUNT_PATH.',
  );
}

function base64Url(input) {
  return Buffer.from(input)
    .toString('base64')
    .replace(/\+/g, '-')
    .replace(/\//g, '_')
    .replace(/=+$/, '');
}

async function getAccessToken(sa) {
  const now = Math.floor(Date.now() / 1000);
  const header = base64Url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claim = base64Url(
    JSON.stringify({
      iss: sa.client_email,
      scope: 'https://www.googleapis.com/auth/androidpublisher',
      aud: sa.token_uri || 'https://oauth2.googleapis.com/token',
      iat: now,
      exp: now + 3600,
    }),
  );
  const signingInput = `${header}.${claim}`;
  const sign = crypto.createSign('RSA-SHA256');
  sign.update(signingInput);
  const signature = sign
    .sign(sa.private_key, 'base64')
    .replace(/\+/g, '-')
    .replace(/\//g, '_')
    .replace(/=+$/, '');

  const res = await fetch(sa.token_uri || 'https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: `${signingInput}.${signature}`,
    }),
  });
  if (!res.ok) {
    throw new Error(`OAuth token exchange failed: ${res.status} ${await res.text()}`);
  }
  const data = await res.json();
  return data.access_token;
}

async function main() {
  const sa = loadServiceAccount();
  console.log(`Authenticating with Google Play API as ${sa.client_email} for ${PACKAGE_NAME}...`);
  const token = await getAccessToken(sa);
  const baseUrl = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${PACKAGE_NAME}`;

  const editRes = await fetch(`${baseUrl}/edits`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({}),
  });
  if (!editRes.ok) {
    throw new Error(`Create edit failed: ${editRes.status} ${await editRes.text()}`);
  }
  const { id: editId } = await editRes.json();
  console.log(`Edit opened: ${editId}`);

  if (CHECK_ONLY) {
    const tracksRes = await fetch(`${baseUrl}/edits/${editId}/tracks`, {
      headers: { Authorization: `Bearer ${token}` },
    });
    const tracksData = await tracksRes.json();
    console.log('Current Play Store tracks:', JSON.stringify(tracksData.tracks || [], null, 2));
    return;
  }

  if (UPDATE_LISTING_ONLY) {
    const detailsRes = await fetch(`${baseUrl}/edits/${editId}/details`, {
      method: 'PUT',
      headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        defaultLanguage: 'en-US',
        contactEmail: 'app@alivenigeria.org',
        contactWebsite: 'https://alivenigeria.org',
      }),
    });
    if (!detailsRes.ok) {
      throw new Error(`Details update failed: ${detailsRes.status} ${await detailsRes.text()}`);
    }

    const listingRes = await fetch(`${baseUrl}/edits/${editId}/listings/en-US`, {
      method: 'PUT',
      headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        language: 'en-US',
        title: 'Keepers of the Kingdom',
        shortDescription: "Standing Strong in Today's Battle for Truth — 15 Scripture armor games.",
        fullDescription:
          `Keepers of the Kingdom — Standing Strong in Today's Battle for Truth\n\n` +
          `We are engaged in an epic battle for the hearts and minds of our youth. Every day, they're bombarded with lies about who they are, who their Creator is, and where their salvation comes from. Thankfully, God has given his children armor to wear in this battle between truth and lies, light and darkness, good and evil.\n\n` +
          `With this game, your kids will learn how they can be part of God's kingdom through salvation in his Son and will be equipped with the armor of God to become Keepers of the Kingdom and stand strong in today's battle for truth.\n\n` +
          `KEY FEATURES:\n` +
          `• 15 Interactive Trials: Action, puzzle, word, Scripture memory, and prayer challenges.\n` +
          `• Forge the Full Armor of God: Unlock and equip every piece of spiritual armor.\n` +
          `• Truth vs. Lies Training: Spot cultural lies and stand on God's Word offline.\n` +
          `• Safe & Ad-Free for Youth and Families.\n\n` +
          `Built & Designed by ALIVE-NG`,
      }),
    });
    if (!listingRes.ok) {
      throw new Error(`Listing update failed: ${listingRes.status} ${await listingRes.text()}`);
    }

    const commitRes = await fetch(`${baseUrl}/edits/${editId}:commit`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${token}` },
    });
    if (!commitRes.ok) {
      throw new Error(`Commit listing failed: ${commitRes.status} ${await commitRes.text()}`);
    }
    console.log('Keepers of the Kingdom store listing updated on Google Play!');
    return;
  }

  if (UPLOAD_ASSETS_ONLY) {
    const assetsDir = path.resolve('store_assets');
    const uploadImgBase = `https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/${PACKAGE_NAME}`;
    const uploadImage = async (imageType, filePath) => {
      const buf = fs.readFileSync(filePath);
      const res = await fetch(
        `${uploadImgBase}/edits/${editId}/listings/en-US/${imageType}?uploadType=media`,
        {
          method: 'POST',
          headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'image/png' },
          body: buf,
        },
      );
      if (!res.ok) {
        throw new Error(`Upload ${imageType} failed: ${res.status} ${await res.text()}`);
      }
      console.log(`Uploaded ${imageType}: ${path.basename(filePath)}`);
    };

    const iconFile = path.join(assetsDir, 'app_icon_512.png');
    if (fs.existsSync(iconFile)) await uploadImage('icon', iconFile);
    const fgFile = path.join(assetsDir, 'feature_graphic_1024x500.png');
    if (fs.existsSync(fgFile)) await uploadImage('featureGraphic', fgFile);

    await fetch(`${baseUrl}/edits/${editId}/listings/en-US/phoneScreenshots`, {
      method: 'DELETE',
      headers: { Authorization: `Bearer ${token}` },
    });
    const shots = fs.readdirSync(assetsDir)
      .filter((f) => /^\d+_.*\.png$/i.test(f))
      .sort()
      .map((f) => path.join(assetsDir, f));
    for (const s of shots) {
      await uploadImage('phoneScreenshots', s);
    }

    const commitRes = await fetch(`${baseUrl}/edits/${editId}:commit`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${token}` },
    });
    if (!commitRes.ok) {
      throw new Error(`Commit assets failed: ${commitRes.status} ${await commitRes.text()}`);
    }
    console.log('Keepers of the Kingdom store graphics & screenshots uploaded on Google Play!');
    return;
  }

  if (!fs.existsSync(AAB_PATH)) {
    throw new Error(`AAB not found at ${AAB_PATH}. Run 'flutter build appbundle --release' first.`);
  }
  const aabBuffer = fs.readFileSync(AAB_PATH);
  console.log(`Uploading ${AAB_PATH} (${(aabBuffer.length / (1024 * 1024)).toFixed(2)} MB)...`);

  const uploadUrl = `https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/${PACKAGE_NAME}/edits/${editId}/bundles?uploadType=media`;
  const bundleRes = await fetch(uploadUrl, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/octet-stream' },
    body: aabBuffer,
  });
  if (!bundleRes.ok) {
    throw new Error(`AAB upload failed: ${bundleRes.status} ${await bundleRes.text()}`);
  }
  const { versionCode } = await bundleRes.json();
  const versionName = getVersionName();
  const tracks = TRACK.split(',').map((t) => t.trim()).filter(Boolean);

  async function assignTracks(status = 'completed') {
    for (const targetTrack of tracks) {
      const trackRes = await fetch(`${baseUrl}/edits/${editId}/tracks/${targetTrack}`, {
        method: 'PUT',
        headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
        body: JSON.stringify({
          track: targetTrack,
          releases: [
            {
              name: `${versionCode} (${versionName})`,
              versionCodes: [String(versionCode)],
              status,
              releaseNotes: [
                {
                  language: 'en-US',
                  text: `Keepers of the Kingdom v${versionName}:\n• Full 15-game spiritual armor adventure, audio & offline verse bank.\n• Secure Paystack support checkout & Android 15 edge-to-edge display.`,
                },
              ],
            },
          ],
        }),
      });
      if (!trackRes.ok) {
        throw new Error(`Track update '${targetTrack}' failed: ${trackRes.status} ${await trackRes.text()}`);
      }
    }
  }

  await assignTracks('completed');

  let commitRes = await fetch(`${baseUrl}/edits/${editId}:commit`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}` },
  });
  if (!commitRes.ok) {
    const errText = await commitRes.text();
    if (errText.includes('status draft may be created on draft app')) {
      console.log('App is currently in draft state on Play Console; retrying with release status=draft...');
      await assignTracks('draft');
      commitRes = await fetch(`${baseUrl}/edits/${editId}:commit`, {
        method: 'POST',
        headers: { Authorization: `Bearer ${token}` },
      });
      if (!commitRes.ok) {
        throw new Error(`Commit edit (draft retry) failed: ${commitRes.status} ${await commitRes.text()}`);
      }
      console.log(`Uploaded Keepers of the Kingdom versionCode ${versionCode} (${versionName}) as [draft] to [${tracks.join(', ')}] track(s)!`);
      return;
    }
    throw new Error(`Commit edit failed: ${commitRes.status} ${errText}`);
  }
  console.log(`Published Keepers of the Kingdom versionCode ${versionCode} (${versionName}) to [${tracks.join(', ')}] track(s)!`);
}

main().catch((err) => {
  console.error('Play Store Upload Error:', err.message);
  process.exit(1);
});
