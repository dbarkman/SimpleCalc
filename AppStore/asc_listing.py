"""Writes SimpleCalc's App Store listing into App Store Connect from APPSTORE.md and AppStore/screenshots.

    python3 -I asc_listing.py         # print every request, send nothing
    python3 -I asc_listing.py write   # send them

Sets the subtitle and privacy policy URL, both categories, the version's description, keywords,
promotional text, support and marketing URLs, copyright, content rights, the age rating (every
content question None), attaches the newest valid build and replaces the screenshots. Price, availability, the
App Privacy answers and the review contact are left to App Store Connect's web pages.
"""
import hashlib
import json
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path.home() / "Dropbox/Development/Swift/Edgewise-Launch/tools"))
from asc import call, upload  # noqa: E402

APP = "6844830217"
HERE = pathlib.Path(__file__).resolve().parent
LISTING = (HERE.parent / "APPSTORE.md").read_text()
SHOTS = sorted((HERE / "screenshots").glob("*.png"))
WRITE = len(sys.argv) > 1 and sys.argv[1] == "write"


def section(name):
    m = re.search(r"## " + re.escape(name) + r"[^\n]*\n\n(.*?)(?=\n## |\Z)", LISTING, re.S)
    return m.group(1).strip()


def row(field):
    m = re.search(r"^\| " + re.escape(field) + r"[^|]*\| (.+?) \|$", LISTING, re.M)
    return m.group(1).strip()


def send(method, path, body):
    print(f"{method} {path}\n{json.dumps(body, ensure_ascii=False, indent=1)[:600]}\n")
    if not WRITE:
        return None
    s, r = call(method, path, body)
    if s not in (200, 201):
        sys.exit(f"{method} {path} returned {s}: {r}")
    print(f"  -> {s}\n")
    return r


def get(path, query=None):
    s, r = call("GET", path, query=query)
    if s != 200:
        sys.exit(f"GET {path} returned {s}: {r}")
    return r


def main():
    info = get(f"/v1/apps/{APP}/appInfos")["data"][0]
    iloc = get(f"/v1/appInfos/{info['id']}/appInfoLocalizations")["data"][0]
    send("PATCH", f"/v1/appInfoLocalizations/{iloc['id']}", {"data": {
        "type": "appInfoLocalizations", "id": iloc["id"], "attributes": {
            "subtitle": row("Subtitle"), "privacyPolicyUrl": row("Privacy policy URL")}}})

    send("PATCH", f"/v1/appInfos/{info['id']}", {"data": {
        "type": "appInfos", "id": info["id"], "relationships": {
            "primaryCategory": {"data": {"type": "appCategories", "id": "UTILITIES"}},
            "secondaryCategory": {"data": {"type": "appCategories", "id": "PRODUCTIVITY"}}}}})

    decl = get(f"/v1/appInfos/{info['id']}/ageRatingDeclaration")["data"]
    # Unset answers come back null, so their type is not visible; these are the yes/no questions.
    yes_no = {"advertising", "ageAssurance", "datingAndRelationships", "gambling", "healthOrWellnessTopics",
              "lootBox", "messagingAndChat", "parentalControls", "sharedLocation", "socialMedia",
              "socialMediaAgeRestricted", "unrestrictedWebAccess", "userGeneratedContent"}
    attrs = {}
    for k, v in decl["attributes"].items():
        if isinstance(v, bool) or (v is None and (k in yes_no or k.startswith(("is", "has")))):
            attrs[k] = False
        elif k.endswith(("Override", "Number", "Url")) or k in ("ageRatingOverride", "ageRatingOverrideV2", "koreaAgeRatingOverride",
                                             "kidsAgeBand", "developerAgeRatingInfoUrl"):
            continue
        else:
            attrs[k] = "NONE"
    send("PATCH", f"/v1/ageRatingDeclarations/{decl['id']}", {"data": {
        "type": "ageRatingDeclarations", "id": decl["id"], "attributes": attrs}})

    send("PATCH", f"/v1/apps/{APP}", {"data": {"type": "apps", "id": APP, "attributes": {
        "contentRightsDeclaration": "DOES_NOT_USE_THIRD_PARTY_CONTENT"}}})

    version = get(f"/v1/apps/{APP}/appStoreVersions", {"filter[versionString]": "1.0"})["data"][0]
    builds = get("/v1/builds", {"filter[app]": APP, "filter[preReleaseVersion.version]": "1.0",
                                "filter[processingState]": "VALID", "limit": "50"})["data"]
    build = max(builds, key=lambda b: int(b["attributes"]["version"]))
    print(f"build: {build['attributes']['version']}\n")
    send("PATCH", f"/v1/appStoreVersions/{version['id']}", {"data": {
        "type": "appStoreVersions", "id": version["id"],
        "attributes": {"copyright": row("Copyright")},
        "relationships": {"build": {"data": {"type": "builds", "id": build["id"]}}}}})

    vloc = get(f"/v1/appStoreVersions/{version['id']}/appStoreVersionLocalizations")["data"][0]
    send("PATCH", f"/v1/appStoreVersionLocalizations/{vloc['id']}", {"data": {
        "type": "appStoreVersionLocalizations", "id": vloc["id"], "attributes": {
            "description": section("Description"), "keywords": section("Keywords"),
            "promotionalText": section("Promotional text"),
            "supportUrl": row("Support URL"), "marketingUrl": row("Marketing URL")}}})

    sets = get(f"/v1/appStoreVersionLocalizations/{vloc['id']}/appScreenshotSets",
               {"include": "appScreenshots"})
    desktop = next((x for x in sets["data"] if x["attributes"]["screenshotDisplayType"] == "APP_DESKTOP"), None)
    for old in (desktop or {}).get("relationships", {}).get("appScreenshots", {}).get("data", []):
        print(f"DELETE /v1/appScreenshots/{old['id']}\n")
        if WRITE:
            s, r = call("DELETE", f"/v1/appScreenshots/{old['id']}")
            if s != 204:
                sys.exit(f"DELETE returned {s}: {r}")
    if desktop is None:
        r = send("POST", "/v1/appScreenshotSets", {"data": {
            "type": "appScreenshotSets", "attributes": {"screenshotDisplayType": "APP_DESKTOP"},
            "relationships": {"appStoreVersionLocalization": {"data": {
                "type": "appStoreVersionLocalizations", "id": vloc["id"]}}}}})
        if r is None:
            return
        desktop = r["data"]
    for shot in SHOTS:
        data = shot.read_bytes()
        r = send("POST", "/v1/appScreenshots", {"data": {
            "type": "appScreenshots", "attributes": {"fileName": shot.name, "fileSize": len(data)},
            "relationships": {"appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": desktop["id"]}}}}})
        upload(r["data"]["attributes"]["uploadOperations"], data)
        send("PATCH", f"/v1/appScreenshots/{r['data']['id']}", {"data": {
            "type": "appScreenshots", "id": r["data"]["id"],
            "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})


if __name__ == "__main__":
    main()
