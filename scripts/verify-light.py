"""Check actual rendered artifacts; development only: Pillow, PyMuPDF."""
from pathlib import Path
import json
import argparse
import shutil
from PIL import Image, ImageDraw
import pymupdf
ROOT=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument("--output",default="build")
args=parser.parse_args()
BUILD=(ROOT/args.output).resolve()
checks=[]
def check(name, passed):
    assert passed, name
    checks.append(name)
with Image.open(ROOT/"assets/logo-wide.png") as original, Image.open(ROOT/"assets/logo.png") as cropped:
    expected=original.crop(original.getchannel("A").getbbox())
    check("alpha crop exact pixels", expected.size==cropped.size and expected.tobytes()==cropped.tobytes())
with pymupdf.open(BUILD/"showcase.pdf") as doc:
    check("showcase 18 physical pages",len(doc)==18)
    texts=[p.get_text() for p in doc]
    fonts={s["font"] for p in doc for b in p.get_text("dict")["blocks"] for l in b.get("lines",[]) for s in l["spans"]}
    check("LINE Seed 400 700 800 embedded",all("LINESeedJP_OTF-"+w in fonts for w in ("Regular","Bold","ExtraBold")))
    check("JetBrains Mono embedded",any("JetBrainsMono" in f for f in fonts))
    check("automatic section numbering", "01" in texts[1] and "02" in texts[5])
    check("final logical slide 14 of 14",texts[-2].splitlines()[-2:]==["14","14"])
    check("logo on every slide",all(any(b.get("type")==1 for b in p.get_text("dict")["blocks"]) for p in doc))
    def separators(page):
        return [d for d in page.get_drawings() if d.get("color") and abs(d.get("width", 0)-1)<.01 and d["rect"].y0>page.rect.height-116]
    for index, expected in ((0,1),(1,2),(2,2),(6,2),(17,0)):
        p=doc[index]
        check(f"page {index+1} vector separators",len(separators(p))==expected)
        for slash in separators(p):
            check(f"page {index+1} slash dimensions",abs(slash["rect"].width-4)<.01 and abs(slash["rect"].height-8)<.01)
            _, start, end=slash["items"][0]
            check(f"page {index+1} slash direction",end.x>start.x and end.y<start.y)

        footer=[s for b in p.get_text("dict")["blocks"] for l in b.get("lines",[]) for s in l["spans"] if abs(s["size"]-13)<.1 and s["bbox"][1]>p.rect.height-116]
        check(f"page {index+1} no separator glyphs",all("|" not in s["text"] and ">" not in s["text"] for s in footer))
        if footer:
            center=(footer[0]["bbox"][1]+footer[0]["bbox"][3])/2
            check(f"page {index+1} separator centered",all(abs((d["rect"].y0+d["rect"].y1)/2-center)<3 for d in separators(p)))
    p=doc[2]
    title=next(s for b in p.get_text("dict")["blocks"] for l in b.get("lines",[]) for s in l["spans"] if abs(s["size"]-28)<.1)
    rule=next(d for d in p.get_drawings() if d.get("width")==3 and d["rect"].width>700)
    gap=rule["rect"].y0-1.5-title["bbox"][3]
    check("heading rule at least five points",gap>=4.99)
    # Chapter text belongs exclusively to the bottom row on ordinary slides.
    for index, chapter in ((2, "Design & Structure"), (6, "Implementation")):
        p = doc[index]
        hits = p.search_for(chapter)
        check(f"page {index+1} chapter only in footer", bool(hits) and all(h.y0 > p.rect.height-116 for h in hits))
        spans = [s for b in p.get_text("dict")["blocks"] for l in b.get("lines",[]) for s in l["spans"]]
        headings = [s for s in spans if abs(s["size"]-28)<.1]
        check(f"page {index+1} heading raised", bool(headings) and min(s["bbox"][1] for s in headings)<40)

    for i,p in enumerate(doc):
        for b in p.get_text("dict")["blocks"]:
            for line in b.get("lines",[]):
                for span in line["spans"]:
                    box=pymupdf.Rect(span["bbox"])
                    check(f"page {i+1} text bounds {span['text'][:12]}",box.x0>=16 and box.x1<=p.rect.width-16 and box.y0>=16 and box.y1<=p.rect.height-16)
                    if box.x0<p.rect.width-140 and box.y0<p.rect.height-116:
                        check(f"page {i+1} body above footer {span['text'][:12]}",box.y1<p.rect.height-116)
for name,count in (("meetup",9),("lightning-talk",9),("smoke",9),("animation",5),("aspect-ratio",5),("long-title",3),("handout",2),("closing-counts",6),("closing-off",5),("closing-disabled",2),("title-only",2)):
    with pymupdf.open(BUILD/(name+".pdf")) as doc: check(name+" page count",len(doc)==count)
# Long titles must wrap inside the footer without entering the indicator.
with pymupdf.open(BUILD/"footer-breadcrumb.pdf") as doc:
    for index in range(len(doc)-1):
        p=doc[index]
        footer=[span for b in p.get_text("dict")["blocks"] for line in b.get("lines",[]) for span in line["spans"] if abs(span["size"]-13)<.1 and span["bbox"][1]>p.rect.height-116]
        check(f"long breadcrumb page {index+1} visible",bool(footer))
        for span in footer:
            box=pymupdf.Rect(span["bbox"])
            check(f"long breadcrumb page {index+1} inside footer",box.y1<p.rect.height-p.rect.width*.02+2 and box.x1<p.rect.width-115)
with pymupdf.open(BUILD/"footer.pdf") as doc:
    check("footer none hides branding",not doc[0].get_image_info())

with pymupdf.open(BUILD/"footer-section-only.pdf") as doc:
    check("no metadata no separator",len(separators(doc[0]))==0)
    check("section only slash separator",len(separators(doc[2]))==1)

# The body starts 28pt below the painted lower edge of the rule.
with pymupdf.open(BUILD/"heading-spacing.pdf") as doc:
    check("spacing fixture three slides",len(doc)==3)
    for index,p in enumerate(doc):
        spans=[s for b in p.get_text("dict")["blocks"] for l in b.get("lines",[]) for s in l["spans"]]
        headings=[s for s in spans if abs(s["size"]-28)<.1]
        rule=next(d for d in p.get_drawings() if d.get("width")==3 and d["rect"].width>700)
        check(f"spacing page {index+1} descender clearance",rule["rect"].y0-1.5-max(s["bbox"][3] for s in headings)>=4.99)
        # PDF span boxes use nominal metrics: check painted descenders as well.
        scale = 4
        pix = p.get_pixmap(matrix=pymupdf.Matrix(scale, scale), alpha=False)
        image = Image.frombytes("RGB", (pix.width, pix.height), pix.samples)
        rule_top = rule["rect"].y0 - 1.5
        crop = image.crop((42*scale, 24*scale, int((p.rect.width-42)*scale), int(rule_top*scale)))
        ink = crop.convert("L").point(lambda value: 255 if value < 100 else 0).getbbox()
        check(f"spacing page {index+1} title ink present", ink is not None)
        check(f"spacing page {index+1} painted glyph-rule >=5pt", rule_top - 24 - ink[3]/scale >= 4.99)

        body=[s for s in spans if abs(s["size"]-23)<.1 and s["bbox"][1]>rule["rect"].y0]
        if index==2:
            region=next(d["rect"].y0 for d in p.get_drawings() if d.get("fill") and d["rect"].x0==42 and d["rect"].width>700)
        else:
            region=min(s["bbox"][1] for s in body)
        check(f"spacing page {index+1} body clearance",abs(region-rule["rect"].y0-1.5-28)<.02)
        check(f"spacing page {index+1} above footer",all(s["bbox"][3]<p.rect.height-116 for s in spans if s["bbox"][1]<p.rect.height-116))
    check("spacing multiline heading",len([s for b in doc[2].get_text("dict")["blocks"] for l in b.get("lines",[]) for s in l["spans"] if abs(s["size"]-28)<.1])>=2)

# Real text/background bounds for every vertical-rhythm adjacency.
def text_bounds(page, text):
    hits = page.search_for(text)
    check("spacing text present: " + text, bool(hits))
    return hits[0]

def code_boxes(page):
    return sorted((d["rect"] for d in page.get_drawings()
                   if d.get("fill") and all(abs(c - 245/255) < .001 for c in d["fill"])
                   and d["rect"].width > 300), key=lambda r: (r.y0, r.x0))

def gap(name, actual, expected):
    check(name, abs(actual - expected) < .03)

with pymupdf.open(BUILD/"vertical-spacing.pdf") as doc:
    check("vertical fixture twelve physical pages", len(doc) == 12)
    for index, page in enumerate(doc):
        spans = [s for b in page.get_text("dict")["blocks"] for l in b.get("lines", []) for s in l["spans"]]
        title = [s for s in spans if abs(s["size"] - 28) < .1]
        rule = next(d for d in page.get_drawings() if d.get("width") == 3 and d["rect"].width > 700)
        check(f"vertical page {index+1} title-rule >=5pt", rule["rect"].y0 - 1.5 - max(s["bbox"][3] for s in title) >= 4.99)
        boxes = code_boxes(page)
        if index in (0, 1, 4, 5, 7):
            gap(f"vertical page {index+1} rule-code", boxes[0].y0 - rule["rect"].y0 - 1.5, 28)
        for box in boxes:
            code = [pymupdf.Rect(s["bbox"]) for s in spans if abs(s["size"]-18) < .1 and box.contains(pymupdf.Point(s["bbox"][0], s["bbox"][1]))]
            check(f"vertical page {index+1} code text", bool(code))
            gap(f"vertical page {index+1} code top inset", min(c.y0 for c in code) - box.y0, 12)
            gap(f"vertical page {index+1} code bottom inset", box.y1 - max(c.y1 for c in code), 12)
        if index in (2, 6, 10, 11):
            before = ("Before paragraph." if index == 2 else "Before list item." if index == 6 else "Before reveal.")
            gap(f"vertical page {index+1} text-code", boxes[0].y0 - text_bounds(page, before).y1, 18)
        if index in (2, 7, 11):
            after = "After paragraph." if index == 2 else "After list item." if index == 7 else "After reveal."
            gap(f"vertical page {index+1} code-text", text_bounds(page, after).y0 - boxes[0].y1, 18)
        if index == 3:
            heading = text_bounds(page, "Inner heading")
            gap("body-heading 24pt", heading.y0 - text_bounds(page, "Before heading.").y1, 24)
            gap("heading-code collapses 16pt and 18pt to 18pt", boxes[0].y0 - heading.y1, 18)
        if index == 4:
            heading = text_bounds(page, "Following heading")
            gap("code-heading collapses 18pt and 24pt to 24pt", heading.y0 - boxes[0].y1, 24)
            gap("heading-body 16pt", text_bounds(page, "After heading.").y0 - heading.y1, 16)
        if index == 5:
            gap("code-code collapses to 18pt", boxes[1].y0 - boxes[0].y1, 18)
        if index == 8:
            heading = text_bounds(page, "Body heading")
            gap("body-heading 24pt without code", heading.y0 - text_bounds(page, "Before heading.").y1, 24)
            gap("heading-body 16pt without code", text_bounds(page, "After heading.").y0 - heading.y1, 16)
        if index == 9:
            check("two code columns", len(boxes) == 2)
            for side, box in zip(("Left", "Right"), boxes):
                gap(side + " column before code", box.y0 - text_bounds(page, side + " before.").y1, 18)
                gap(side + " column after code", text_bounds(page, side + " after.").y0 - box.y1, 18)
    check("reveal preserves code rectangle", code_boxes(doc[10]) == code_boxes(doc[11]))
    check("reveal hides then displays text", not doc[10].search_for("After reveal.") and bool(doc[11].search_for("After reveal.")))

# Check examples as well as fixtures: no main content in the footer/indicator band.
for name in ("showcase", "meetup", "lightning-talk", "heading-spacing", "vertical-spacing"):
    with pymupdf.open(BUILD/(name+".pdf")) as doc:
        for index, page in enumerate(doc):
            for block in page.get_text("dict")["blocks"]:
                for line in block.get("lines", []):
                    for span in line["spans"]:
                        box = pymupdf.Rect(span["bbox"])
                        if abs(span["size"]-13) < .1 or (box.x0 > page.rect.width-140 and box.y0 > page.rect.height-116):
                            continue  # Footer text and the native page indicator.
                        check(f"{name} page {index+1} main text above footer: {span['text'][:16]}", box.y1 < page.rect.height-116)
            for box in code_boxes(page):
                check(f"{name} page {index+1} code above footer", box.y1 < page.rect.height-116)

yellow=(252,238,33)
for index,expected in ((1,38),(2,38),(3,19),(7,19),(15,38)):
    with Image.open(BUILD/f"showcase-{index:02}.png") as source:
        im=source.convert("RGB"); w,h=im.size
        check(f"page {index} full HD",im.size==(1920,1080))
        probes=[lambda i:im.getpixel((w//2,i)),lambda i:im.getpixel((w//2,h-1-i)),lambda i:im.getpixel((i,h//2)),lambda i:im.getpixel((w-1-i,h//2))]
        values=[]
        for probe in probes:
            n=0
            while probe(n)==yellow:n+=1
            values.append(n)
        check(f"page {index} uniform edge thickness",max(values)-min(values)<=1 and all(abs(v-expected)<=1 for v in values))
for first,last in ((9,11),(12,13)):
    crops=[]
    for index in range(first,last+1):
        with Image.open(BUILD/f"showcase-{index:02}.png") as im:crops.append(im.crop((1620,790,1885,1045)).tobytes())
    check(f"overlays {first}-{last} identical indicator",len(set(crops))==1)
counts=json.loads((BUILD/"closing-counts.json").read_text(encoding="utf-8"))
check("five main logical pages then frozen closing",[v["current"] for v in counts]==[1,2,3,4,5,5] and all(v["total"]==5 for v in counts))
check("closing uses native appendix and freeze",counts[-1]["appendix"] and counts[-1]["frozen"])
off=json.loads((BUILD/"closing-off-counts.json").read_text(encoding="utf-8"))
check("disabling closing preserves all main counts",off==counts[:-1])
appendix=json.loads((BUILD/"appendix-counts.json").read_text(encoding="utf-8"))
check("native appendix compatibility",[v["current"] for v in appendix]==[1,2,3,3] and all(v["total"]==2 for v in appendix))
with pymupdf.open(BUILD/"closing-counts.pdf") as doc:
    check("title indicator hidden",doc[0].get_text().count("5 ページの本編")==2)
    check("closing contains no text",doc[-1].get_text().strip()=="")
    for i in range(1,5):
        check(f"acceptance page {i+1} number and total",doc[i].get_text().splitlines()[-2:]==[str(i+1),"5"])
    check("closing one centered logo",len(doc[-1].get_image_info())==1)
    logo=pymupdf.Rect(doc[-1].get_image_info()[0]["bbox"])
    center=(logo.tl+logo.br)/2
    check("closing centered on page",abs(center.x-doc[-1].rect.width/2)<.1 and abs(center.y-doc[-1].rect.height/2)<.1)
    check("closing logo 65 percent width",abs(logo.width/doc[-1].rect.width-.65)<.0001)
# Measure actual fixed maximum bounds, not the unused 220x220 canvas.
with pymupdf.open(BUILD/"showcase.pdf") as doc:
    for index in (1,2,6,14,16):
        p=doc[index]; w,h=p.rect.width,p.rect.height
        thick=index in (1,14,16)
        frame=w*(.02 if thick else .01)
        unit=min(88,w*.105)*1.25/220
        right=w-frame-w*.01; bottom=h-frame-w*.01
        left=right-193.5*unit; top=bottom-193.5*unit
        circles=[d for d in p.get_drawings() if d.get("color") and d.get("width",0)>4]
        # The yellow small circle's visible right/bottom edges are the max bounds.
        small=[d for d in circles if abs(pymupdf.Rect(d["rect"]).width-87*unit)<.15]
        check(f"page {index+1} enlarged total circle",len(small)==1)
        box=pymupdf.Rect(small[0]["rect"]); half=small[0]["width"]/2
        check(f"page {index+1} equal one-percent inner gaps",abs((w-frame)-(box.x1+half)-w*.01)<.1 and abs((h-frame)-(box.y1+half)-w*.01)<.1)
        numbers=[span for b in p.get_text("dict")["blocks"] for line in b.get("lines",[]) for span in line["spans"] if span["bbox"][0]>left and span["bbox"][1]>top]
        check(f"page {index+1} two centered numbers",len(numbers)==2)
        expected_centers=((left+(94-12)*unit,top+(90-8)*unit),(left+(157-12)*unit,top+(153-8)*unit))
        for span,(x,y) in zip(numbers,expected_centers):
            r=pymupdf.Rect(span["bbox"])
            check(f"page {index+1} number at circle center {span['text']}",abs((r.x0+r.x1)/2-x)<.2 and abs((r.y0+r.y1)/2-y)<2)
    final=doc[16]
    full=[d for d in final.get_drawings() if d.get("color") and d.get("width",0)>4]
    unit=.5
    main=next(d for d in full if abs(pymupdf.Rect(d["rect"]).width-130*unit)<.1)
    ring=next(d for d in full if abs(pymupdf.Rect(d["rect"]).width-152*unit)<.1)
    main_radius=pymupdf.Rect(main["rect"]).width/2
    ring_radius=pymupdf.Rect(ring["rect"]).width/2
    check("yellow outer edge touches orange inner edge",abs(main_radius+main["width"]/2-(ring_radius-ring["width"]/2))<.01)
    check("whole indicator uses one 1.25 scale",abs(main["width"]-5)<.01 and abs(ring["width"]-6)<.01)
    # The secondary title also has no indicator.
    check("second title no indicator",doc[15].get_text().count("最小限のメタデータ")==2)
    for index,p in enumerate(doc):
        if index==len(doc)-1:continue
        images=p.get_image_info()
        logo=pymupdf.Rect(images[0]["bbox"])
        check(f"page {index+1} logo lower left",logo.x0<p.rect.width*.05 and logo.y0>p.rect.height-116)
# Render all review artifacts, including digit and acceptance cases.
for name in ("showcase","meetup","lightning-talk","aspect-ratio","page-indicator","closing-counts","closing-off","closing-disabled","title-only","long-title","heading-spacing","footer-breadcrumb","footer-section-only","vertical-spacing"):
    with pymupdf.open(BUILD/(name+".pdf")) as doc:
        for start in range(0,len(doc),6):
            sheet=Image.new("RGB",(1200,1095),"#dddddd")
            for i in range(start,min(start+6,len(doc))):
                p=doc[i]; pix=p.get_pixmap(matrix=pymupdf.Matrix(1920/p.rect.width,1920/p.rect.width))
                page=Image.frombytes("RGB",(pix.width,pix.height),pix.samples)
                if name!="showcase":page.save(BUILD/f"{name}-{i+1:02}.png")
                page.thumbnail((590,332));x=((i-start)%2)*600;y=((i-start)//2)*365
                sheet.paste(page,(x,y+24));ImageDraw.Draw(sheet).text((x+5,y+4),f"{name} {i+1}",fill="black")
            sheet.save(BUILD/f"{name}-contact-{start//6+1}.png")
shutil.copy2(BUILD/"template-preview.png",ROOT/"thumbnail.png")
(BUILD/"light-validation.json").write_text(json.dumps({"passed":len(checks),"checks":checks},ensure_ascii=False,indent=2),encoding="utf-8")
print(f"Passed {len(checks)} artifact checks")
