#!/usr/bin/env python3
"""Read-only state probe: does asvabprep exist on Play, App Store
Connect, and RevenueCat? Prints statuses and public ids only."""
import json, os, time, urllib.request, urllib.error

PKG = "com.roidnet.asvabprep"

# --- Google Play (service account from CI secret) ---
try:
    from google.oauth2 import service_account
    from google.auth.transport.requests import AuthorizedSession
    info = json.loads(os.environ["GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"])
    creds = service_account.Credentials.from_service_account_info(
        info, scopes=["https://www.googleapis.com/auth/androidpublisher"])
    s = AuthorizedSession(creds)
    r = s.post(f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}/edits", json={})
    print("PLAY edit create:", r.status_code, "" if r.ok else r.text[:300])
    if r.ok:
        eid = r.json()["id"]
        d = s.get(f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}/edits/{eid}/details")
        print("PLAY details:", d.status_code, json.dumps(d.json())[:400] if d.ok else d.text[:300])
        s.delete(f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}/edits/{eid}")
    for kind in ("subscriptions", "oneTimeProducts"):
        r = s.get(f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}/{kind}")
        items = r.json().get(kind, []) if r.ok else []
        print(f"PLAY {kind}:", r.status_code, [i.get("productId") for i in items])
except Exception as e:
    print("PLAY probe error:", type(e).__name__, str(e)[:300])

# --- App Store Connect (ES256 JWT from CI secret) ---
try:
    import jwt  # PyJWT with crypto
    now = int(time.time())
    token = jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 1200,
         "aud": "appstoreconnect-v1"},
        os.environ["ASC_KEY_P8"], algorithm="ES256",
        headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})
    req = urllib.request.Request(
        f"https://api.appstoreconnect.apple.com/v1/apps?filter[bundleId]={PKG}",
        headers={"Authorization": f"Bearer {token}"})
    with urllib.request.urlopen(req, timeout=60) as resp:
        data = json.loads(resp.read())
    apps = data.get("data", [])
    print("ASC apps for bundle:", len(apps),
          [(a["id"], a["attributes"].get("name")) for a in apps])
except Exception as e:
    print("ASC probe error:", type(e).__name__, str(e)[:300])

# --- RevenueCat projects ---
try:
    req = urllib.request.Request(
        "https://api.revenuecat.com/v2/projects?limit=100",
        headers={"Authorization": "Bearer " + os.environ["REVENUECAT_DEV_KEY"]})
    with urllib.request.urlopen(req, timeout=60) as resp:
        data = json.loads(resp.read())
    items = data.get("items", [])
    print("RC projects total:", len(items))
    print("RC asvabprep matches:",
          [(i["id"], i["name"]) for i in items if "asvab" in i["name"].lower()])
except Exception as e:
    print("RC probe error:", type(e).__name__, str(e)[:300])
