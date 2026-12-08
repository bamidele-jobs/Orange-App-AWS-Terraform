#!/bin/bash
set -euxo pipefail
sudo dnf update -y
sudo dnf install httpd -y
sudo systemctl start httpd
sudo systemctl enable --now httpd


HOSTNAME=$(hostname)

cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Life Orange – what your food gives you and what it costs</title>
<meta name="description" content="Log common UK foods and see both the nutrients you gain and the saturated fat, sugar, salt and additives you take on.">
<link rel="icon" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><text y='.9em' font-size='90'>🍊</text></svg>">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,500;12..96,800&family=DM+Sans:wght@400;500;700&display=swap" rel="stylesheet">
<style>
:root{
  --bg:#FBFBF8; --ink:#1B2B20; --muted:#52665A; --orange:#FF7A00; --orange-deep:#D95F00;
  --tint:#FFE3C2; --good:#2F8F46; --bad:#8E2C3D; --bad-tint:#F3DADF; --line:#DDE6DD; --panel:#fff;
  --display:"Bricolage Grotesque","Trebuchet MS",system-ui,sans-serif;
  --body:"DM Sans",system-ui,-apple-system,"Segoe UI",sans-serif;
}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--ink);font-family:var(--body);line-height:1.55;-webkit-font-smoothing:antialiased}
.wrap{max-width:1060px;margin:0 auto;padding:1.25rem 1.25rem 3rem}
header{display:flex;align-items:baseline;justify-content:space-between;gap:1rem;padding:.5rem 0 1.25rem}
.brand{font-family:var(--display);font-weight:800;font-size:1.6rem;letter-spacing:-.02em;color:var(--orange-deep)}
.date{color:var(--muted);font-size:.95rem}
.tag{font-size:.85rem;font-weight:700;letter-spacing:.04em;text-transform:uppercase;color:var(--muted);margin-top:.1rem}
h1,h2{font-family:var(--display);letter-spacing:-.02em;line-height:1.08;margin:0}
h1{font-size:clamp(2rem,5.5vw,3.3rem);font-weight:800}
h2{font-size:1.25rem;font-weight:800;margin-bottom:.75rem}
h3{font-size:1rem;margin:0 0 .6rem}
.top{display:grid;grid-template-columns:minmax(0,400px) 1fr;gap:2.5rem;align-items:center;padding-bottom:2.25rem}
.scale svg{width:100%;height:auto;display:block}
.beam,.pan{transition:transform .8s cubic-bezier(.3,1.4,.5,1);transform-box:view-box}
.beam{transform-origin:160px 90px}
#panL{transform-origin:40px 90px}#panR{transform-origin:280px 90px}
.pl{font:700 12px var(--body);fill:var(--ink)}
.pv{font:800 20px var(--display)}
.msg{font-size:1.1rem;color:var(--muted);margin:1rem 0 0;max-width:34rem}
.msg strong{color:var(--ink)}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:1.5rem}
.full{grid-column:1/-1}
.panel{background:var(--panel);border:1px solid var(--line);border-radius:14px;padding:1.25rem}
.chips{display:flex;flex-wrap:wrap;gap:.4rem;margin-bottom:.9rem}
.chip{border:1px solid var(--line);background:var(--bg);color:var(--ink);font:inherit;font-size:.9rem;padding:.3rem .75rem;border-radius:99px;cursor:pointer}
.chip[aria-pressed=true]{background:var(--ink);color:#fff;border-color:var(--ink)}
.foods{display:grid;grid-template-columns:repeat(auto-fill,minmax(135px,1fr));gap:.55rem}
.food{display:flex;flex-direction:column;gap:.1rem;align-items:flex-start;padding:.6rem .75rem;border:1px solid var(--line);border-left:5px solid var(--gc);border-radius:10px;background:var(--bg);color:var(--ink);font:inherit;text-align:left;cursor:pointer;transition:background .15s,border-color .15s}
.food:hover{background:#FFF4E6;border-color:var(--orange);border-left-color:var(--gc)}
.food .e{font-size:1.4rem;line-height:1}.food .n{font-weight:700;font-size:.95rem;margin-top:.25rem}.food .s{font-size:.8rem;color:var(--muted)}
button:focus-visible{outline:3px solid var(--good);outline-offset:2px}
.bar{margin-bottom:.9rem}
.bt{display:flex;justify-content:space-between;gap:.5rem;font-size:.92rem;margin-bottom:.25rem}
.bt span{color:var(--muted)}
.track{height:11px;background:var(--tint);border-radius:99px;overflow:hidden}
.bad .track{background:var(--bad-tint)}
.fill{height:100%;width:0;border-radius:99px;background:var(--good);transition:width .45s}
.bad .fill{background:var(--bad)}
.over .bt span{color:var(--bad);font-weight:700}
.stack{display:flex;height:16px;border-radius:99px;overflow:hidden;background:var(--line);margin-bottom:.8rem}
.stack div{transition:flex-grow .45s}
.cls{list-style:none;margin:0;padding:0;font-size:.93rem}
.cls li{display:grid;grid-template-columns:14px 1fr;gap:.5rem;padding:.35rem 0}
.cls i{width:14px;height:14px;border-radius:4px;margin-top:.28rem;background:var(--gc)}
.cls span{color:var(--muted)}
.ins{list-style:none;margin:0;padding:0;display:grid;gap:.6rem}
.ins li{padding:.7rem .9rem;border-radius:10px;border-left:5px solid var(--good);background:#EAF5EC;font-size:.95rem}
.ins li.warn{border-left-color:var(--bad);background:var(--bad-tint)}
.log{list-style:none;margin:0;padding:0}
.log li{display:flex;justify-content:space-between;gap:.75rem;padding:.55rem 0;border-bottom:1px solid var(--line)}
.log li:last-child{border-bottom:0}
.log small{display:block;color:var(--bad);font-size:.83rem}
.log button,.reset{border:0;background:none;color:var(--muted);font:inherit;font-size:.9rem;cursor:pointer;text-decoration:underline;align-self:flex-start}
.reset{margin-top:1rem;border:1px solid var(--line);border-radius:8px;padding:.45rem .8rem;text-decoration:none}
.empty{color:var(--muted);margin:0}
.note{margin-top:2rem;font-size:.85rem;color:var(--muted);max-width:46rem}
footer{margin-top:.75rem;font-size:.85rem;color:var(--muted)}
.burden{margin-top:1.5rem}
.burden label{display:block;font-weight:700;margin:.6rem 0 .3rem}
.burden input[type=email],.burden textarea{width:100%;font:inherit;padding:.6rem .75rem;border:1px solid var(--line);border-radius:8px;background:var(--bg);color:var(--ink)}
.burden textarea{resize:vertical;min-height:9rem}
.bmeta{display:flex;justify-content:space-between;align-items:center;gap:1rem;margin:.6rem 0}
.count{font-size:.9rem;color:var(--muted)}
.count.over{color:var(--bad);font-weight:700}
.err{color:var(--bad)}
.go:disabled{opacity:.6;cursor:not-allowed}
.plan{margin-top:1.5rem}
.plan-row{display:flex;flex-wrap:wrap;align-items:center;gap:.5rem;margin-bottom:.8rem}
.plan-row select,.plan-row input{font:inherit;padding:.45rem .6rem;border:1px solid var(--line);border-radius:8px;background:var(--bg);color:var(--ink)}
.plan-row input[type=number]{width:5rem}
.plan-row input[type=text]{flex:1;min-width:12rem}
.go{border:0;background:var(--ink);color:#fff;font:inherit;font-weight:700;padding:.5rem 1rem;border-radius:8px;cursor:pointer}
.go.ghost{background:none;color:var(--ink);border:1px solid var(--ink)}
.sr{position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0)}
.small{font-size:.85rem;color:var(--muted);margin:0 0 .9rem}
.pchips{display:flex;flex-wrap:wrap;gap:.4rem;margin-bottom:1rem}
.meter{position:relative;margin:.6rem 0 1.2rem}
.marker{position:absolute;top:-5px;bottom:-5px;width:3px;background:var(--ink);border-radius:2px}
.sug{list-style:none;margin:0 0 .8rem;padding:0;display:grid;gap:.5rem}
.sug li{display:flex;justify-content:space-between;align-items:center;gap:.75rem;padding:.6rem .8rem;border:1px solid var(--line);border-left:5px solid var(--gc);border-radius:10px}
.sug small{display:block;color:var(--muted)}
.sug button{border:1px solid var(--ink);background:none;color:var(--ink);font:inherit;font-size:.9rem;border-radius:8px;padding:.3rem .8rem;cursor:pointer}
@media (max-width:780px){.top,.grid{grid-template-columns:1fr}.top{gap:1.25rem}}
@media (prefers-reduced-motion:reduce){*{transition:none!important}}
</style>
</head>
<body>
<div class="wrap">
  <header><div><div class="brand">Life Orange</div><div class="tag">Taiwo Bamidele Orange App</div></div><div class="date" id="date"></div></header>

  <section class="top">
    <div class="scale">
      <svg viewBox="0 0 320 230" role="img" aria-label="Scale comparing what today's food gives you with what it costs you">
        <path d="M160 90 L142 208 L178 208Z" fill="#1B2B20"/>
        <rect x="110" y="206" width="100" height="10" rx="5" fill="#1B2B20"/>
        <g class="beam" id="beam">
          <rect x="30" y="86" width="260" height="8" rx="4" fill="#1B2B20"/>
          <g class="pan" id="panL">
            <path d="M40 90 L8 138 M40 90 L72 138" stroke="#1B2B20" stroke-width="2" fill="none"/>
            <path d="M6 138 A34 34 0 0 0 74 138Z" fill="#FF7A00"/>
            <text class="pl" x="40" y="186" text-anchor="middle">Nourish</text>
            <text class="pv" id="vL" x="40" y="208" text-anchor="middle" fill="#2F8F46">0%</text>
          </g>
          <g class="pan" id="panR">
            <path d="M280 90 L248 138 M280 90 L312 138" stroke="#1B2B20" stroke-width="2" fill="none"/>
            <path d="M246 138 A34 34 0 0 0 314 138Z" fill="#8E2C3D"/>
            <text class="pl" x="280" y="186" text-anchor="middle">Load</text>
            <text class="pv" id="vR" x="280" y="208" text-anchor="middle" fill="#8E2C3D">0%</text>
          </g>
        </g>
        <circle cx="160" cy="90" r="9" fill="#D95F00"/>
      </svg>
    </div>
    <div>
      <h1>See what your plate gives and what it costs.</h1>
      <p class="msg" id="msg" aria-live="polite"></p>
    </div>
  </section>

  <div class="grid">
    <section class="panel full" aria-labelledby="addh">
      <h2 id="addh">What did you eat or drink?</h2>
      <div class="chips" id="chips"></div>
      <div class="foods" id="foods"></div>
    </section>

    <section class="panel" aria-labelledby="goodh">
      <h2 id="goodh">What you gained</h2>
      <div id="good"></div>
    </section>
    <section class="panel" aria-labelledby="badh">
      <h2 id="badh">What to watch</h2>
      <div id="bad"></div>
      <p class="empty" id="kcal"></p>
    </section>

    <section class="panel" aria-labelledby="clsh">
      <h2 id="clsh">Your food classes</h2>
      <div class="stack" id="stack" aria-hidden="true"></div>
      <ul class="cls" id="cls"></ul>
    </section>
    <section class="panel" aria-labelledby="insh">
      <h2 id="insh">What it means for your health</h2>
      <ul class="ins" id="ins"></ul>
    </section>

    <section class="panel full" aria-labelledby="logh">
      <h2 id="logh">Today's log</h2>
      <ul class="log" id="log"></ul>
      <p class="empty" id="empty">Nothing logged yet. Tap a food above to add a typical serving.</p>
      <button class="reset" id="reset" type="button" hidden>Clear today</button>
    </section>
  </div>

  <section class="panel plan" aria-labelledby="planh">
    <h2 id="planh">Plan your day</h2>
    <p class="small">Say what you want from your day, add the foods you plan to eat, and Life Orange suggests related foods to bring your plate into balance. Drinks are left out. "Of my plate" counts servings of food, where protein means meat, fish, eggs, dairy and pulses such as beans and lentils. "Of my calories" counts energy: for protein, the calories that come from protein itself, and for the other options, the calories from those foods.</p>
    <p class="small" id="pwarn" style="color:var(--bad)"></p>
    <div class="plan-row">
      <label for="pcat">I want</label>
      <select id="pcat"><option value="Protein">protein</option><option value="Fruit &amp; veg">fruit and veg</option><option value="Starchy">starchy foods</option></select>
      <label for="ppct">to be about</label>
      <input id="ppct" type="number" min="10" max="90" step="5" value="50">
      <span>%</span>
      <label class="sr" for="pby">Measured by</label>
      <select id="pby"><option value="plate">of my plate (servings)</option><option value="cal">of my calories</option></select>
    </div>
    <div class="plan-row">
      <label class="sr" for="pfood">Food I plan to eat</label>
      <input id="pfood" type="text" list="foodlist" placeholder="Type a food, e.g. jollof rice" autocomplete="off">
      <datalist id="foodlist"></datalist>
      <button class="go" id="padd" type="button">Add to plan</button>
      <button class="go ghost" id="pcopy" type="button">Copy today's log into my plan</button>
    </div>
    <p class="empty" id="pmsg" aria-live="polite"></p>
    <div class="pchips" id="pchips"></div>
    <div id="pres" aria-live="polite"></div>
    <button class="reset" id="pclear" type="button" hidden>Clear plan</button>
  </section>

  <section class="panel burden" aria-labelledby="burdenh">
    <h2 id="burdenh">Share your burden with me</h2>
    <p class="small">Something heavy on your mind? Write it here and I will read it and reply to the email address you give. Please don't include passwords or bank details.</p>
    <form id="bform" novalidate>
      <label for="bemail">Your email address</label>
      <input id="bemail" type="email" autocomplete="email" placeholder="you@example.com">
      <label for="bmsg">Your message</label>
      <textarea id="bmsg" rows="7" placeholder="Write your message here (up to 500 words)"></textarea>
      <div class="bmeta">
        <span class="count" id="bcount">0 / 500 words</span>
        <button class="go" id="bsend" type="submit">Send message</button>
      </div>
      <input id="bhp" class="sr" type="text" tabindex="-1" autocomplete="off" aria-hidden="true">
      <p class="small" id="bstatus" aria-live="polite"></p>
      <button class="go ghost" id="bcopy" type="button" hidden>Copy my message</button>
    </form>
    <p class="small" style="margin-top:.9rem">Your email address is used only so I can reply. This is a place to be heard, not an emergency or professional support service. If you are in danger or need urgent help, call 999, or call Samaritans free on 116 123 at any time.</p>
  </section>

  <p class="note">Values are approximate figures for typical UK servings. Chinese, African and Indian dishes vary a lot between homes and restaurants, so treat their figures as rough averages, especially for salt and oil. Daily guides follow general adult NHS and UK government advice: saturated fat up to about 20 g, free sugars up to 30 g, salt up to 6 g, fibre 30 g, and about 2,000 kcal. Your own needs vary with age, sex and health. Life Orange is a learning tool, not medical or dietary advice.</p>
  <footer>Developed by Taiwo for the DevOps CI/CD learning curve.<br>Life Orange · A static site hosted on AWS and provisioned with Terraform.</footer>
</div>

<script>
(function(){
  var KEYS=["k","n","e","s","g","kcal","p","f","c","ca","fe","sat","sug","salt","upf","note","pm","cu"];
  var RAW=[
  ["apple","Apple","🍎","1 medium","Fruit & veg",80,0.4,3.0,8,8,0.2,0,0,0,0,"",0],
  ["banana","Banana","🍌","1 medium","Fruit & veg",100,1.2,2.5,10,6,0.3,0,0,0,0,"",0],
  ["orange","Orange","🍊","1 medium","Fruit & veg",60,1.3,2.4,70,70,0.2,0,0,0,0,"",0],
  ["broc","Broccoli","🥦","80g, boiled","Fruit & veg",28,2.8,2.0,35,30,0.7,0,0,0,0,"",0],
  ["carrot","Carrots","🥕","80g","Fruit & veg",28,0.6,2.0,5,26,0.2,0,0,0,0,"",0],
  ["salad","Mixed salad","🥗","1 bowl","Fruit & veg",25,1.5,1.5,20,40,0.8,0,0,0,0,"",0],
  ["beans","Baked beans","🫘","½ tin (200g)","Starchy & pulses",160,9.4,7.4,0,100,2.0,0.4,8,1.2,1,"Sauce has added sugar and salt",0],
  ["wmbread","Wholemeal bread","🍞","2 slices","Starchy & pulses",170,7,4.0,0,70,1.6,0.5,2,0.9,1,"Shop loaves often contain preservative E282 (calcium propionate)",0],
  ["wbread","White bread","🍞","2 slices","Starchy & pulses",190,6.5,1.7,0,100,1.6,0.5,2,0.9,1,"Often contains preservative E282 and little fibre",0],
  ["oats","Porridge with milk","🥣","1 bowl","Starchy & pulses",250,10,3.0,0,250,1.5,1.5,0,0.1,0,"",0],
  ["cereal","Sugary cereal","🥣","40g dry","Starchy & pulses",150,2.5,1.0,0,0,4,0.5,12,0.3,1,"Added sugar, flavourings and colours",0],
  ["potato","Jacket potato","🥔","1 medium","Starchy & pulses",200,5,4.5,18,20,1.5,0,0,0,0,"",0],
  ["chips","Chips","🍟","1 portion (165g)","Starchy & pulses",350,4.5,3.5,15,20,1.2,3,0,0.5,0,"Fried in oil, so high in calories",0],
  ["pasta","Pasta","🍝","180g, cooked","Starchy & pulses",250,9,2.5,0,15,1.5,0.3,0,0,0,"",0],
  ["chicken","Chicken breast","🍗","100g, grilled","Protein & dairy",150,31,0,0,10,0.5,1,0,0.2,0,"",0],
  ["salmon","Salmon fillet","🐟","120g","Protein & dairy",250,25,0,0,15,0.5,2.5,0,0.2,0,"",0],
  ["eggs","Eggs","🥚","2 medium","Protein & dairy",190,14,0,0,55,2.0,3.5,0,0.4,0,"",0],
  ["milk","Semi-skimmed milk","🥛","200ml","Protein & dairy",92,6.6,0,2,250,0.1,1.4,0,0.2,0,"",0],
  ["cheddar","Cheddar","🧀","30g","Protein & dairy",125,7.5,0,0,215,0.1,6,0,0.5,0,"High in saturated fat",0],
  ["bacon","Bacon","🥓","3 rashers","Protein & dairy",200,15,0,0,10,0.6,4.5,0,2.5,0,"Cured with nitrites (E250); a processed meat, high in salt",1],
  ["sausage","Pork sausages","🌭","2 sausages","Protein & dairy",290,12,0.8,0,40,0.8,7,1,1.5,1,"Preservative sulphites (E221); a processed meat",1],
  ["ham","Ham","🍖","2 slices","Protein & dairy",45,8,0,0,5,0.3,0.5,0,1.3,1,"Cured with nitrites (E250); a processed meat",1],
  ["sausroll","Sausage roll","🥐","1 roll","Processed & treats",330,8,1.0,0,50,1.2,8,1,1.4,1,"Refined fats and flavour enhancers",0],
  ["fishfing","Fish fingers","🐟","3 fingers","Processed & treats",150,10,0.8,0,30,0.5,1,0,0.6,1,"Coated in refined starch and oils",0],
  ["ready","Ready meal lasagne","🍽️","400g","Processed & treats",500,25,3,2,250,2.5,10,3,3.0,1,"Emulsifiers, modified starch and flavourings",0],
  ["choc","Milk chocolate bar","🍫","45g","Processed & treats",240,3.5,1,0,100,0.8,8,25,0.1,1,"Emulsifier (soya lecithin) and a lot of sugar",0],
  ["biscuit","Digestive biscuits","🍪","2 biscuits","Processed & treats",140,2,1.2,0,20,0.8,2.5,5,0.4,1,"Palm oil and raising agents",0],
  ["crisps","Crisps","🥨","25g bag","Processed & treats",130,1.5,1.0,5,5,0.4,1.3,0.2,0.5,1,"Flavourings and flavour enhancers",0],
  ["cake","Slice of cake","🍰","1 slice","Processed & treats",350,4,1.0,0,50,1.0,5,25,0.5,1,"Emulsifiers and preservatives are common in shop cake",0],
  ["tea","Tea with milk","☕","1 mug","Drinks",15,1,0,0,20,0.1,0,0,0,0,"",0],
  ["oj","Orange juice","🧃","150ml","Drinks",65,0.8,0.2,40,10,0.2,0,13,0,0,"Juice counts as free sugars, so keep it to one small glass",0],
  ["cola","Fizzy drink","🥤","330ml can","Drinks",140,0,0,0,0,0,0,35,0,1,"Acids, colours and flavourings; sugar drives tooth decay",0],
  ["diet","Diet fizzy drink","🥤","330ml can","Drinks",1,0,0,0,0,0,0,0,0,1,"Artificial sweeteners (e.g. aspartame E951)",0],
  ["beer","Pint of lager","🍺","568ml","Drinks",180,1.7,0,0,10,0.1,0,0,0,0,"2.3 units of alcohol; the weekly guide is 14 units",0],
  ["eggrice","Egg fried rice","🍚","1 takeaway portion","Starchy & pulses",450,11,2.0,5,40,1.8,2.5,1,2.0,0,"Soy sauce and added salt make it high in salt",0,"Chinese"],
  ["sweetsour","Sweet and sour chicken","🍗","1 takeaway portion","Processed & treats",550,22,2.0,8,30,1.2,3,22,2.0,1,"Battered and fried, with a sauce high in added sugar",0,"Chinese"],
  ["chowmein","Chicken chow mein","🍜","1 takeaway portion","Starchy & pulses",480,24,4.0,15,50,2.0,2,5,2.8,0,"Soy and oyster sauces make it high in salt",0,"Chinese"],
  ["dumpling","Steamed dumplings","🥟","5 dumplings","Protein & dairy",250,10,1.5,2,20,1.5,1.5,1,1.4,0,"Dipping sauces add a lot of extra salt",0,"Chinese"],
  ["pakchoi","Stir-fried pak choi","🥬","80g","Fruit & veg",40,1.5,1.2,30,100,0.8,0.5,0,0.6,0,"",0,"Chinese"],
  ["jollof","Jollof rice","🍛","1 portion (250g)","Starchy & pulses",400,8,2.5,10,30,2.0,2,3,1.8,0,"Stock cubes can add a lot of salt",0,"African"],
  ["egusi","Egusi soup","🍲","1 bowl (250g)","Protein & dairy",350,14,3.0,10,120,3.0,5,1,1.5,0,"Palm oil is high in saturated fat",0,"African"],
  ["injera","Injera with lentil stew","🫓","1 portion","Starchy & pulses",400,16,8.0,5,60,5.0,1.5,2,1.2,0,"",0,"African"],
  ["plantain","Fried plantain","🍌","100g","Starchy & pulses",200,1,2.0,10,5,0.5,2.5,0,0.1,0,"Fried in oil, so high in calories",0,"African"],
  ["suya","Suya beef skewers","🍢","100g","Protein & dairy",250,26,1.0,0,20,2.5,5,1,1.2,0,"Spice rubs often include salt and stock cubes",0,"African"],
  ["poundedyam","Pounded yam","🍠","1 portion (250g)","Starchy & pulses",300,4,3.0,10,20,1.0,0,0,0,0,"",0,"African"],
  ["semovita","Semovita","🥣","1 portion (250g)","Starchy & pulses",300,9,2.0,0,20,1.5,0.2,0,0,0,"",0,"African"],
  ["amala","Amala","🥣","1 portion (250g)","Starchy & pulses",280,3,3.0,0,30,1.5,0,0,0,0,"",0,"African"],
  ["fufu","Fufu","🥣","1 portion (250g)","Starchy & pulses",330,2,2.5,15,30,0.8,0,0,0,0,"A large portion is very high in starch and calories",0,"African"],
  ["ricebeans","Rice and beans with stew","🍚","1 portion (400g)","Starchy & pulses",600,18,8.0,15,80,4.0,4,3,2.0,0,"Stew is often cooked in lots of oil and stock cubes",0,"African"],
  ["gbegiri","Gbegiri soup","🍲","1 bowl (200g)","Starchy & pulses",180,9,5.0,5,60,2.5,1.5,0,1.0,0,"Palm oil and stock cubes add fat and salt",0,"African"],
  ["eforiro","Efo riro","🥬","1 portion (250g)","Fruit & veg",350,16,4.0,40,200,4.0,5,2,1.5,0,"Cooked in palm oil, so high in saturated fat; stock cubes add salt",0,"African"],
  ["tikka","Chicken tikka masala","🍛","1 takeaway portion","Protein & dairy",450,30,3.0,8,100,2.0,9,6,2.2,0,"Creamy sauce is high in saturated fat",0,"Indian"],
  ["dal","Dal tadka","🍲","200g","Starchy & pulses",220,11,5.0,5,60,3.5,1.5,1,1.0,0,"",0,"Indian"],
  ["chapati","Chapati","🫓","1 medium","Starchy & pulses",120,3.5,2.0,0,15,1.0,0.3,0,0.2,0,"",0,"Indian"],
  ["samosa","Vegetable samosa","🥟","1 samosa","Processed & treats",250,4,2.5,3,25,1.2,3,1,0.6,1,"Deep-fried in refined oil",0,"Indian"],
  ["naan","Naan bread","🫓","1 large, shop-bought","Starchy & pulses",400,11,2.5,0,140,2.0,3,3,1.2,1,"Shop-bought naan often has preservative E282 and added sugar",0,"Indian"]
  ];
  var FOODS=RAW.map(function(r){var o={};KEYS.forEach(function(k,i){o[k]=r[i];});return o;});
  var GROUPS={
    "Fruit & veg":{c:"#2F8F46",t:"Fibre, vitamins and minerals. Aim for 5 portions a day."},
    "Starchy & pulses":{c:"#E5B23A",t:"Steady energy and fibre. Wholegrain is best."},
    "Protein & dairy":{c:"#3A7CA5",t:"Protein, calcium and iron. Watch processed meat and fatty cheese."},
    "Processed & treats":{c:"#8E2C3D",t:"Convenient, but often high in salt, sugar, saturated fat and additives."},
    "Drinks":{c:"#7C8AA0",t:"Water, milk and tea are best. Sugary drinks add up fast."}
  };
  var GAIN=[
    {id:"f",name:"Fibre",unit:"g",goal:30,tip:"beans, wholemeal bread or a jacket potato"},
    {id:"p",name:"Protein",unit:"g",goal:50,tip:"eggs, chicken or beans"},
    {id:"c",name:"Vitamin C",unit:"mg",goal:40,tip:"an orange, broccoli or a bowl of salad"},
    {id:"ca",name:"Calcium",unit:"mg",goal:700,tip:"milk, cheddar or porridge"},
    {id:"fe",name:"Iron",unit:"mg",goal:8.7,tip:"beans, eggs or fortified cereal"}
  ];
  var WATCH=[
    {id:"sat",name:"Saturated fat",unit:"g",lim:20,why:"Going over about 20 g a day can raise LDL (bad) cholesterol, which builds up in your arteries and raises heart disease risk."},
    {id:"sug",name:"Free sugars",unit:"g",lim:30,why:"Going over 30 g a day feeds tooth decay and weight gain, and raises the risk of type 2 diabetes."},
    {id:"salt",name:"Salt",unit:"g",lim:6,why:"Going over 6 g a day pushes blood pressure up over time, raising the risk of stroke and heart disease."}
  ];
  var today=new Date(), KEY="lifeorange:"+today.toISOString().slice(0,10), log=[], filter="All";
  function $(id){return document.getElementById(id);}
  function by(k){return FOODS.filter(function(f){return f.k===k;})[0];}
  function load(){try{var r=localStorage.getItem(KEY);log=r?JSON.parse(r):[];if(!Array.isArray(log))log=[];}catch(e){log=[];}}
  function save(){try{localStorage.setItem(KEY,JSON.stringify(log));}catch(e){}}
  function mk(tag,cls,txt){var e=document.createElement(tag);if(cls)e.className=cls;if(txt!==undefined)e.textContent=txt;return e;}
  function r1(n){return Math.round(n*10)/10;}

  function buildChips(){
    var box=$("chips");box.textContent="";
    ["All","Chinese","African","Indian"].concat(Object.keys(GROUPS)).forEach(function(g){
      var b=mk("button","chip",g);b.type="button";b.setAttribute("aria-pressed",String(g===filter));
      b.addEventListener("click",function(){filter=g;buildChips();buildFoods();});
      box.appendChild(b);
    });
  }
  function buildFoods(){
    var box=$("foods");box.textContent="";
    FOODS.filter(function(f){return filter==="All"||f.g===filter||f.cu===filter;}).forEach(function(f){
      var b=mk("button","food");b.type="button";b.style.setProperty("--gc",GROUPS[f.g].c);
      b.setAttribute("aria-label","Add "+f.n+", "+f.s);
      b.appendChild(mk("span","e",f.e));b.appendChild(mk("span","n",f.n));b.appendChild(mk("span","s",f.s));
      b.addEventListener("click",function(){log.push({id:Date.now()+Math.random(),k:f.k});save();render();});
      box.appendChild(b);
    });
  }
  function totals(){
    var t={kcal:0,p:0,f:0,c:0,ca:0,fe:0,sat:0,sug:0,salt:0,upf:0,pm:0},cnt={};
    Object.keys(GROUPS).forEach(function(g){cnt[g]=0;});
    log.forEach(function(it){var f=by(it.k);if(!f)return;
      Object.keys(t).forEach(function(k){t[k]+=f[k];});cnt[f.g]++;});
    return {t:t,cnt:cnt};
  }
  function bar(parent,cls,name,v,max,unit){
    var pct=v/max*100,w=mk("div","bar "+cls+(cls==="bad"&&pct>100?" over":""));
    var top=mk("div","bt");top.appendChild(mk("b","",name));
    top.appendChild(mk("span","",r1(v)+" / "+max+" "+unit+" ("+Math.round(pct)+"%)"+(cls==="bad"&&pct>100?" · over":"")));
    var tr=mk("div","track");tr.setAttribute("role","progressbar");tr.setAttribute("aria-label",name);
    tr.setAttribute("aria-valuemin","0");tr.setAttribute("aria-valuemax","100");tr.setAttribute("aria-valuenow",Math.round(Math.min(100,pct)));
    var f=mk("div","fill");f.style.width=Math.min(100,pct)+"%";tr.appendChild(f);w.appendChild(top);w.appendChild(tr);parent.appendChild(w);
  }
  function culprit(id){
    var best=null,bv=0;log.forEach(function(it){var f=by(it.k);if(f&&f[id]>bv){bv=f[id];best=f;}});return best;
  }
  function render(){
    var R=totals(),t=R.t,n=log.length;
    var nour=GAIN.reduce(function(s,g){return s+Math.min(1,t[g.id]/g.goal);},0)/GAIN.length;
    var loadS=WATCH.reduce(function(s,w){return s+Math.min(1.5,t[w.id]/w.lim);},0)/WATCH.length;
    var ang=n?Math.max(-18,Math.min(18,-(nour-loadS)*30)):0;
    $("beam").style.transform="rotate("+ang+"deg)";
    $("panL").style.transform="rotate("+(-ang)+"deg)";$("panR").style.transform="rotate("+(-ang)+"deg)";
    $("vL").textContent=Math.round(nour*100)+"%";$("vR").textContent=Math.round(loadS*100)+"%";

    var m=$("msg");m.textContent="";
    if(!n){m.appendChild(mk("strong","","The scale is level. "));m.appendChild(document.createTextNode("Log what you've eaten and drunk today to see the nutrients you gain against the salt, sugar and saturated fat you take on."));}
    else{
      var d=nour-loadS,low=GAIN.slice().sort(function(a,b){return t[a.id]/a.goal-t[b.id]/b.goal;})[0];
      m.appendChild(mk("strong","",d>0.15?"Nourish is ahead. ":d<-0.15?"Load is heavier than nourish. ":"Close to even. "));
      m.appendChild(document.createTextNode(low.name+" is your lowest gain today. Try "+low.tip+"."));
    }

    var g=$("good");g.textContent="";GAIN.forEach(function(x){bar(g,"good",x.name,t[x.id],x.goal,x.unit);});
    var b=$("bad");b.textContent="";WATCH.forEach(function(x){bar(b,"bad",x.name,t[x.id],x.lim,x.unit);});
    $("kcal").textContent="Energy so far: "+Math.round(t.kcal)+" of about 2,000 kcal. Ultra-processed items: "+t.upf+". Processed meat items: "+t.pm+".";

    var st=$("stack"),cl=$("cls");st.textContent="";cl.textContent="";
    Object.keys(GROUPS).forEach(function(k){
      var seg=mk("div");seg.style.background=GROUPS[k].c;seg.style.flexGrow=R.cnt[k];seg.style.flexBasis="0";st.appendChild(seg);
      var li=mk("li");li.style.setProperty("--gc",GROUPS[k].c);li.appendChild(mk("i"));
      var d=mk("div");d.appendChild(mk("b","",k+": "+R.cnt[k]+(R.cnt[k]===1?" serving":" servings")));d.appendChild(mk("br"));d.appendChild(mk("span","",GROUPS[k].t));
      li.appendChild(d);cl.appendChild(li);
    });

    var ins=$("ins");ins.textContent="";
    function add(txt,warn){ins.appendChild(mk("li",warn?"warn":"",txt));}
    WATCH.forEach(function(w){
      var p=t[w.id]/w.lim,c=culprit(w.id);
      if(p>1)add(w.name+" is over the daily guide. "+w.why+(c?" Biggest source today: "+c.n+".":""),true);
      else if(p>=0.75)add(w.name+" is close to the daily guide ("+Math.round(p*100)+"%). Go easy for the rest of the day.",true);
    });
    if(t.pm>0)add("You've had processed meat. The WHO links regular high intake to bowel cancer, and the NHS advises people who eat over 90 g a day to cut down.",true);
    if(t.upf>=3)add("You've had "+t.upf+" ultra-processed items. Studies link diets high in them to weight gain and poorer heart health. They aren't all equally harmful, but swapping a few for fresh food usually helps.",true);
    if(log.some(function(it){return it.k==="salmon";}))add("Oily fish such as salmon supplies omega-3 fats, which support heart health. Aim for one portion a week.");
    GAIN.forEach(function(x){if(t[x.id]>=x.goal)add("You've hit your "+x.name.toLowerCase()+" goal.");});
    if(!ins.children.length)add(n?"Nothing alarming so far. Keep adding fruit, veg and wholegrains.":"Log a food and your health notes will appear here.");

    var ul=$("log");ul.textContent="";
    log.forEach(function(it,i){var f=by(it.k);if(!f)return;
      var li=mk("li"),d=mk("div");d.appendChild(mk("span","",f.e+"  "+f.n+" ("+f.s+")"));
      if(f.note){d.appendChild(mk("small","",f.note));}
      var rm=mk("button","","Remove");rm.type="button";rm.setAttribute("aria-label","Remove "+f.n);
      rm.addEventListener("click",function(){log.splice(i,1);save();render();});
      li.appendChild(d);li.appendChild(rm);ul.appendChild(li);
    });
    $("empty").hidden=n>0;$("reset").hidden=n===0;
  }
  /* ---------- Day planner ---------- */
  var PULSES=["beans","dal","injera","gbegiri","ricebeans"];
  // Foods that are commonly eaten together (checked in both directions)
  var PAIRS={
    jollof:["suya","chicken","plantain","salad","salmon"],
    poundedyam:["egusi","eforiro","gbegiri","suya","salmon"],
    semovita:["egusi","eforiro","gbegiri","suya","chicken"],
    amala:["gbegiri","eforiro","suya","salmon"],
    fufu:["egusi","eforiro","suya","salmon","chicken"],
    ricebeans:["plantain","chicken","salmon","eggs","eforiro"],
    plantain:["jollof","eggs","suya"],
    egusi:["poundedyam","fufu","semovita","amala"],
    eforiro:["poundedyam","fufu","amala","semovita","salmon","chicken"],
    injera:["eggs","chicken","salad"],
    eggrice:["chicken","dumpling","pakchoi","salmon","eggs"],
    chowmein:["pakchoi","dumpling","chicken","eggs"],
    sweetsour:["pakchoi","eggrice","chicken","dumpling"],
    dumpling:["pakchoi","chowmein","eggrice","chicken"],
    pakchoi:["chicken","salmon","eggs"],
    tikka:["chapati","dal","naan","salad","eggs"],
    dal:["chapati","tikka","salad","eggs"],
    chapati:["dal","tikka","chicken","salad"],
    naan:["tikka","dal","chicken","salad"],
    samosa:["dal","chicken","salad"],
    oats:["milk","banana","eggs","apple","orange"],
    cereal:["milk","banana","orange","eggs"],
    wmbread:["eggs","cheddar","ham","salad","beans","chicken"],
    wbread:["eggs","cheddar","ham","salad","beans","chicken"],
    beans:["eggs","potato","wmbread","cheddar","chicken","salad"],
    potato:["beans","chicken","cheddar","salad","eggs","salmon"],
    pasta:["chicken","salmon","broc","cheddar","salad","eggs"],
    chips:["fishfing","chicken","salad","beans","eggs"],
    fishfing:["beans","salad","potato"],
    chicken:["broc","salad","potato","pasta","carrot"],
    salmon:["broc","potato","salad","pasta","carrot"],
    eggs:["wmbread","beans","salad","banana"],
    bacon:["eggs","wmbread","beans","salad"],
    sausage:["eggs","beans","potato","broc"],
    ham:["wmbread","salad","cheddar","eggs"],
    cheddar:["wmbread","salad","apple","potato"],
    ready:["salad","broc","carrot","apple"],
    apple:["cheddar","oats","banana"],
    broc:["chicken","salmon","potato"],
    carrot:["chicken","salad","potato"],
    salad:["chicken","eggs","salmon","cheddar"]
  };
  var PKEY="lifeorange-plan:"+today.toISOString().slice(0,10),plan={items:[],cat:"Protein",pct:50,by:"plate"};
  var CATLABEL={"Protein":"protein","Fruit & veg":"fruit and veg","Starchy":"starchy foods"};
  function loadPlan(){try{var r=JSON.parse(localStorage.getItem(PKEY));if(r&&Array.isArray(r.items)){plan.items=r.items.filter(function(k){return by(k);});plan.cat=CATLABEL[r.cat]?r.cat:"Protein";plan.pct=+r.pct||50;plan.by=r.by==="cal"?"cal":"plate";}}catch(e){}}
  function savePlan(){try{localStorage.setItem(PKEY,JSON.stringify(plan));}catch(e){}}
  function catOf(f){
    if(PULSES.indexOf(f.k)>-1||f.g==="Protein & dairy")return "Protein";
    if(f.g==="Fruit & veg")return "Fruit & veg";
    if(f.g==="Starchy & pulses")return "Starchy";
    return "Other";
  }
  function share(items,c,mode){
    var fs=items.map(by).filter(function(f){return f&&f.g!=="Drinks";});
    if(!fs.length)return 0;
    if(mode==="cal"){
      var tot=fs.reduce(function(s,f){return s+f.kcal;},0);
      if(!tot)return 0;
      var part=fs.reduce(function(s,f){return s+(c==="Protein"?f.p*4:(catOf(f)===c?f.kcal:0));},0);
      return part/tot*100;
    }
    return fs.filter(function(f){return catOf(f)===c;}).length/fs.length*100;
  }
  function pen(f){return (f.upf?2:0)+(f.pm?3:0)+(f.sat>6?2:0)+(f.salt>2?2:0)+(f.sug>10?2:0);}
  function rel(c,items){
    var fs=items.map(by).filter(Boolean),i,p;
    for(i=0;i<fs.length;i++){p=fs[i];
      if((PAIRS[p.k]||[]).indexOf(c.k)>-1||(PAIRS[c.k]||[]).indexOf(p.k)>-1)return {s:4,t:"Goes well with your "+p.n.toLowerCase()};
    }
    for(i=0;i<fs.length;i++){p=fs[i];
      if((p.cu||"UK")===(c.cu||"UK"))return {s:2,t:c.cu?"Fits the "+c.cu+" food in your plan":"Fits the everyday UK foods in your plan"};
    }
    return {s:0,t:"Helps rebalance your plate"};
  }
  function suggest(){
    var items=plan.items.slice(),added={},order=[],cur=share(items,plan.cat,plan.by),n;
    for(n=0;n<6&&Math.abs(cur-plan.pct)>5;n++){
      var best=null,bs=-1e9;
      FOODS.forEach(function(c){
        if(c.g==="Drinks")return;
        if(items.filter(function(k){return k===c.k;}).length>=3)return;
        var imp=Math.abs(cur-plan.pct)-Math.abs(share(items.concat(c.k),plan.cat,plan.by)-plan.pct);
        if(imp<=0)return;
        var r=rel(c,items),sc=imp*(plan.by==="cal"?0.4:1)+r.s*1.5-pen(c)*1.5;
        if(sc>bs){bs=sc;best={f:c,r:r};}
      });
      if(!best)break;
      items.push(best.f.k);cur=share(items,plan.cat,plan.by);
      if(added[best.f.k])added[best.f.k].n++;else{added[best.f.k]={f:best.f,n:1,r:best.r};order.push(best.f.k);}
    }
    return {list:order.map(function(k){return added[k];}),items:items,final:cur};
  }
  function sumItems(items){
    var t={kcal:0,p:0,f:0,c:0,ca:0,fe:0,sat:0,sug:0,salt:0};
    items.forEach(function(k){var f=by(k);if(f)Object.keys(t).forEach(function(x){t[x]+=f[x];});});
    return t;
  }
  function topSource(items,id){var b=null,v=0;items.forEach(function(k){var f=by(k);if(f&&f[id]>v){v=f[id];b=f;}});return b;}
  function meter(val,target){
    var m=mk("div","meter"),tr=mk("div","track"),fl=mk("div","fill");
    fl.style.width=Math.min(100,val)+"%";tr.appendChild(fl);m.appendChild(tr);
    var mk2=mk("div","marker");mk2.style.left="calc("+target+"% - 1px)";mk2.setAttribute("title","Target "+target+"%");m.appendChild(mk2);
    return m;
  }
  function renderPlan(){
    $("pwarn").textContent=(plan.by==="cal"&&plan.cat==="Protein"&&plan.pct>35)?"Heads up: "+plan.pct+"% of calories from protein is far above typical UK advice of around 15%. Very high intakes can crowd out fibre-rich foods and may not suit everyone, especially with kidney problems. Check with a GP or dietitian before keeping this up.":"";
    var pc=$("pchips");pc.textContent="";
    plan.items.forEach(function(k,i){
      var f=by(k),b=mk("button","chip",f.e+" "+f.n+"  ✕");b.type="button";
      b.setAttribute("aria-label","Remove "+f.n+" from plan");
      b.addEventListener("click",function(){plan.items.splice(i,1);savePlan();renderPlan();});
      pc.appendChild(b);
    });
    $("pclear").hidden=!plan.items.length;
    var box=$("pres");box.textContent="";
    if(!plan.items.length){box.appendChild(mk("p","empty","Add the foods you plan to eat and your advice will appear here."));return;}
    var lab=CATLABEL[plan.cat],cur=share(plan.items,plan.cat,plan.by),S=suggest(),cal=plan.by==="cal";
    box.appendChild(mk("h3","","Right now about "+Math.round(cur)+(cal?"% of your calories come from ":"% of your plate is ")+lab+". Your target is "+plan.pct+"%."));
    box.appendChild(meter(cur,plan.pct));
    if(S.list.length){
      box.appendChild(mk("h3","","Add these to get closer"));
      var ul=mk("ul","sug");
      S.list.forEach(function(a){
        var li=mk("li");li.style.setProperty("--gc",GROUPS[a.f.g].c);
        var d=mk("div");d.appendChild(mk("b","",a.f.e+" "+a.f.n+(a.n>1?" × "+a.n:"")+" ("+a.f.s+")"));
        d.appendChild(mk("small","",a.r.t));li.appendChild(d);
        var b=mk("button","","Add");b.type="button";b.setAttribute("aria-label","Add "+a.f.n+" to plan");
        b.addEventListener("click",function(){for(var i=0;i<a.n;i++)plan.items.push(a.f.k);savePlan();renderPlan();});
        li.appendChild(b);ul.appendChild(li);
      });
      box.appendChild(ul);
      box.appendChild(mk("p","empty","With these added, "+(cal?"about "+Math.round(S.final)+"% of your calories would come from "+lab+".":lab+" would be about "+Math.round(S.final)+"% of your plate.")+(Math.abs(S.final-plan.pct)>5?" That's as close as related foods can get, so try removing a few foods that aren't "+lab+".":"")));
    }else if(Math.abs(cur-plan.pct)<=5){
      box.appendChild(mk("p","empty","Your plan already matches your target. Nice work."));
    }else{
      box.appendChild(mk("p","empty","No related food gets you closer. Try removing a few foods that aren't "+lab+"."));
    }
    var t=sumItems(S.items),ins=mk("ul","ins");
    function add(txt,warn){ins.appendChild(mk("li",warn?"warn":"",txt));}
    if(plan.cat==="Protein"&&t.kcal>0){
      var pe=t.p*4/t.kcal*100;
      if(pe>35)add("Protein would supply about "+Math.round(pe)+"% of the energy in this plan. Typical UK advice is around 15%, and over 35% is very high for most people. It can crowd out fibre-rich foods, so check with a GP or dietitian before keeping this up, especially with kidney problems.",true);
      else add("Protein would supply about "+Math.round(pe)+"% of the energy in this plan. Typical UK advice is around 15%.");
    }
    WATCH.forEach(function(w){
      var r=t[w.id]/w.lim,c=topSource(S.items,w.id);
      if(r>1)add(w.name+" would reach "+Math.round(r*100)+"% of the daily guide"+(c?", mostly from "+c.n.toLowerCase():"")+". Smaller portions or lighter choices would help.",true);
    });
    GAIN.filter(function(g){return t[g.id]/g.goal<0.5;}).slice(0,2).forEach(function(g){
      add("Still low on "+g.name.toLowerCase()+" ("+Math.round(t[g.id]/g.goal*100)+"% of the daily goal). Try "+g.tip+".");
    });
    if(!ins.children.length)add("Your plan sits comfortably within the daily guides.");
    box.appendChild(mk("h3","","How the whole plan balances"));
    box.appendChild(ins);
  }
  function addToPlan(){
    var raw=$("pfood").value.trim(),q=raw.toLowerCase(),m=$("pmsg");m.textContent="";
    if(!q)return;
    var f=FOODS.filter(function(x){return x.n.toLowerCase()===q;})[0]||FOODS.filter(function(x){return x.n.toLowerCase().indexOf(q)===0;})[0]||FOODS.filter(function(x){return x.n.toLowerCase().indexOf(q)>-1;})[0];
    if(!f){m.textContent="We don't have \""+raw+"\" yet. Pick a food from the suggestions as you type.";return;}
    plan.items.push(f.k);$("pfood").value="";savePlan();renderPlan();
  }
  function buildPlanUI(){
    var dl=$("foodlist");FOODS.forEach(function(f){var o=document.createElement("option");o.value=f.n;dl.appendChild(o);});
    $("pcat").value=plan.cat;$("ppct").value=plan.pct;$("pby").value=plan.by;
    $("pcat").addEventListener("change",function(){plan.cat=this.value;savePlan();renderPlan();});
    $("ppct").addEventListener("change",function(){var v=Math.round(+this.value);if(!(v>=10))v=10;if(v>90)v=90;plan.pct=v;this.value=v;savePlan();renderPlan();});
    $("pby").addEventListener("change",function(){plan.by=this.value==="cal"?"cal":"plate";savePlan();renderPlan();});
    $("padd").addEventListener("click",addToPlan);
    $("pcopy").addEventListener("click",function(){
      var m=$("pmsg");
      if(!log.length){m.textContent="Your log is empty. Log some foods in the section above first.";return;}
      log.forEach(function(it){if(by(it.k))plan.items.push(it.k);});
      savePlan();renderPlan();
      m.textContent="Added "+log.length+(log.length===1?" food":" foods")+" from today's log to your plan.";
    });
    $("pfood").addEventListener("keydown",function(e){if(e.key==="Enter"){e.preventDefault();addToPlan();}});
    $("pclear").addEventListener("click",function(){plan.items=[];savePlan();renderPlan();});
  }
  /* ---------- Share your burden ---------- */
  // Later, paste your API Gateway URL here so messages are delivered to your inbox automatically.
  // While this is empty, the form opens the visitor's own email app with the message ready to send.
  var ENDPOINT="";
  var TO=["bamidele5050","gmail.com"].join("@");
  function wordCount(s){var m=s.trim().match(/\S+/g);return m?m.length:0;}
  function buildBurden(){
    var msg=$("bmsg"),cnt=$("bcount"),st=$("bstatus"),em=$("bemail"),btn=$("bsend"),cp=$("bcopy");
    function upd(){var n=wordCount(msg.value);cnt.textContent=n+" / 500 words";cnt.className="count"+(n>500?" over":"");}
    function say(t,bad){st.textContent=t;st.className="small"+(bad?" err":"");}
    msg.addEventListener("input",upd);upd();
    cp.addEventListener("click",function(){
      var txt=msg.value.trim()+"\n\nReply to: "+em.value.trim();
      try{navigator.clipboard.writeText(txt).then(function(){say("Message copied. Paste it into an email to "+TO+".");});}
      catch(e){msg.select();say("Select and copy your message, then email it to "+TO+".");}
    });
    $("bform").addEventListener("submit",function(e){
      e.preventDefault();cp.hidden=true;
      if($("bhp").value)return;
      var email=em.value.trim(),text=msg.value.trim(),n=wordCount(text);
      if(!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)){say("Please enter a valid email address so I can reply.",true);em.focus();return;}
      if(!n){say("Please write your message first.",true);msg.focus();return;}
      if(n>500){say("Your message is "+n+" words. Please shorten it to 500 words or fewer.",true);msg.focus();return;}
      if(ENDPOINT){
        btn.disabled=true;say("Sending...");
        fetch(ENDPOINT,{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({email:email,message:text,sentAt:new Date().toISOString()})})
          .then(function(r){if(!r.ok)throw new Error("bad response");msg.value="";upd();say("Thank you. Your message has been sent and I will reply to your email.");})
          .catch(function(){say("Sorry, that didn't send. Please try again in a moment.",true);})
          .then(function(){btn.disabled=false;});
      }else{
        window.location.href="mailto:"+TO+"?subject="+encodeURIComponent("Life Orange: a message to Taiwo")+"&body="+encodeURIComponent(text+"\n\nReply to: "+email);
        say("Your email app should open with your message ready to send. If it doesn't, copy your message and email it to "+TO+".");
        cp.hidden=false;
      }
    });
  }
  $("reset").addEventListener("click",function(){log=[];save();render();});
  $("date").textContent=today.toLocaleDateString("en-GB",{weekday:"long",day:"numeric",month:"long"});
  load();buildChips();buildFoods();render();
  loadPlan();buildPlanUI();renderPlan();buildBurden();
})();
</script>
</body>
</html>
EOF


sed -i \
  "s/SERVER_HOSTNAME/$HOSTNAME/g" \
  /var/www/html/index.html
curl --fail http://localhost/
