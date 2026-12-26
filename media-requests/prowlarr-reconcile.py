"""Reconcile the VPN indexers managed by this repository via Prowlarr's API."""

import json
import urllib.error
import urllib.request
import xml.etree.ElementTree as ET

BASE_URL = "http://prowlarr.media-requests.svc.cluster.local:9696/api/v1"
GLUETUN_HOST = "qbittorrent.media-requests.svc.cluster.local"
BYPARR_URL = "http://byparr.media-requests.svc.cluster.local:8191/"
MANUAL_PROFILE = "Byparr VPN - Manual search only"

# Display name, stock definition, creation priority, use the browser solver.
INDEXERS = (
    ("Torrent9", "torrent9", 35, False),
    ("TorrentsCSV", "TorrentsCSV", 35, False),
    ("kickasstorrents.to", "kickasstorrents-to", 35, True),
    ("Torrent Downloads", "torrentdownloads", 40, True),
    ("Uindex", "uindex", 40, True),
)


def api_key():
    key = ET.parse("/prowlarr/config.xml").findtext("ApiKey")
    if not key:
        raise RuntimeError("The Prowlarr configuration has no API key")
    return key


def api(path, method="GET", body=None):
    request = urllib.request.Request(
        BASE_URL + path,
        data=json.dumps(body).encode() if body is not None else None,
        headers={"X-Api-Key": API_KEY, "Content-Type": "application/json"},
        method=method,
    )
    try:
        with urllib.request.urlopen(request, timeout=100) as response:
            data = response.read()
            return json.loads(data) if data else None
    except urllib.error.HTTPError as error:
        # API validation errors may include URLs or credentials.
        raise RuntimeError(f"Prowlarr {method} {path} returned HTTP {error.code}") from None


def matching(rows, field, value):
    matches = [row for row in rows if row.get(field) == value]
    if len(matches) > 1:
        raise RuntimeError(f"More than one resource has {field}={value!r}")
    return matches[0] if matches else None


def ensure(path, fields, current=None, template=None):
    if current is None:
        return api(path, "POST", {**(template or {}), **fields})
    if any(current.get(key) != value for key, value in fields.items()):
        return api(f"{path}/{current['id']}", "PUT", {**current, **fields})
    return current


def ensure_proxy(name, implementation, tag, settings, proxies):
    path = "/indexerproxy"
    current = matching(proxies, "name", name)
    template = current or matching(api(path + "/schema"), "implementation", implementation)
    if template is None or template["implementation"] != implementation:
        raise RuntimeError(f"Expected {name!r} to use the {implementation} provider")
    missing = settings.keys() - {field["name"] for field in template["fields"]}
    if missing:
        raise RuntimeError(f"Missing settings on {name!r}: {', '.join(sorted(missing))}")
    fields = [
        {**field, "value": settings[field["name"]]} if field["name"] in settings else field
        for field in template["fields"]
    ]
    ensure(
        path, {"name": name, "tags": [tag], "fields": fields},
        current=current, template=template,
    )


def reconcile():
    tags = api("/tag")
    vpn = ensure("/tag", {"label": "vpn"}, matching(tags, "label", "vpn"))["id"]
    byparr = ensure("/tag", {"label": "byparr-vpn"}, matching(tags, "label", "byparr-vpn"))["id"]
    profiles = api("/appprofile")
    standard = matching(profiles, "name", "Standard")
    if standard is None:
        raise RuntimeError("The default Standard app profile is missing")
    manual = ensure(
        "/appprofile",
        {
            "name": MANUAL_PROFILE,
            "enableRss": False,
            "enableAutomaticSearch": False,
            "enableInteractiveSearch": True,
            "minimumSeeders": 1,
        },
        matching(profiles, "name", MANUAL_PROFILE),
    )
    proxies = api("/indexerproxy")
    ensure_proxy("Gluetun-VPN", "Http", vpn, {"host": GLUETUN_HOST, "port": 8888}, proxies)
    ensure_proxy("Byparr VPN", "FlareSolverr", byparr, {"host": BYPARR_URL, "requestTimeout": 45}, proxies)

    current_indexers = api("/indexer")
    schemas = None
    for name, definition, priority, use_byparr in INDEXERS:
        current = matching(current_indexers, "name", name)
        template = None
        if current is None:
            if schemas is None:
                schemas = api("/indexer/schema")
            template = matching(schemas, "definitionName", definition)
        if (current or template or {}).get("definitionName") != definition:
            raise RuntimeError(f"Missing or unexpected indexer definition for {name!r}")

        assigned_tags = set(current.get("tags", [])) if current else set()
        assigned_tags.add(vpn)
        if use_byparr:
            assigned_tags.add(byparr)
        else:
            assigned_tags.discard(byparr)
        fields = {"name": name, "enable": True, "tags": sorted(assigned_tags)}
        if use_byparr:
            fields["appProfileId"] = manual["id"]
        elif current is None:
            fields["appProfileId"] = standard["id"]
        if current is None:
            fields["priority"] = priority
        ensure("/indexer", fields, current, template)
        print(f"Verified {name}", flush=True)


if __name__ == "__main__":
    API_KEY = api_key()
    reconcile()
