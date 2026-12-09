"""Sets SimpleCalc's price (free) and availability (every territory except mainland China).

    python3 -I asc_release.py         # print every request, send nothing
    python3 -I asc_release.py write   # send them; a field already set is skipped

Availability includes territories Apple adds later.
"""
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path.home() / "Dropbox/Development/Swift/Edgewise-Launch/tools"))
from asc import call  # noqa: E402

APP = "6844830217"
EXCLUDED = {"CHN"}
WRITE = len(sys.argv) > 1 and sys.argv[1] == "write"


def send(method, path, body):
    print(f"{method} {path}\n{json.dumps(body, ensure_ascii=False)[:400]}\n")
    if not WRITE:
        return
    s, r = call(method, path, body)
    if s not in (200, 201):
        sys.exit(f"{method} {path} returned {s}: {r}")
    print(f"  -> {s}\n")


def main():
    # Free: the USA's $0 price point as the base price, which sets every territory.
    s, sched = call("GET", f"/v1/apps/{APP}/appPriceSchedule")
    s, prices = call("GET", f"/v1/appPriceSchedules/{sched['data']['id']}/manualPrices") if s == 200 else (404, {})
    if s == 200 and prices.get("data"):
        print("price schedule: already has prices; skipped\n")
    else:
        s, pts = call("GET", f"/v1/apps/{APP}/appPricePoints", query={"filter[territory]": "USA", "limit": "200"})
        free = [p["id"] for p in pts["data"] if float(p["attributes"]["customerPrice"]) == 0]
        if len(free) != 1:
            sys.exit(f"expected one free USA price point, found {len(free)}")
        send("POST", "/v1/appPriceSchedules", {
            "data": {"type": "appPriceSchedules", "relationships": {
                "app": {"data": {"type": "apps", "id": APP}},
                "baseTerritory": {"data": {"type": "territories", "id": "USA"}},
                "manualPrices": {"data": [{"type": "appPrices", "id": "${price}"}]}}},
            "included": [{"type": "appPrices", "id": "${price}", "attributes": {"startDate": None},
                          "relationships": {"appPricePoint": {"data": {"type": "appPricePoints", "id": free[0]}}}}]})

    s, _ = call("GET", f"/v1/apps/{APP}/appAvailabilityV2")
    if s == 200:
        print("availability: already set; skipped\n")
    else:
        s, ts = call("GET", "/v1/territories", query={"limit": "200"})
        codes = sorted(t["id"] for t in ts["data"])  # Apple wants every territory, excluded ones as unavailable
        print(f"availability: {len(codes) - len(EXCLUDED)} of {len(codes)} territories, all but {sorted(EXCLUDED)}")
        send("POST", "/v2/appAvailabilities", {
            "data": {"type": "appAvailabilities", "attributes": {"availableInNewTerritories": True},
                     "relationships": {"app": {"data": {"type": "apps", "id": APP}},
                                       "territoryAvailabilities": {"data": [
                                           {"type": "territoryAvailabilities", "id": f"${{{c}}}"} for c in codes]}}},
            "included": [{"type": "territoryAvailabilities", "id": f"${{{c}}}", "attributes": {"available": c not in EXCLUDED},
                          "relationships": {"territory": {"data": {"type": "territories", "id": c}}}} for c in codes]})


if __name__ == "__main__":
    main()
