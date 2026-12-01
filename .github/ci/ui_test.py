"""End-to-end UI test of the CampReady LOCAL_DEMO web build (in-memory backend).

Serves the build on localhost, drives it with Playwright Chromium through
Flutter's accessibility tree, screenshots every step, and checks every one of
the 100 documented routes. Usage: python3 ui_test.py <web_dir> <docs/ROUTES.md or routes.json> <out_dir>
Open-Meteo is answered with a fixed forecast and other outside hosts are
blocked, so results don't depend on the network.
"""
import functools
import http.server
import json
import os
import socketserver
import sys
import threading
import time
import traceback

from playwright.sync_api import sync_playwright

WEB, ROUTES, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(OUT, exist_ok=True)
PORT = 8765
BASE = f"http://localhost:{PORT}"
EMAIL, PASSWORD = "john.doe@example.com", "campready123"  # seeded fixture in lib/services/local_store.dart


class SPA(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def send_head(self):
        path = self.translate_path(self.path)
        if not os.path.exists(path):
            self.path = "/index.html"
        return super().send_head()


def serve():
    handler = functools.partial(SPA, directory=WEB)
    socketserver.TCPServer.allow_reuse_address = True
    httpd = socketserver.TCPServer(("127.0.0.1", PORT), handler)
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    return httpd


results = []  # (name, ok, note)
mocked, external = [], []
console_errors = []


def record(name, ok, note=""):
    results.append((name, ok, note))
    print(("PASS " if ok else "FAIL ") + name + (f" — {note}" if note else ""), flush=True)


class App:
    def __init__(self, page):
        self.p = page
        self.n = 0

    def shot(self, label):
        self.n += 1
        fn = f"{self.n:02d}-{label}.png"
        self.p.screenshot(path=os.path.join(OUT, fn))
        return fn

    def semantics(self):
        # Turn on Flutter's accessibility tree so elements are addressable.
        self.p.wait_for_function("document.querySelector('flt-glass-pane, flutter-view') !== null", timeout=30000)
        for _ in range(20):
            if self.p.locator("flt-semantics").count() > 3:
                return
            ph = self.p.locator("flt-semantics-placeholder")
            if ph.count():
                ph.first.dispatch_event("click")
            time.sleep(0.5)

    def wait_text(self, text, timeout=15):
        end = time.time() + timeout
        while time.time() < end:
            if self.find(text) is not None:
                return True
            time.sleep(0.3)
        return False

    def find(self, text):
        p = self.p
        for loc in (
            p.get_by_role("button", name=text, exact=True),
            p.get_by_role("link", name=text, exact=True),
            p.get_by_role("textbox", name=text, exact=True),
            p.get_by_role("button", name=text),
            p.get_by_text(text, exact=True),
            p.get_by_label(text, exact=True),
            p.get_by_text(text),
            p.locator(f"[aria-label*=\"{text}\"]"),
        ):
            try:
                if loc.count() and loc.first.is_visible():
                    return loc.first
            except Exception:
                pass
        return None

    def tap(self, text, timeout=15):
        if not self.wait_text(text, timeout):
            raise AssertionError(f"'{text}' not found on {self.p.url}")
        el = self.find(text)
        el.scroll_into_view_if_needed(timeout=3000)
        el.click(timeout=5000)
        time.sleep(0.8)

    def fill(self, label, value):
        if not self.wait_text(label, 10):
            raise AssertionError(f"field '{label}' not found")
        self.find(label).click()
        time.sleep(0.3)
        self.p.keyboard.press("Control+A")
        self.p.keyboard.type(value, delay=15)
        time.sleep(0.2)

    def visible_text(self):
        return self.p.evaluate(
            "[...document.querySelectorAll('flt-semantics')].map(e => (e.getAttribute('aria-label')||'') + ' ' + (e.innerText||'')).join('\\n')"
        )

    def nav(self, path):
        """Navigate inside the running app without reloading (keeps sign-in)."""
        self.p.evaluate(
            "p => { history.pushState(null, '', p); dispatchEvent(new PopStateEvent('popstate', {state: null})); }",
            path,
        )
        time.sleep(1.2)


def load_routes(path):
    if path.endswith(".json"):
        return json.load(open(path))
    import re
    rows = []
    for line in open(path, encoding="utf-8"):
        if not line.startswith("| ") or line.startswith("| Screen") or line.startswith("| ---"):
            continue
        c = [x.strip() for x in line.strip().strip("|").split("|")]
        m = re.search(r"`([^`]+)`", c[2])
        rows.append(dict(title=c[0], name=c[1].strip("`"), path=m.group(1) if m else c[2], access=c[3]))
    return rows


def step(name, fn):
    try:
        fn()
        record(name, True)
        return True
    except Exception as e:  # keep going so one failure doesn't hide the rest
        record(name, False, f"{type(e).__name__}: {str(e).splitlines()[0][:160]}")
        return False


def main():
    httpd = serve()
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        ctx = browser.new_context(
            viewport={"width": 412, "height": 915},
            device_scale_factor=1,
            geolocation={"latitude": 37.0, "longitude": -122.06},
            permissions=["geolocation"],
        )
        def meteo(route):
            from urllib.parse import urlparse, parse_qs
            import datetime as dt
            q = parse_qs(urlparse(route.request.url).query)
            a = dt.date.fromisoformat(q["start_date"][0]); b = dt.date.fromisoformat(q["end_date"][0])
            days = [(a + dt.timedelta(days=i)).isoformat() for i in range((b - a).days + 1)]
            n = len(days)
            body = {"daily": {"time": days, "weather_code": [61, 3, 0, 2, 51, 0, 1][:n] + [0] * max(0, n - 7),
                              "temperature_2m_max": [60 + i for i in range(n)], "temperature_2m_min": [45 + i for i in range(n)],
                              "precipitation_probability_max": [70, 20, 5, 10, 40, 0, 0][:n] + [0] * max(0, n - 7),
                              "wind_speed_10m_max": [12] * n}}
            mocked.append(route.request.url)
            route.fulfill(status=200, content_type="application/json", body=json.dumps(body),
                          headers={"Access-Control-Allow-Origin": "*"})
        ctx.route("https://api.open-meteo.com/**", meteo)
        ctx.route(lambda url: not url.startswith(BASE) and "open-meteo" not in url, lambda r: (external.append(r.request.url), r.abort()))
        page = ctx.new_page()
        page.on("console", lambda m: console_errors.append(f"[{m.type}] {m.text}") if m.type == "error" and "Failed to load resource" not in m.text else None)
        page.on("pageerror", lambda e: console_errors.append(f"[pageerror] {e}"))
        app = App(page)

        # 1. Cold start: splash then welcome
        def cold_start():
            page.goto(BASE + "/", wait_until="load")
            time.sleep(1.2)
            app.shot("splash-mid-animation")
            page.wait_for_url("**/welcome", timeout=20000)
            app.semantics()
            assert app.wait_text("Get started"), "Welcome buttons missing"
            app.shot("welcome")
        step("Cold start: animated splash then Welcome", cold_start)

        # 2. Guest browsing
        def guest():
            app.tap("Explore as a guest")
            page.wait_for_url("**/guest", timeout=10000)
            app.shot("guest-explore")
            app.tap("Redwood Grove")
            page.wait_for_url("**/campsite/redwood-grove", timeout=10000)
            app.shot("campsite-detail")
        step("Guest: Explore → Redwood Grove", guest)

        # 3. Sign-in validation and sign in with the seeded demo account
        def signin():
            page.goto(BASE + "/signin", wait_until="load")
            app.semantics()
            app.tap("Sign in")
            time.sleep(0.5)
            txt = app.visible_text()
            app.shot("signin-validation")
            assert "Enter Email" in txt or "Enter email" in txt.lower(), "no validation message"
            app.fill("Email", EMAIL)
            app.fill("Password", PASSWORD)
            app.tap("Sign in")
            page.wait_for_url("**/explore*", timeout=15000)
            app.shot("signed-in-explore")
        signed_in = step("Sign in: validation, then seeded account", signin)

        # 4. GPS: Use my location sorts by distance
        def gps():
            app.tap("Use my location")
            time.sleep(2)
            app.shot("use-my-location")
            txt = app.visible_text()
            assert " mi" in txt or "away" in txt.lower(), "no distance labels after location"
        step("GPS: Use my location shows distances", gps)

        # 5. Booking flow
        def booking():
            app.nav("/explore")
            app.tap("Redwood Grove")
            page.wait_for_url("**/campsite/redwood-grove*", timeout=10000)
            app.tap("Check availability")
            app.shot("availability")
            app.tap("Choose dates")
            time.sleep(1)
            app.shot("date-picker")
            # pick 3 and 5 days from today by the day button's full label
            import datetime as dt
            today = dt.date.today()
            for d in (today + dt.timedelta(days=3), today + dt.timedelta(days=5)):
                label = f"{d.day}, {d.strftime('%A')}, {d.strftime('%B')} {d.day}, {d.year}"
                page.get_by_text(label, exact=True).first.click()
                time.sleep(0.4)
            app.shot("dates-picked")
            app.tap("Done")
            app.tap("Use selected dates")
            app.shot("review")
            txt = app.visible_text()
            assert "2 nights" in txt, "review should show 2 nights"
            app.tap("Request to book")
            if app.wait_text("Book with fee", 4):
                app.shot("fee-popup")
                app.tap("Book with fee")
            time.sleep(1.5)
            app.shot("booking-confirmed")
        booked = step("Booking: dates → review → request to book", booking)

        # 6. Trip, sharing, alerts, profile, Plus
        def trips():
            app.nav("/trips")
            time.sleep(1)
            app.shot("trips")
            assert app.wait_text("Redwood Grove", 5), "booked trip not listed"
            app.tap("Redwood Grove")
            time.sleep(1)
            app.shot("trip-detail")
            app.tap("Trip conditions")
            time.sleep(1.5)
            app.shot("trip-conditions")
            page.go_back(); time.sleep(1)
            app.tap("Share & group")
            app.shot("share-group")
            app.fill("Invitation email", "friend@example.com")
            app.tap("Send invitation")
            time.sleep(1.5)
            app.shot("invited")
            assert app.wait_text("Invitation sent", 5), "no confirmation after sending"
            app.tap("People on this trip")
            time.sleep(1)
            app.shot("people-on-trip")
            assert "friend@example.com" in app.visible_text(), "invitee not listed under People on this trip"
        step("Trip: open, share & group, invite by email", trips)

        def tabs():
            app.nav("/trips")
            time.sleep(1)
            for t in ("Saved", "Alerts", "Profile"):
                app.tap(t)
                time.sleep(1)
                app.shot(t.lower())
            app.tap("Explore Plus")
            time.sleep(1)
            app.shot("plus")
            assert app.wait_text("Try Plus", 5), "Plus screen missing"
        step("Tabs: Saved, Alerts, Profile, Plus", tabs)

        def gps_denied():
            c2 = browser.new_context(viewport={"width": 412, "height": 915})
            c2.route(lambda url: not url.startswith(BASE), lambda r: r.abort())
            p2 = c2.new_page()
            a2 = App(p2)
            p2.goto(BASE + "/guest", wait_until="load")
            a2.semantics()
            a2.tap("Use my location")
            time.sleep(3)
            a2.shot("location-denied-fallback")
            txt = a2.visible_text()
            c2.close()
            assert any(k in txt for k in ("Pick your destination", "destination", "Search by city")), "no fallback after denial"
        step("GPS denied: falls back to destination search", gps_denied)

        # 7. Deep link while signed out (fresh load = signed out in LOCAL_DEMO)
        def deeplink():
            page.goto(BASE + "/trips/trip_demo_Redwood_Grove", wait_until="load")
            page.wait_for_url("**/authgate**", timeout=30000)
            assert "from=" in page.url and "trips" in page.url, page.url
            app.semantics()
            app.shot("deeplink-authgate")
        step("Deep link while signed out → auth gate with return path", deeplink)

        # 8. Every documented route renders (fresh load each; signed-out view)
        routes = load_routes(ROUTES)
        route_rows = []
        for r in routes:
            path = r["path"].replace(":siteId", "redwood-grove").replace(":tripId", "trip_demo_Redwood_Grove")
            before = len(console_errors)
            try:
                page.goto(BASE + path, wait_until="load")
                page.wait_for_function("document.querySelector('flt-glass-pane, flutter-view') !== null", timeout=20000)
                time.sleep(2.5)
                landed = page.url.replace(BASE, "")
                errs = [e for e in console_errors[before:] if "favicon" not in e and "fonts.gstatic" not in e]
                ok = not errs
                route_rows.append((r["name"], r["access"], path, landed, "ok" if ok else "; ".join(errs)[:200]))
            except Exception as e:
                route_rows.append((r["name"], r["access"], path, "-", f"ERROR {type(e).__name__}"))
        bad = [x for x in route_rows if x[4] != "ok"]
        record(f"All {len(route_rows)} routes load without errors", not bad, f"{len(bad)} with errors" if bad else "")
        with open(os.path.join(OUT, "routes.tsv"), "w") as f:
            f.write("name\taccess\topened\tlanded on\tresult\n")
            for row in route_rows:
                f.write("\t".join(row) + "\n")

        browser.close()
    httpd.shutdown()

    with open(os.path.join(OUT, "summary.txt"), "w") as f:
        for name, ok, note in results:
            f.write(("PASS " if ok else "FAIL ") + name + (f" — {note}" if note else "") + "\n")
        f.write("\nConsole errors:\n" + "\n".join(console_errors[:50]) + "\n")
        f.write(f"\nOpen-Meteo calls answered with a fixture: {len(mocked)}\nOther external requests blocked: {len(external)}\n")
        f.write("\n".join(sorted(set(u.split('?')[0] for u in external))) + "\n")
    passed = sum(1 for _, ok, _ in results if ok)
    print(f"\n{passed}/{len(results)} UI checks passed")
    return passed == len(results)


if __name__ == "__main__":
    try:
        sys.exit(0 if main() else 1)
    except SystemExit:
        raise
    except Exception:
        traceback.print_exc()
        sys.exit(2)
