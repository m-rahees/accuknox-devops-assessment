#!/usr/bin/env python3

import argparse
import sys
import time
import urllib.error
import urllib.request


def check_application(url, timeout):
    """Check application availability and HTTP response."""

    print("=" * 55)
    print("          APPLICATION HEALTH CHECK")
    print("=" * 55)
    print(f"Target URL : {url}")

    request = urllib.request.Request(
        url,
        headers={"User-Agent": "DevOps-Health-Checker/1.0"},
        method="GET"
    )

    start_time = time.perf_counter()

    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
            status_code = response.status
            response_time = (time.perf_counter() - start_time) * 1000

            print(f"HTTP Status: {status_code}")
            print(f"Response Time: {response_time:.2f} ms")

            if 200 <= status_code < 400:
                print("Application Status: UP")
                print("=" * 55)
                return 0

            print("Application Status: DOWN")
            print("=" * 55)
            return 1

    except urllib.error.HTTPError as error:
        response_time = (time.perf_counter() - start_time) * 1000

        print(f"HTTP Status: {error.code}")
        print(f"Response Time: {response_time:.2f} ms")
        print("Application Status: DOWN")
        print("=" * 55)
        return 1

    except (urllib.error.URLError, TimeoutError, OSError) as error:
        response_time = (time.perf_counter() - start_time) * 1000

        print(f"Error: {error}")
        print(f"Response Time: {response_time:.2f} ms")
        print("Application Status: DOWN")
        print("=" * 55)
        return 1


def main():
    parser = argparse.ArgumentParser(
        description="Check the HTTP health of a web application."
    )

    parser.add_argument(
        "url",
        help="Application URL, e.g. http://127.0.0.1:4499"
    )

    parser.add_argument(
        "--timeout",
        type=float,
        default=5,
        help="Request timeout in seconds (default: 5)"
    )

    args = parser.parse_args()

    if not args.url.startswith(("http://", "https://")):
        parser.error("URL must start with http:// or https://")

    if args.timeout <= 0:
        parser.error("Timeout must be greater than zero")

    sys.exit(check_application(args.url, args.timeout))


if __name__ == "__main__":
    main()
