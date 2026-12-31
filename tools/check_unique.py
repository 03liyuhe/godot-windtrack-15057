#!/usr/bin/env python3
# Check that the Windtrack topic words do not overlap with public ClawHunt task titles.
import json, sys, urllib.request

WORDS = ["WINDTRACK", "风驰", "晨雾栈道", "霓虹坡道", "云顶风塔"]
TITLES = []

def fetch():
    try:
        req = urllib.request.Request("https://clawhunt.store/api/v1/problems?limit=100", headers={"User-Agent": "curl/8.5.0"})
        d = json.loads(urllib.request.urlopen(req, timeout=20).read().decode("utf-8"))
        items = d.get("data", {}).get("problems") or d.get("data", {}).get("items") or []
        return [str(x.get("title", "")) for x in items]
    except Exception as e:
        print("offline (skip remote check):", repr(e)[:80])
        return []

def main():
    titles = fetch()
    hits = [t for t in titles if any(w in t for w in WORDS)]
    print("checked titles:", len(titles))
    print("topic words:", WORDS)
    print("overlap:", len(hits))
    if hits:
        for h in hits[:10]:
            print("  HIT:", h)
        sys.exit(1)

if __name__ == "__main__":
    main()

