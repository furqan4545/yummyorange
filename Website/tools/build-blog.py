"""Build the claude-blog articles into the site.

    ~/.claude-blog-venv/bin/python tools/build-blog.py [slug ...]

Each guide's article lives in blog/<slug>/<slug>.md (written by claude-blog's researcher and writer agents), with its
hero.<ext> and any images beside it. This renders it with claude-blog's own renderer (blog_render.py, its page design)
and writes the page where the article's canonical says: public/<slug>.html for the posts from 2026, whose addresses Google
knows and which must never move, public/blog/<slug>.html for new posts. Run tools/make-guides.py first: it skips guides
that have an article here but still writes the hub, sitemap and llms.txt.

After rendering, the page is adjusted only where the site needs it:
- Images move to /assets/blog/<slug>/, since every page sits at the site root (the renderer assumes <canonical>/hero.jpg).
- app-demo.gif becomes the app's real looping MP4 (/assets/guides/<slug>.mp4), app-demo-<other>.gif another guide's loop,
  app-still.webp the existing still.
- An image that is an .mp4 becomes a player with sound; its poster is the .webp of the same name.
- Body images get lazy loading and their pixel size, as claude-blog's reviewer asked.
- A site bar (home, Guides, Get the app) goes above the article and a site footer (with the Compare links) below it.
- The BlogPosting's author and publisher become the YummyOrange Team Organization, and a BreadcrumbList is added.
- FAQPage markup is added for the article's FAQ section.
Markdown fix before rendering: a list right after a bold line in a quote box (Key Takeaways) needs a blank quote line,
or the renderer prints the bullets as one paragraph.
"""
import html
import json
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

from PIL import Image

WEB = pathlib.Path(__file__).resolve().parent.parent
BLOG, PUBLIC = WEB / "blog", WEB / "public"
SITE = "https://yummyorange.com"
RENDER = pathlib.Path.home() / ".claude/scripts/blog_render.py"
IMG_EXT = (".jpg", ".jpeg", ".png", ".webp", ".gif", ".svg", ".avif")
EXTRA_CSS = ("<style>.yo-demo{margin:1.75rem 0}.yo-demo video{display:block;width:100%;height:auto;border-radius:12px}"
             ".yo-clip{margin:1.75rem 0}.yo-clip video{display:block;width:auto;height:auto;max-width:100%;max-height:min(620px,80vh);"
             "margin-inline:auto;border-radius:12px;background:#000}"
             ".hero figcaption{padding:.55rem .9rem;font-size:.8125rem;line-height:1.45;color:var(--muted)}"
             ".hero figcaption a{color:inherit}"
             "article img[src*='/meme-']{display:block;width:auto;max-width:100%;max-height:min(560px,80vh);margin-inline:auto}"
             # The site bar and footer, in the article's own colours (light and dark), 44 px tap targets
             ".yo-bar{border-bottom:1px solid var(--border)}"
             ".yo-bar-in,.yo-foot-in{max-width:740px;margin:0 auto;padding:0 1.5rem}"
             ".yo-bar-in{display:flex;align-items:center;gap:4px;min-height:60px}"
             ".yo-brand{display:inline-flex;align-items:center;gap:10px;margin-right:auto;min-height:44px;color:var(--text);"
             "font-weight:600;font-size:1rem;text-decoration:none}.yo-brand img{border-radius:6px}"
             ".yo-bar a.yo-nav{display:inline-flex;align-items:center;min-height:44px;padding:0 12px;border-radius:10px;"
             "color:var(--muted);font-size:.9375rem;text-decoration:none}"
             ".yo-bar a.yo-nav:hover{color:var(--text);background:var(--code-bg)}"
             ".yo-bar a.yo-get{color:var(--bg);background:var(--accent);font-weight:600}"
             ".yo-bar a.yo-get:hover{color:var(--bg);background:var(--accent-deep)}"
             ".yo-foot{border-top:1px solid var(--border);padding:2rem 0 calc(2.5rem + env(safe-area-inset-bottom,0px));"
             "font-size:.9375rem;color:var(--muted)}"
             ".yo-foot nav{display:flex;flex-wrap:wrap;gap:0 1.5rem;margin-bottom:.5rem}"
             ".yo-foot nav a{display:inline-flex;align-items:center;min-height:44px;color:var(--muted);text-decoration:none}"
             ".yo-foot nav a:hover{color:var(--text);text-decoration:underline}"
             ".yo-foot .yo-foot-label{display:inline-flex;align-items:center;min-height:44px;color:var(--text);font-weight:600}"
             ".yo-foot p{margin:1rem 0 0;font-size:.8125rem}.yo-foot p a{color:inherit}"
             "@media (max-width:600px){article pre code{white-space:pre-wrap;overflow-wrap:anywhere}}"
             "@media (max-width:420px){.yo-bar-in{padding:0 1rem}.yo-bar a.yo-nav{padding:0 10px}}</style>")

# Pages that compare YummyOrange with other apps: listed in every article's footer
COMPARE = [("tangerine-vs-yummyorange", "Tangerine vs YummyOrange"),
           ("tangerine-alternative", "Tangerine alternatives"),
           ("permute-alternative", "Permute alternatives"),
           ("best-free-file-converter-for-mac", "Best free converters")]

SITE_BAR = ('<header class="yo-bar"><div class="yo-bar-in">'
            '<a class="yo-brand" href="/"><img src="/assets/icon-256.webp" width="28" height="28" alt="">YummyOrange</a>'
            '<a class="yo-nav" href="/guides">Guides</a>'
            '<a class="yo-nav yo-get" href="/#download">Get the app</a></div></header>')



def faq_ld(page):
    """FAQPage markup for the article's FAQ section (its H3 questions and their answers). Google no longer shows FAQ
    rich results (May 2026), but the markup still names the questions for other search engines and AI assistants."""
    m = re.search(r'<h2 id="(?:faq|[a-z-]*questions)">.*?</h2>(.*?)(?=<h2[ >]|<!--bs-body:end-->)', page, re.S)
    if not m:
        return ""
    plain = lambda s: " ".join(html.unescape(re.sub(r"<[^>]+>", "", s)).split())
    items = [{"@type": "Question", "name": plain(q), "acceptedAnswer": {"@type": "Answer", "text": plain(a)}}
             for q, a in re.findall(r"<h3[^>]*>(.*?)</h3>(.*?)(?=<h3[ >]|$)", m.group(1), re.S) if plain(a)]
    if len(items) < 2:
        return ""
    data = json.dumps({"@context": "https://schema.org", "@type": "FAQPage", "mainEntity": items}, ensure_ascii=False)
    return '<script type="application/ld+json">' + data.replace("</", "<\\/") + "</script>\n"


TEAM = {"@type": "Organization", "@id": f"{SITE}/#team", "name": "YummyOrange Team", "url": f"{SITE}/about",
        "logo": f"{SITE}/assets/apple-touch-icon.png"}


def schema(page, slug):
    """The renderer's BlogPosting names the byline "YummyOrange Team" as a Person and gives no publisher; make the
    YummyOrange Team Organization both author and publisher, and add a BreadcrumbList that matches the site bar
    (YummyOrange > Guides > this guide)."""
    m = re.search(r'<script type="application/ld\+json">(\{[^<]*"@type": "BlogPosting".*?)</script>', page)
    if not m:
        sys.exit(f"{slug}: no BlogPosting JSON-LD; update build-blog.py")
    post = json.loads(m.group(1))
    post["author"] = TEAM
    post["publisher"] = {"@id": TEAM["@id"]}
    post["isPartOf"] = {"@id": f"{SITE}/#site"}
    crumbs = {"@context": "https://schema.org", "@type": "BreadcrumbList", "itemListElement": [
        {"@type": "ListItem", "position": 1, "name": "YummyOrange", "item": f"{SITE}/"},
        {"@type": "ListItem", "position": 2, "name": "Guides", "item": f"{SITE}/guides"},
        {"@type": "ListItem", "position": 3, "name": post["headline"], "item": f"{SITE}/{where(slug)}"}]}
    ld = lambda d: '<script type="application/ld+json">' + json.dumps(d, ensure_ascii=False).replace("</", "<\\/") + "</script>"
    return page.replace(m.group(0), ld(post) + "\n" + ld(crumbs), 1)


def where(slug):
    """The page's path on the site, from the article's canonical: "<slug>", or "blog/<slug>" for new posts."""
    m = re.search(r'^canonical: "' + re.escape(SITE) + r'/((?:blog/)?' + re.escape(slug) + r')"', (BLOG / slug / f"{slug}.md").read_text(encoding="utf-8"), re.M)
    if not m:
        sys.exit(f"{slug}: canonical must be {SITE}/{slug} or {SITE}/blog/{slug}")
    return m.group(1)


def site_foot(slug):
    def link(href, text):
        cur = ' aria-current="page"' if href.lstrip("/") == slug else ""
        return f'<a href="{href}"{cur}>{text}</a>'
    compare = "".join(link(f"/{s}", t) for s, t in COMPARE)
    return ('<footer class="yo-foot"><div class="yo-foot-in">'
            '<nav aria-label="Footer">' + link("/", "YummyOrange") + link("/guides", "Guides")
            + link("/release-notes", "Release notes") + link("/about", "About") + link("/privacy", "Privacy policy")
            + link("https://github.com/furqan4545/yummyorange", "GitHub") + '</nav>'
            '<nav aria-label="Compare"><span class="yo-foot-label">Compare</span>' + compare + '</nav>'
            '<p>© 2026 <a href="https://epoxlab.com">Epoxlab LLC</a>, maker of YummyOrange. '
            'Mac and macOS are trademarks of Apple Inc.</p></div></footer>')


CREDIT = re.compile(r"^Hero: (?:File:)?(?P<title>.+?) by (?P<author>.+?), via (?P<via>[^(]+?) \((?P<url>https?://\S+?)\)\. "
                    r"License: (?P<lic>.+?) \((?P<licurl>\S*?)\)\.(?: |$)")


def hero_credit(src):
    """The hero's credit line from hero-credit.txt, shown under the hero as the About page promises."""
    f = src / "hero-credit.txt"
    if not f.exists():
        return ""
    m = CREDIT.match(f.read_text(encoding="utf-8").strip())
    if not m:
        sys.exit(f"{src.name}: hero-credit.txt is not in the expected form")
    title = re.sub(r"\.(jpe?g|png|webp|tiff?)$", "", m["title"], flags=re.I)
    author = m["author"]
    if "(Unsplash)" in title:  # Commons lists Unsplash photographers as "Name username"
        author = re.sub(r"\s+[a-z0-9_.-]+$", "", author) if len(author.split()) > 1 else author
    esc = lambda s: html.escape(s, quote=True)
    lic = m["lic"] if not m["licurl"].startswith("http") else f'<a href="{esc(m["licurl"])}">{esc(m["lic"])}</a>'
    lic = lic if m["lic"] != "Public domain" else "public domain"
    return (f'<figcaption>Photo: <a href="{esc(m["url"])}">{esc(title)}</a> by {esc(author)}, '
            f'{lic}, via {esc(m["via"])}. Cropped.</figcaption>')


KICKER_WORDS = {"webp": "WebP", "mac": "Mac", "iphone": "iPhone", "pdf": "PDF", "heic": "HEIC"}


def kicker(md):
    """The first tag as written (the renderer title-cases it, so MP3 became Mp3)."""
    m = re.search(r"^tags:\s*\[\s*\"([^\"]+)\"", md, re.M)
    if not m:
        return None
    words = [KICKER_WORDS.get(w.lower(), w) for w in m.group(1).split()]
    words[0] = words[0][:1].upper() + words[0][1:]
    return " ".join(words)


def fix_markdown(md):
    out = []
    for line in md.split("\n"):
        if out and re.match(r">\s*[-*]\s", line) and out[-1].startswith(">") and not re.match(r">\s*([-*]\s|$)", out[-1]):
            out.append(">")
        out.append(line)
    return "\n".join(out)


def build(slug):
    src = BLOG / slug
    md = src / f"{slug}.md"
    text = fix_markdown(md.read_text(encoding="utf-8"))
    local = sorted(set(re.findall(r"!\[[^\]]*\]\(([^)\s:]+)\)", text)))
    heroes = [p for p in src.iterdir() if p.stem == "hero" and p.suffix in (".jpg", ".jpeg", ".png", ".webp")]
    with tempfile.TemporaryDirectory() as tmp:
        tmp = pathlib.Path(tmp)
        (tmp / f"{slug}.md").write_text(text, encoding="utf-8")
        for h in heroes:
            shutil.copy2(h, tmp / h.name)
        r = subprocess.run([sys.executable, str(RENDER), "--md", str(tmp / f"{slug}.md"), "--out-dir", str(tmp),
                            "--pdf-engine", "none"], capture_output=True, text=True)
        if r.returncode != 0 or not (tmp / f"{slug}.html").exists():
            sys.exit(f"{slug}: render failed\n{r.stdout}\n{r.stderr}")
        page = (tmp / f"{slug}.html").read_text(encoding="utf-8")
        warnings = [l for l in r.stderr.splitlines() if l.strip()]

    assets = PUBLIC / "assets/blog" / slug
    if assets.exists():
        shutil.rmtree(assets)
    assets.mkdir(parents=True)
    page = page.replace(f"{SITE}/{where(slug)}/", f"{SITE}/assets/blog/{slug}/")
    for h in heroes:
        shutil.copy2(h, assets / h.name)
        page = page.replace(f'src="{h.name}"', f'src="/assets/blog/{slug}/{h.name}" fetchpriority="high"')
    credit = hero_credit(src)
    if credit:
        page, n = re.subn(r'(<figure class="hero"><img\b[^>]*>)(</figure>)', lambda m: m.group(1) + credit + m.group(2), page, count=1)
        if n != 1:
            sys.exit(f"{slug}: no hero figure for the credit")
    label = kicker(text)
    if label:
        page = re.sub(r'<p class="kicker">[^<]*</p>', f'<p class="kicker">{html.escape(label)}</p>', page, count=1)

    def image(m):
        tag = m.group(0)
        name = html.unescape(re.search(r'src="([^"]+)"', tag).group(1))
        alt = re.search(r'alt="([^"]*)"', tag)
        alt = alt.group(1) if alt else ""
        demo = re.fullmatch(r"app-demo(?:-([a-z0-9-]+))?\.gif", name)
        if demo:  # app-demo.gif is this guide's own loop; app-demo-<slug>.gif borrows another guide's
            loop = demo.group(1) or slug
            if not (PUBLIC / "assets/guides" / f"{loop}.mp4").exists():
                sys.exit(f"{slug}: no /assets/guides/{loop}.mp4 for {name}")
            return (f'<figure class="yo-demo"><video src="/assets/guides/{loop}.mp4" width="800" height="500" autoplay muted '
                    f'loop playsinline preload="metadata" aria-label="{alt}"></video></figure>')
        if name.endswith(".mp4") and "/" not in name:
            for f in (src / name, (src / name).with_suffix(".webp")):
                if not f.exists():
                    sys.exit(f"{slug}: {f.name} is missing from blog/{slug}/")
                shutil.copy2(f, assets / f.name)
            with Image.open((src / name).with_suffix(".webp")) as im:
                size = f'width="{im.width}" height="{im.height}"'
            url = f"/assets/blog/{slug}/{name}"
            return (f'<figure class="yo-clip"><video src="{url}" poster="{url[:-4]}.webp" {size} controls playsinline '
                    f'preload="none" aria-label="{alt}"></video></figure>')
        if name == "app-still.webp":
            path, url = PUBLIC / "assets/guides" / f"{slug}.webp", f"/assets/guides/{slug}.webp"
        elif "://" in name or name.startswith("/"):
            return tag
        else:
            f = src / name
            if not f.exists():
                sys.exit(f"{slug}: image {name} is missing from blog/{slug}/")
            shutil.copy2(f, assets / f.name)
            path, url = f, f"/assets/blog/{slug}/{f.name}"
        if path.suffix == ".svg":
            box = re.search(r'viewBox="[\d.]+ [\d.]+ ([\d.]+) ([\d.]+)"', path.read_text(encoding="utf-8"))
            size = f' width="{round(float(box.group(1)))}" height="{round(float(box.group(2)))}"' if box else ""
        else:
            with Image.open(path) as im:
                size = f' width="{im.width}" height="{im.height}"'
        return f'<img alt="{alt}" src="{url}"{size} loading="lazy" decoding="async">'

    page = re.sub(r'<p>(<img\b[^>]*src="(?:app-demo(?:-[a-z0-9-]+)?\.gif|[a-z0-9-]+\.mp4)"[^>]*>)</p>', r"\1", page)
    page = re.sub(r'<img\b(?![^>]*fetchpriority)[^>]*>', image, page)
    page = schema(page, slug)
    page = page.replace("</head>", faq_ld(page) + EXTRA_CSS + "\n</head>", 1)
    for old, new in (("<body>\n<article>", "<body>\n" + SITE_BAR + "\n<main id=\"main\">\n<article>"),
                     ("</article>\n</body>", "</article>\n</main>\n" + site_foot(slug) + "\n</body>")):
        if page.count(old) != 1:
            sys.exit(f"{slug}: the page no longer has {old!r}; update build-blog.py")
        page = page.replace(old, new)
    for name in local:
        if not re.fullmatch(r"app-demo(-[a-z0-9-]+)?\.gif|app-still\.webp", name) and f'src="{name}"' in page:
            sys.exit(f"{slug}: {name} was not moved")
    (PUBLIC / "blog").mkdir(exist_ok=True)
    (PUBLIC / f"{where(slug)}.html").write_text(page, encoding="utf-8")
    words = len(re.sub(r"<[^>]+>", " ", re.search(r"<article.*</article>", page, re.S).group(0)).split())
    print(f"{slug}: {words} words, {len(local)} images" + (f"; renderer: {'; '.join(warnings)}" if warnings else ""))


slugs = sys.argv[1:] or sorted(p.name for p in BLOG.iterdir() if (p / f"{p.name}.md").exists())
for s in slugs:
    build(s)
