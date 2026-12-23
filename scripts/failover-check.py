#!/usr/bin/env python3
"""Read-only DNS + HTTP check for a failover domain.

Resolves the domain, then probes the health path over HTTP.
Useful during failover/failback to confirm which endpoint answers.

Usage:
    python3 scripts/failover-check.py --domain app.example.com
    python3 scripts/failover-check.py --domain app.example.com --path /health
"""

import argparse
import socket
import sys
import urllib.error
import urllib.request


def resolve(domain: str) -> list[str]:
    infos = socket.getaddrinfo(domain, 443, proto=socket.IPPROTO_TCP)
    return sorted({info[4][0] for info in infos})


def probe(url: str, timeout: float = 10.0) -> int:
    request = urllib.request.Request(url, headers={"User-Agent": "dr-failover-check/1.0"})
    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
            return response.status
    except urllib.error.HTTPError as exc:
        return exc.code
    except (urllib.error.URLError, TimeoutError, OSError):
        return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--domain", required=True, help="Domain to check, e.g. app.example.com")
    parser.add_argument("--path", default="/health", help="Health path (default /health)")
    parser.add_argument("--scheme", default="https", choices=["http", "https"])
    args = parser.parse_args()

    try:
        addresses = resolve(args.domain)
    except socket.gaierror as exc:
        print(f"FAIL DNS resolution for {args.domain}: {exc}")
        return 1

    print(f"{args.domain} resolves to: {', '.join(addresses)}")
    url = f"{args.scheme}://{args.domain}{args.path}"
    status = probe(url)
    if 200 <= status < 400:
        print(f"OK   {status}  {url}")
        return 0
    print(f"FAIL {status or 'no-response'}  {url}")
    return 1


if __name__ == "__main__":
    sys.exit(main())
