import sys
import time
import urllib.request
import urllib.error


def check_application_health(url: str, timeout: int = 5) -> None:
    timestamp = time.strftime("%Y-%m-%d %H:%M:%S")
    start_time = time.time()

    try:
        req = urllib.request.Request(url, method="GET")
        with urllib.request.urlopen(req, timeout=timeout) as response:
            status_code = response.getcode()
            elapsed = round((time.time() - start_time) * 1000, 2)

            if 200 <= status_code < 400:
                print(
                    f"[{timestamp}] STATUS: UP | URL: {url} | "
                    f"HTTP Code: {status_code} | Response Time: {elapsed} ms"
                )
            else:
                print(
                    f"[{timestamp}] STATUS: DOWN | URL: {url} | "
                    f"HTTP Code: {status_code} | Response Time: {elapsed} ms"
                )

    except urllib.error.HTTPError as e:
        elapsed = round((time.time() - start_time) * 1000, 2)
        print(
            f"[{timestamp}] STATUS: DOWN | URL: {url} | "
            f"HTTP Error: {e.code} ({e.reason}) | Response Time: {elapsed} ms"
        )

    except urllib.error.URLError as e:
        print(
            f"[{timestamp}] STATUS: DOWN | URL: {url} | "
            f"Reason: {e.reason}"
        )

    except Exception as e:
        print(
            f"[{timestamp}] STATUS: DOWN | URL: {url} | "
            f"Unexpected Error: {e}"
        )


if __name__ == "__main__":
    target_url = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:4499"
    check_application_health(target_url)
