#!/usr/bin/env python3
"""Provision RevenueCat for asvabprep via API v2 (idempotent):
project, Play + App Store apps, store credentials from CI secrets,
6 products per platform, entitlement pro, default + discount
offerings with packages. Prints ids and flags only, never secrets.
The public SDK keys (goog_/appl_) are not exposed by API v2; they are
read once from the RevenueCat dashboard by the owner and stored as
repo secrets RC_ANDROID_KEY / RC_IOS_KEY."""
import json, os, sys, urllib.error, urllib.request

API = "https://api.revenuecat.com/v2"
PKG = "com.roidnet.asvabprep"
# Logical plan keys; the discount suffix differs per platform because
# the Apple pro_yearly_discount / pro_lifetime_discount records are
# burned V1-only CREATED records (2026-12-20). Apple uses clean offer
# ids, Google Play keeps its discount ids.
SUFFIXES = ["pro_weekly", "pro_monthly", "pro_yearly", "pro_lifetime",
            "discount_yearly", "discount_lifetime"]
PLATFORM_SUFFIX = {
    "app_store": {"discount_yearly": "pro_yearly_offer",
                  "discount_lifetime": "pro_lifetime_offer"},
    "play_store": {"discount_yearly": "pro_yearly_discount",
                   "discount_lifetime": "pro_lifetime_discount"},
}
TYPES = {s: ("non_consumable" if "lifetime" in s else "subscription")
         for s in SUFFIXES}
DEFAULT_PACKAGES = {"pro_weekly": "$rc_weekly", "pro_monthly": "$rc_monthly",
                    "pro_yearly": "$rc_yearly", "pro_lifetime": "$rc_lifetime"}
DISCOUNT_PACKAGES = {"discount_yearly": "$rc_yearly",
                     "discount_lifetime": "$rc_lifetime"}
FAIL = []

def call(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(API + path, data=data, method=method, headers={
        "Authorization": "Bearer " + os.environ["REVENUECAT_DEV_KEY"],
        "Content-Type": "application/json", "Accept": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            raw = resp.read().decode("utf-8", "replace")
            return resp.status, (json.loads(raw) if raw else {})
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8", "replace")
        try:
            return e.code, json.loads(raw)
        except Exception:
            return e.code, {"raw": raw[:400]}

def list_all(path):
    items, url = [], path + ("&" if "?" in path else "?") + "limit=100"
    while url:
        status, data = call("GET", url.replace(API, "") if url.startswith(API) else url)
        if status >= 300:
            print("GET", url, "->", status, json.dumps(data)[:400]); FAIL.append(url); break
        items += data.get("items", [])
        nxt = data.get("next_page")
        url = nxt if nxt else None
    return items

def write(label, path, body):
    status, data = call("POST", path, body)
    print(label, "->", status, "" if status < 300 else json.dumps(data)[:400])
    if status >= 300:
        FAIL.append(label)
    return data

# Project
projects = list_all("/projects")
project = next((p for p in projects if p["name"] == "asvabprep"), None)
if not project:
    project = write("create project", "/projects", {"name": "asvabprep"})
PID = project.get("id")
print("PROJECT", PID, project.get("name"))
if not PID:
    sys.exit(1)

# Apps
apps = list_all(f"/projects/{PID}/apps")
def find_app(kind):
    return next((a for a in apps if a.get("type") == kind), None)
play = find_app("play_store")
if not play:
    play = write("create play app", f"/projects/{PID}/apps",
                 {"name": "asvabprep", "type": "play_store",
                  "play_store": {"package_name": PKG}})
ios = find_app("app_store")
if not ios:
    ios = write("create ios app", f"/projects/{PID}/apps",
                {"name": "asvabprep", "type": "app_store",
                 "app_store": {"bundle_id": PKG}})
print("APPS play=", play.get("id"), "ios=", ios.get("id"))

# Store credentials from CI secrets (flags only in output)
if os.environ.get("GOOGLE_PLAY_SERVICE_ACCOUNT_JSON") and play.get("id"):
    write("push play credentials", f"/projects/{PID}/apps/{play['id']}",
          {"play_store": {"package_name": PKG,
                          "play_service_account_credentials_json":
                              os.environ["GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"]}})
if os.environ.get("ASC_KEY_P8") and ios.get("id"):
    write("push asc credentials", f"/projects/{PID}/apps/{ios['id']}",
          {"app_store": {
              "bundle_id": PKG,
              "app_store_connect_api_key": os.environ["ASC_KEY_P8"],
              "app_store_connect_api_key_id": os.environ["ASC_KEY_ID"],
              "app_store_connect_api_key_issuer": os.environ["ASC_ISSUER_ID"],
              "subscription_private_key": os.environ["ASC_SUBSCRIPTION_KEY_P8"],
              "subscription_key_id": os.environ["ASC_SUBSCRIPTION_KEY_ID"],
              "subscription_key_issuer": os.environ["ASC_SUBSCRIPTION_ISSUER_ID"],
              "app_store_connect_vendor_number": "91129713"}})

# Products: store id shape com.roidnet.asvabprep.<suffix> both platforms
products = list_all(f"/projects/{PID}/products")
by_key = {(p.get("app_id"), p.get("store_identifier")): p for p in products}
created = {}
for app in (play, ios):
    if not app.get("id"):
        continue
    for suf in SUFFIXES:
        real = PLATFORM_SUFFIX.get(app.get("type"), {}).get(suf, suf)
        # Play subscriptions need subscriptionId:basePlanId; the
        # qualified discount id is too long for Play, plain id used.
        if app.get("type") == "play_store" and "lifetime" not in suf:
            store_id = ("pro_yearly_discount:yearly-discount"
                        if suf == "discount_yearly"
                        else f"{PKG}.{real}:{real[4:]}")
        elif app.get("type") == "play_store" and suf == "discount_lifetime":
            store_id = f"{PKG}.pro_lifetime_discount"
        else:
            store_id = f"{PKG}.{real}"
        existing = by_key.get((app["id"], store_id))
        if existing:
            created[(app["id"], suf)] = existing
        else:
            created[(app["id"], suf)] = write(
                f"create product {app.get('type')} {suf}",
                f"/projects/{PID}/products",
                {"store_identifier": store_id, "app_id": app["id"],
                 "type": TYPES[suf], "display_name": suf})
print("PRODUCTS", len([v for v in created.values() if v.get("id")]))

# Entitlement pro + attach all products
ents = list_all(f"/projects/{PID}/entitlements")
ent = next((e for e in ents if e.get("lookup_key") == "pro"), None)
if not ent:
    ent = write("create entitlement", f"/projects/{PID}/entitlements",
                {"lookup_key": "pro", "display_name": "Pro"})
if ent.get("id"):
    attached = {p["id"] for p in list_all(f"/projects/{PID}/entitlements/{ent['id']}/products")}
    missing = [v["id"] for v in created.values() if v.get("id") and v["id"] not in attached]
    if missing:
        write("attach products to entitlement",
              f"/projects/{PID}/entitlements/{ent['id']}/actions/attach_products",
              {"product_ids": missing})
    print("ENTITLEMENT", ent["id"], "attached total",
          len(attached) + len(missing))

# Offerings default + discount, packages with both platform products
offerings = list_all(f"/projects/{PID}/offerings")
def ensure_offering(lookup, packages_map):
    off = next((o for o in offerings if o.get("lookup_key") == lookup), None)
    if not off:
        off = write(f"create offering {lookup}", f"/projects/{PID}/offerings",
                    {"lookup_key": lookup, "display_name": lookup})
    if not off.get("id"):
        return
    if lookup == "default" and not off.get("is_current"):
        write("set default offering current",
              f"/projects/{PID}/offerings/{off['id']}",
              {"is_current": True})
    pkgs = list_all(f"/projects/{PID}/offerings/{off['id']}/packages")
    for suf, lookup_key in packages_map.items():
        pkg = next((p for p in pkgs if p.get("lookup_key") == lookup_key), None)
        if not pkg:
            pkg = write(f"create package {lookup}/{lookup_key}",
                        f"/projects/{PID}/offerings/{off['id']}/packages",
                        {"lookup_key": lookup_key, "display_name": suf})
        if not pkg.get("id"):
            continue
        attached = {p["id"] for p in list_all(f"/projects/{PID}/packages/{pkg['id']}/products")}
        want = [created[(a["id"], suf)]["id"] for a in (play, ios)
                if a.get("id") and created.get((a["id"], suf), {}).get("id")]
        missing = [w for w in want if w not in attached]
        if missing:
            write(f"attach {suf} to {lookup}/{lookup_key}",
                  f"/projects/{PID}/packages/{pkg['id']}/actions/attach_products",
                  {"products": [{"product_id": m,
                                  "eligibility_criteria": "all"}
                                 for m in missing]})
    print("OFFERING", lookup, off["id"])

ensure_offering("default", DEFAULT_PACKAGES)
ensure_offering("discount", DISCOUNT_PACKAGES)
print("FAILURES", FAIL)
sys.exit(1 if FAIL else 0)
