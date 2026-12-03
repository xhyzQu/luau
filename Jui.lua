return function(ctx)
local sv, ut = ctx.svc, ctx.ut; local uis = sv.uis;
local BRAND = ctx.brand or { Name = "NEXUS", Tag = "nexus" };
-- Six SURFACE themes plus an accent. A theme owns the surfaces - background, panel, rules, text -
local THEMES = {
-- Default is NEUTRAL on purpose. It is the only theme whose accent the user can change, so any
Rose = {
bg = Color3.fromRGB(16, 15, 18), panel = Color3.fromRGB(25, 24, 28),
panel2 = Color3.fromRGB(31, 30, 35), side = Color3.fromRGB(21, 20, 24),
rail = Color3.fromRGB(13, 12, 15), inset = Color3.fromRGB(11, 10, 13),
line = Color3.fromRGB(52, 50, 58), txt = Color3.fromRGB(242, 241, 245),
dim = Color3.fromRGB(154, 152, 163), cat = Color3.fromRGB(118, 116, 128),
},
Halloween = {
bg = Color3.fromRGB(14, 10, 11), panel = Color3.fromRGB(25, 18, 22),
panel2 = Color3.fromRGB(33, 23, 27), side = Color3.fromRGB(21, 15, 18),
rail = Color3.fromRGB(13, 9, 11), inset = Color3.fromRGB(8, 5, 6),
line = Color3.fromRGB(62, 42, 34), txt = Color3.fromRGB(245, 235, 221),
dim = Color3.fromRGB(185, 163, 141), cat = Color3.fromRGB(142, 115, 88),
},
Christmas = {
bg = Color3.fromRGB(10, 18, 14), panel = Color3.fromRGB(19, 30, 24),
panel2 = Color3.fromRGB(26, 39, 33), side = Color3.fromRGB(17, 27, 22),
rail = Color3.fromRGB(8, 15, 11), inset = Color3.fromRGB(7, 13, 10),
line = Color3.fromRGB(39, 54, 46), txt = Color3.fromRGB(241, 246, 242),
dim = Color3.fromRGB(162, 181, 168), cat = Color3.fromRGB(116, 138, 124),
},
-- Neon is a cold theme top to bottom: the blue is in every surface, not just the accent. The
-- surfaces sit darker and further towards navy than the first pass, so the cyan has somewhere to
-- glow FROM instead of sitting on a washed-out grey-blue.
Neon = {
bg = Color3.fromRGB(5, 7, 14), panel = Color3.fromRGB(11, 15, 28),
panel2 = Color3.fromRGB(16, 22, 40), side = Color3.fromRGB(8, 11, 20),
rail = Color3.fromRGB(4, 5, 10), inset = Color3.fromRGB(3, 4, 9),
line = Color3.fromRGB(30, 44, 74), txt = Color3.fromRGB(228, 238, 255),
dim = Color3.fromRGB(138, 158, 192), cat = Color3.fromRGB(100, 122, 164),
},
-- Sakura is lotus pink - hồng cánh sen - and it is deliberately NOT Rose. Rose is a coral pink;
Sakura = {
bg = Color3.fromRGB(26, 14, 21), panel = Color3.fromRGB(39, 22, 34),
panel2 = Color3.fromRGB(51, 28, 44), side = Color3.fromRGB(32, 18, 27),
rail = Color3.fromRGB(20, 11, 17), inset = Color3.fromRGB(18, 10, 16),
line = Color3.fromRGB(82, 48, 63), txt = Color3.fromRGB(253, 239, 246),
dim = Color3.fromRGB(203, 163, 184), cat = Color3.fromRGB(160, 116, 139),
},
-- Liquid Glass. Apple's material, rebuilt from the three things a Roblox ScreenGui can actually do:
--   tr    transparency per SURFACE entry (0 = opaque). Only surfaces are listed: 'line', 'act' and
--         'acc' are deliberately absent, because a stroke or a hover wash is already translucent on
--         purpose and must not be forced to a fixed alpha.
--   radk  corner() multiplier. 6px window -> 20px, 4px chip -> 14px, pills stay pills because a
--         radius past half the height is clamped by the engine anyway.
--   gloss specular ramp as {position, alpha} pairs, top to bottom. The step between 40% and 41% is
--         the hard reflection edge in the reference; a soft ramp reads as fog instead.
Glass = {
bg = Color3.fromRGB(11, 16, 23), panel = Color3.fromRGB(34, 43, 58),
panel2 = Color3.fromRGB(42, 52, 68), side = Color3.fromRGB(21, 27, 36),
rail = Color3.fromRGB(13, 18, 25), inset = Color3.fromRGB(5, 8, 13),
line = Color3.fromRGB(238, 245, 255), txt = Color3.fromRGB(247, 251, 255),
dim = Color3.fromRGB(186, 198, 214), cat = Color3.fromRGB(141, 158, 181),
tr = {bg = .20, panel = .32, panel2 = .36, side = .26, rail = .28, inset = .24},
radk = 1.5,
gloss = {{0, .44}, {.02, .22}, {.26, .18}, {.30, .03}, {.40, 0}, {1, .10}},
},
};
-- act/acc stay two shades of one hue on purpose: 'act' paints active surfaces, 'acc' paints the
-- "live" states - and the mobile buttons, where black text sits on top, so 'acc' must stay bright.
local ACCENTS = {
Rose = {Color3.fromRGB(233, 86, 114), Color3.fromRGB(255, 143, 171)},
-- Lotus (hồng cánh sen) exists because Sakura used to borrow Rose, and the two cards then looked
-- like the same theme twice. It is lighter and further towards magenta than Rose, so the swatch
-- reads as a different hue even side by side at 16px.
Lotus = {Color3.fromRGB(239, 95, 152), Color3.fromRGB(255, 159, 194)},
Pumpkin = {Color3.fromRGB(255, 122, 47), Color3.fromRGB(255, 176, 103)},
Blood = {Color3.fromRGB(217, 54, 54), Color3.fromRGB(242, 106, 106)},
Emerald = {Color3.fromRGB(63, 191, 127), Color3.fromRGB(126, 214, 168)},
Gold = {Color3.fromRGB(212, 165, 72), Color3.fromRGB(233, 196, 126)},
Ice = {Color3.fromRGB(90, 184, 232), Color3.fromRGB(138, 212, 244)},
-- Glacier is the system blue Apple ships its own glass material with. It is deliberately NOT Ice:
-- Ice is a pale cyan that reads "toy" next to a frosted panel, while this one is saturated enough to
-- stay the only hue on screen without competing with the white rim.
Glacier = {Color3.fromRGB(10, 132, 255), Color3.fromRGB(90, 200, 250)},
Violet = {Color3.fromRGB(154, 107, 240), Color3.fromRGB(186, 152, 247)},
Cyan = {Color3.fromRGB(47, 212, 196), Color3.fromRGB(122, 231, 219)},
};
local THEME_ACCENT = {Rose = "Rose", Halloween = "Pumpkin", Christmas = "Blood",
Neon = "Cyan", Sakura = "Lotus", Glass = "Glacier"};
-- Internal keys stay Rose / Halloween / Christmas so profiles saved before the rename keep loading;
-- only the caption on the card changes. The plain dark theme is called "Default" now.
local THEME_LABEL = {Rose = "Default", Halloween = "Halloween", Christmas = "Christmas",
Neon = "Neon", Sakura = "Sakura", Glass = "Liquid Glass"};
-- Ordered, because the chip row is drawn left to right and a map has no order. Lotus is appended
-- rather than inserted: the first eight positions are what existing profiles and muscle memory
-- point at, and a new swatch in the middle would shift every one of them.
local ACCENT_ORDER = {"Rose", "Pumpkin", "Blood", "Emerald", "Gold", "Ice", "Violet", "Cyan", "Lotus", "Glacier"};
-- A one-step lift used for hover fills. Adding a constant keeps the hue exactly, so a hover can
-- never drift towards rose just because the base surface happens to be rose.
local function lift(c, d)
return Color3.new(math.clamp(c.R + d, 0, 1), math.clamp(c.G + d, 0, 1), math.clamp(c.B + d, 0, 1));
end
-- Blending a neutral surface towards the accent is what makes the accent read as a THEME on
local function tint(c, a, k)
if k <= 0 then return c end
local m = math.max(c.R, math.max(c.G, c.B)); local am = math.max(a.R, math.max(a.G, a.B));
if m <= 0 or am <= 0 then return c end
local f = (m * 1.45) / am;
local function ch(b, x)
return math.clamp(b + (math.clamp(x * f, 0, 1) - b) * k, 0, 1); end
return Color3.new(ch(c.R, a.R), ch(c.G, a.G), ch(c.B, a.B));
end
-- A colour packed into one integer, so a palette entry can be looked up by the fill colour an
-- instance actually carries. ckey() below is the same function; this copy exists because the widget
-- funnel (new) sits ABOVE ckey in the file and needs it at build time, not at theme-switch time.
local function pkey(c)
if not c or not c.R then return nil; end
return math.floor(c.R * 255 + .5) * 65536 + math.floor(c.G * 255 + .5) * 256 + math.floor(c.B * 255 + .5);
end
local function mkpal(tn, an)
-- Normalise the name HERE, not only in applytheme. A profile saved before a theme was removed
if not THEMES[tn] then tn = "Rose"; end
local t = THEMES[tn];
local k = an; if not k or not ACCENTS[k] then k = THEME_ACCENT[tn] or "Rose"; end
local a = ACCENTS[k] or ACCENTS.Rose;
-- ONLY Default tints its surfaces from the accent. Every other theme's surfaces are its identity:
-- tinting them was what turned Christmas red the moment the accent happened to be Blood, and it
-- also meant the accent could never be "the only hue on screen" anywhere.
local tk = (tn == "Rose") and .40 or 0;
local function S(x) return tint(x, a[1], tk) end
local p = {
bg = S(t.bg), panel = S(t.panel), panel2 = S(t.panel2), side = S(t.side), rail = S(t.rail),
inset = S(t.inset), line = S(t.line), txt = t.txt, dim = t.dim, cat = t.cat,
-- raise1/raise2 are palette ENTRIES, not expressions computed at the call site. Anything derived
-- outside this table would be a colour the theme map has never seen, so a switch could not remap
-- it - which is exactly how the title bar and the buttons stayed rose while everything else moved.
raise1 = lift(S(t.panel2), .055), raise2 = lift(S(t.panel), .05),
elem = Color3.fromRGB(255, 255, 255),
act = a[1], acc = a[2],
warn = Color3.fromRGB(198, 54, 54), ok = Color3.fromRGB(88, 208, 138),
amber = Color3.fromRGB(238, 190, 96), black = Color3.fromRGB(10, 10, 12),
};
-- 'tr' is declared per palette NAME, but the only thing an instance knows about itself is the fill
if t.tr then
local m = {};
for k, al in next, t.tr do
local c = p[k];
if c and c.R then m[pkey(c)] = al; end
end
p.trk = m;
end
p.radk = t.radk or 1; p.gloss = t.gloss;
return p;
end
local C = mkpal("Rose");
-- Glass bookkeeping lives ON the instances, as attributes - NOT in a side table.
--   nxbg   the transparency the instance had before glass touched it (restored exactly on the way out)
--   nxrad  the radius corner() was ASKED for, before the theme multiplier
local function applyglass(o)
local m = C.trk;
local a = m and m[pkey(o.BackgroundColor3)];
if a ~= nil then
if o:GetAttribute("nxbg") == nil then o:SetAttribute("nxbg", o.BackgroundTransparency); end
o.BackgroundTransparency = a;
elseif o:GetAttribute("nxbg") ~= nil then
o.BackgroundTransparency = o:GetAttribute("nxbg"); o:SetAttribute("nxbg", nil);
end
end;
local function new(cl, pr, pa)
local i = Instance.new(cl); if pr then
for k, v in pr do
if v ~= nil then pcall(function() i[k] = v; end);
end
end
end
-- A widget built while the glass theme is active must be as translucent as one that was recoloured
-- into it. Without this, every page opened after a theme switch came up opaque.
if C.trk and i:IsA("GuiObject") then pcall(applyglass, i); end;
i.Parent = pa; return i;
end; -- Corner radius is used RAW now (it used to be silently padded by +3). The new design is
-- deliberately tighter: rects sit at 4, while pills/knobs still pass half their own height
local function corner(i, r)
local k = C.radk or 1; local base = r or 4;
local ui = new("UICorner", { CornerRadius = UDim.new(0, math.floor(base * k + .5)) }, i);
ui:SetAttribute("nxrad", base);
return ui;
end; local function stroke(i, col, tr, th)
return new("UIStroke", {
Color = col or C.line, Thickness = th or 1, Transparency = tr or 0,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, i); end;
-- The specular band. One white overlay per panel, sized 1,1, carrying a UIGradient whose TRANSPARENCY
local function glossseq(st)
local kp = {};
if type(st) == "table" then
for i = 1, #st do
local s = st[i];
kp[#kp + 1] = NumberSequenceKeypoint.new(s[1], math.clamp(1 - s[2], 0, 1));
end; end
if #kp < 2 then
kp = { NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 1) };
end
return NumberSequence.new(kp);
end;
local function gloss(par, r, inset)
-- 'inset' cancels the parent's UIPadding: a card pads its children by 3px, so a 1,1 overlay would
-- stop 3px short of the rim and its rounded corners would not line up with the card's. Growing it by
-- the same amount and pulling it back by the same amount puts it exactly on the card's own edge.
inset = inset or 0;
-- BackgroundTransparency is read from the palette at BUILD time as well as on every switch: a page
-- opened while glass is active would otherwise come up with its bands invisible until the user
-- touched the theme again.
local f = new("Frame", {
Name = "__nxgloss", BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = C.gloss and 0 or 1,
Position = UDim2.fromOffset(-inset, -inset),
Size = UDim2.new(1, inset * 2, 1, inset * 2), BorderSizePixel = 0, ZIndex = 0,
}, par); corner(f, r or 4);
new("UIGradient", { Transparency = glossseq(C.gloss), Rotation = 90 }, f);
return f;
end;
local function pad(i, n, r)
return new("UIPadding", {
PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n),
PaddingLeft = UDim.new(0, r or n), PaddingRight = UDim.new(0, r or n),
}, i); end;
local function vlist(i, gap)
return new("UIListLayout", {
Padding = UDim.new(0, gap or 7), SortOrder = Enum.SortOrder.LayoutOrder,
FillDirection = Enum.FillDirection.Vertical,
}, i); end;
-- Surface gradients. A UIGradient's colour is MULTIPLIED with the parent's BackgroundColor3, so a
local function cseq(c1, c2)
return ColorSequence.new({ ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2) }); end;
local function grad(i, c1, c2, rot)
return new("UIGradient", { Color = cseq(c1, c2), Rotation = rot or 90 }, i); end;
-- Rail tab animation. TweenService is fetched here rather than through ctx.svc, because that
local tween = game:GetService("TweenService"); local running = {};
local function anim(i, dur, style, dir, pr)
local old = running[i]; if old then pcall(function() old:Cancel(); end); end
local t; if pcall(function() t = tween:Create(i, TweenInfo.new(dur, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), pr); end) and t then
running[i] = t; pcall(function() t:Play(); end); end
end;
-- Kills whatever tween is in flight on an instance. Writing a property directly does NOT stop a
local function animstop(i)
local t = running[i]; if t then pcall(function() t:Cancel(); end); running[i] = nil; end
end;
local function txt(pr, pa)
pr.BackgroundTransparency = 1; pr.Font = pr.Font or Enum.Font.Gotham;
-- Every label the hub builds says what it is meant to say. An Instance.new("TextLabel") is born
-- with the engine caption "Label", and a label that forgets to pass Text would show it.
pr.Text = pr.Text or "";
pr.TextColor3 = pr.TextColor3 or C.txt; pr.TextSize = pr.TextSize or 12;
pr.TextXAlignment = pr.TextXAlignment or Enum.TextXAlignment.Left; pr.TextYAlignment = pr.TextYAlignment or Enum.TextYAlignment.Center;
return new("TextLabel", pr, pa); end;
-- Rail icons. The hub has no image assets, so every icon is drawn from primitives inside a
local function mkicon(kind, par, sz, col, surf)
local f = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.fromOffset(sz, sz),
AnchorPoint = Vector2.new(.5, .5), BorderSizePixel = 0,
}, par); local fg, bs = {}, {};
local u = sz / 16;
local function p(x, y, w, h, rot, isbg, rad)
local t = isbg and bs or fg; local o = new("Frame", {
BackgroundColor3 = isbg and surf or col, BorderSizePixel = 0,
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, x * u, .5, y * u),
Size = UDim2.fromOffset(math.max(w * u, 1), math.max(h * u, 1)), Rotation = rot or 0,
}, f); corner(o, (rad or math.min(w, h) * .5) * u);
t[#t + 1] = o; return o; end
-- Hai nguyen thuy nua, vi khong phai net nao cung thang truc. `seg` la mot vien thuoc giua hai
local at2 = math.atan2 or math.atan;
local function seg(x1, y1, x2, y2, t)
local dx, dy = x2 - x1, y2 - y1;
local len = math.sqrt(dx * dx + dy * dy);
return p((x1 + x2) * .5, (y1 + y2) * .5, len, t, math.deg(at2(dy, dx)));
end
local function ring(x, y, d, t)
p(x, y, d, d);
p(x, y, math.max(d - t * 2, 1), math.max(d - t * 2, 1), 0, true);
end
if kind == "shield" then
-- NET RONG: bon thanh + hai doan cheo lam mieng V. Khong duc lo nen khong phu thuoc mau nen.
-- Ti le 10 rong x 13 cao. Ban dac cu 11x12 (gan vuong) doc ra cai phong bi, va o 16px dau
-- nhon cua hinh thoi bi an mat nen khong con ra hinh khien.
p(0, -5.8, 10, 1.5); p(-4.25, -3.2, 1.5, 6.8); p(4.25, -3.2, 1.5, 6.8);
seg(-4.25, 0.2, 0, 6.4, 1.5); seg(4.25, 0.2, 0, 6.4, 1.5);
elseif kind == "zap" then
-- HAI CHEVRON ">>", khong phai tia set. Da raster 6 kieu tia o 1x that: kieu nao cung thanh
-- mot vet cheo lien, vi khuc Z chi 3px ma ca tia chi rong 3px nen bo tron an het hinh dang.
-- Hai chevron doc duoc ngay o 16px va dung nghia "dash" cua tab Dash Assist/BFC.
seg(-1.2, -5.8, 3.2, 0, 2.2); seg(3.2, 0, -1.2, 5.8, 2.2); seg(-5.8, -5.8, -1.4, 0, 2.2);
seg(-1.4, 0, -5.8, 5.8, 2.2);
elseif kind == "swords" then
-- NET RONG: luoi + chuoi + duoi, tat ca 1.5 day. Ban dac cu luoi 2.8 nhung khi render chi con
-- 2px va chuoi con 1px, nen ca cai doc ra dau cong chu khong ra thanh kiem.
p(0, -2, 1.5, 9.4); p(0, 3.4, 8.4, 1.5); p(0, 5.6, 1.5, 3);
p(0, 7, 3.4, 1.5);
elseif kind == "crosshair" then
ring(0, 0, 10, 1.4); p(0, -5.9, 1.4, 3); p(0, 5.9, 1.4, 3);
p(-5.9, 0, 3, 1.4); p(5.9, 0, 3, 1.4); p(0, 0, 2.2, 2.2);
elseif kind == "eye" then
-- HINH THOI, khong phai vo bau. p() luon bo tron toi da, nen mot hinh chu nhat det 13.4x7.2
-- van ra mot cai vien thuoc / cong tac o 16px. Bon canh hinh thoi cho hai dau nhon, va chinh
-- hai dau nhon do moi doc ra "mat". Net 2.8 de khong bi mat khi ha xuong 16px.
seg(-7, 0, 0, -4, 2.8); seg(0, -4, 7, 0, 2.8); seg(7, 0, 0, 4, 2.8);
seg(0, 4, -7, 0, 2.8); p(0, 0, 3.6, 3.6);
elseif kind == "film" then
-- Khung phai giu GOC VUONG (rad 1.4). De mac dinh thi 12.6x10.4 bo tron 5.2 thanh hinh tron,
-- va hai thanh doc ben trong doc ra khau do (aperture) chu khong ra cuon phim.
p(0, 0, 12.6, 10.4, 0, false, 1.4); p(0, 0, 9.6, 7.4, 0, true, 1); p(-2.9, 0, 1.6, 7.4);
p(2.9, 0, 1.6, 7.4);
elseif kind == "discord" then
-- The mascot: a wide rounded face with two ears flaring up at the corners, and two eyes PUNCHED in
p(-5.3, -4.5, 3.3, 4.6, -27); p(5.3, -4.5, 3.3, 4.6, 27);
p(0, 1, 12.6, 8.8, 0, false, 3.4);
p(-2.9, .7, 1.9, 3.1, 0, true, 1); p(2.9, .7, 1.9, 3.1, 0, true, 1);
elseif kind == "wrench" then
-- Vong tron + can thang CHINH LA kinh lup, nen phai khoet mot mieng o goc tren-phai de vong
-- ho thanh chu C. Do la tin hieu duy nhat phan biet co le voi kinh lup o 16px; da thu ban
-- khoet nho 3.2 va ban mieng huong len, ca hai van ra kinh lup.
seg(-5.4, 5.4, 1, -1, 3); ring(3.4, -3.4, 7.6, 2.2); p(6.4, -6.4, 4.6, 4.6, 0, true, 0.4);
elseif kind == "music" then
p(-3.2, 3.6, 3.6, 3.6); p(2.6, 2.2, 3.6, 3.6); p(-1.6, -0.6, 1.3, 5.2);
p(4.2, -2, 1.3, 5.2); p(1.3, -3.8, 6.6, 1.4, -12);
elseif kind == "settings" then
-- Ba thanh truot + ba nut. Khong khoet lo: o 16px khe giua lo va nut mong hon 1px nen no
-- thanh nhieu, con nut dam hon thanh thi tu no da doc ra nut truot.
p(0, -4, 11, 1.8); p(0, 0, 11, 1.8); p(0, 4, 11, 1.8);
p(-2.6, -4, 3.6, 3.6); p(2.4, 0, 3.6, 3.6); p(-0.4, 4, 3.6, 3.6);
elseif kind == "search" then
-- Magnifier: a ring (a filled disc with a smaller surface-coloured disc punched out of it) plus a
-- 45 degree handle. -45 tilts the bar so it runs down-right, away from the ring.
p(-1.6, -1.6, 7.4, 7.4); p(-1.6, -1.6, 5, 5, 0, true); p(2.9, 2.9, 1.8, 5.2, -45);
elseif kind == "pumpkin" then
-- Bí ngô: thân bầu dẹt + cuống ngắn, hai mắt xéo và miệng được "đục" bằng màu nền. Chính mấy vết
-- đục đó mới làm nó đọc ra quả bí, chứ không chỉ là một cục tròn.
p(0, 1.7, 12.8, 8.4); p(0, -4.7, 1.6, 3.4, 0, false, .4);
p(-2.9, .1, 3.3, 1.7, 28, true, .2); p(2.9, .1, 3.3, 1.7, -28, true, .2);
p(0, 3.2, 6.0, 1.9, 0, true, .3);
p(-1.8, 3.2, .7, 1.9, 0, false, .1); p(0, 3.2, .7, 1.9, 0, false, .1); p(1.8, 3.2, .7, 1.9, 0, false, .1);
elseif kind == "skull" then
-- Cranium plus a narrower jaw. The two eyes, the nose and the two tooth gaps are punched out in
-- the surface colour: at 16px a solid head just reads as a rounded box, and the holes are what
-- make it a skull. Teeth are what stop it reading as a smiling face.
p(0, -2.2, 9.6, 8.6); p(0, 3.2, 6, 3.2); p(-2.3, -2.6, 2.9, 3.1, 0, true);
p(2.3, -2.6, 2.9, 3.1, 0, true); p(0, 0.7, 1.3, 1.6, 0, true); p(-1.3, 4, 1, 1.6, 0, true);
p(1.3, 4, 1, 1.6, 0, true);
else
p(0, 0, 10, 10); end
local api = { f = f };
function api.Set(_, c, s)
for _, o in ipairs(fg) do o.BackgroundColor3 = c; end
for _, o in ipairs(bs) do o.BackgroundColor3 = s; end
end
return api; end;
-- Rail labels are too narrow for full tab names, so each tab gets a short tag. Anything not
-- listed falls back to its first 5 characters, so adding a tab never breaks the rail.
local SHORT = {
["Auto Block"] = "BLOCK", ["Dash Assist/BFC"] = "BFC", ["Combat"] = "COMBAT",
["Lock On"] = "LOCK", ["ESP"] = "ESP", ["Anim Filter"] = "ANIM",
["Misc"] = "MISC", ["Auto Piano"] = "PIANO", ["Settings"] = "SETUP",
["Balatant"] = "KILL",
};
local function shortof(n)
local s = SHORT[n]; if s then return s; end
return string.upper(tostring(n or "")):sub(1, 5); end;
local function fire(cb, ...)
if not cb then return; end
local a = table.pack(...); task.spawn(function() pcall(cb, table.unpack(a, 1, a.n));
end); end;
local parent; pcall(function() if type(gethui) == "function" then parent = gethui();
end; end);
if not parent then pcall(function() parent = game:GetService("CoreGui"); end);
end; if not parent then parent = sv.lp:WaitForChild("PlayerGui");
end; local sg = new("ScreenGui", {
Name = (BRAND and BRAND.Tag or "hub") .. "_ui",
ResetOnSpawn = false, IgnoreGuiInset = true,
DisplayOrder = 900, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parent); pcall(function()
if type(protectgui) == "function" then protectgui(sg); elseif type(syn) == "table" and type(syn.protect_gui) == "function" then syn.protect_gui(sg);
end
end); local shade = new("TextButton", {
Name = "Shield", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
Text = "", Visible = false, ZIndex = 59, AutoButtonColor = false,
}, sg); local dragfn = nil;
local capture = nil; local hidefn = nil;
ut.add(uis.InputChanged:Connect(function(io)
if not dragfn then return; end
local t = io.UserInputType; if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
dragfn(io.Position); end
end)); ut.add(uis.InputEnded:Connect(function(io)
local t = io.UserInputType; if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
dragfn = nil; end
end)); local function begin_drag(io, fn)
local t = io.UserInputType; if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return false;
end
dragfn = fn; fn(io.Position);
return true; end;
local openpop = nil; local function closepop()
if openpop then
openpop.Visible = false; openpop = nil;
end
shade.Visible = false; end;
local function showpop(p)
closepop(); p.Visible = true;
shade.Visible = true; openpop = p;
end; ut.add(shade.MouseButton1Click:Connect(closepop));
local lib = {
flags = {},
opts = {},
kbs = {},
theme = {
ok = C.ok, amber = C.amber, warn = C.warn,
bg = C.bg, elem = C.panel, elem2 = C.panel2, txt = C.txt, dim = C.dim,
act = C.act, acc = C.acc, on = C.black, line = C.line,
},
gui = false,
cfgname = "Default",
autoname = nil,
cfgd = nil,
dir = nil,
loading = false,
tpend = false,
masked = false,
custom = true,
-- Widgets that show a colour of their own (the theme cards, the accent chips) cannot be repainted
-- by the generic tree walk, because their fill is not a palette colour. They register a refresh
-- here instead, and applytheme runs them once the tree has been remapped.
themewatch = {},
}; local seq = 0;
local function nid(p) seq += 1; return (p or "__e") .. tostring(seq);
end; local tabs = {};
local function enum2str(v)
if typeof(v) == "EnumItem" then return v.Name; end
if type(v) == "string" then return v; end
return nil; end;
local function str2enum(s)
if type(s) ~= "string" or s == "" or s == "None" then return nil; end
if s == "MouseLeft" then return Enum.UserInputType.MouseButton1; end
if s == "MouseRight" then return Enum.UserInputType.MouseButton2; end
local ok, kc = pcall(function() return Enum.KeyCode[s]; end);
if ok and kc ~= nil then return kc; end
local ok2, it = pcall(function() return Enum.UserInputType[s]; end);
if ok2 and it ~= nil then return it; end
return nil; end;
local function keymatch(b, io)
if typeof(b) == "EnumItem" then
if b.EnumType == Enum.KeyCode then
return io.UserInputType == Enum.UserInputType.Keyboard and io.KeyCode == b; end
return io.UserInputType == b; end
if type(b) == "string" and b ~= "" and b ~= "None" then
if io.UserInputType == Enum.UserInputType.Keyboard then return io.KeyCode.Name == b; end
if b == "MouseLeft" then return io.UserInputType == Enum.UserInputType.MouseButton1; end
if b == "MouseRight" then return io.UserInputType == Enum.UserInputType.MouseButton2; end
end
return false; end;
-- ---- row descriptions ---------------------------------------------------------
local DESC = {
cfg_auto = "load the saved config when the script runs",
-- Black flash chain
-- Black flash chain
BFCEnabled = "chain the black flash on a landed hit",
DFArcNoStick = "keep the arc off walls and props",
AutoFeintBFC = "feint before the chain commits",
DFArcAutoAngle = "pick the arc angle from the target",
DFArcAngle = "hold the arc at the angle above",
BFCCustomize = "unlock the arc shape controls",
BFCCurve = "bend the dash path",
BFCCycleCurve = "cycle curve types on every dash",
BFCCurveDash = "apply the curve to the dash itself",
BFCLockArc = "keep the arc aimed at one target",
BFCBackPred = "aim behind a moving target",
BFCArcOver = "arc above the target, not through it",
BFCAutoLock = "lock on as soon as a black flash starts",
-- Side dash
DAOn = "side dash on a key press",
DASettle = "land behind the target after dashing",
DALock = "keep the target locked while dashing",
DAM1 = "swing straight after the dash",
DBOn = "push the dash further and faster",
-- Auto block
ABEnabled = "hold block on its own while idle",
ABOnlyLocked = "only block the locked target",
ABOnlyAngle = "only block inside the block angle",
ABFaceMe = "only block when the attacker faces you",
ABThreatLock = "turn the body to whoever Auto Block reacts to",
ABAngleVis = "draw the block cone on screen",
ABOnlySelected = "only block the chosen player",
ABIgnore = "players to never block or punish, comma separated",
ABPunish = "punish a blocked hit automatically",
ABDashPunish = "punish after a side dash",
M1Catch = "catch an M1 out of a block",
ABSelfBlockPun = "punish after a block you held yourself",
-- Counter and prediction
AutoCounter = "parry the frame the hit lands",
CTFront = "only counter from the front",
PredSmoothComp = "smooth the prediction jitter",
LockOn = "keep a target locked at all times",
TPLook = "TP behind a player who looks at you",
TPLookBehind = "land behind instead of in front",
AbilDeac = "drop the ability when it is spent",
-- Characters
AutoRatio = "hit the ratio mark on its own",
AutoHK4 = "run the 4th hit without input",
AutoRuptureTwice = "fire Rupture again when its USE TWICE window opens",
AutoHKB = "throw the ball on its own",
AutoGojo3R = "run the 3 + R combo",
AutoGojo4R = "run the 4 + R combo",
AutoMegToad = "summon toad then Nue",
AutoMegBird = "take off on the bird",
AutoMegRabbit = "shadow step into rabbit",
AutoHig4 = "run the 4 + 1 combo",
AutoHig42 = "run the 4 + 2 combo",
VoteView = "show the domain vote on screen",
AutoHiguQTE = "clear the QTE automatically",
AutoHiguDomain = "cast the domain when it is ready",
HarutaDodge = "dodge incoming hits on its own",
AutoBackstab = "turn and stab from behind",
AutoRyuDash1 = "dash then M1 without input",
AutoYGR2 = "recast Garuda the moment it lands",
AutoYGR = "recast Garuda on the rebound",
AutoYRR = "chain Rising Star into R",
AutoYMB = "chain Mass Breaker into R",
AutoYGS = "chain Garuda Stab into R",
AutoTodoClap = "clap on the perfect frame",
AutoTodoR = "use the R variant of the combo",
AutoRHit = "land the R follow-up",
TodoM1Swap = "swing after swapping places",
SwiftKickVariant = "use the kick variant instead",
-- Utility
Invis = "hide your character locally",
KANoclip = "walk through walls",
KABypass = "ignore the anti-cheat checks",
InfJump = "jump again while in the air",
InfDash = "dash without a cooldown",
WSOn = "override the walk speed",
AntiStun = "shake off stuns",
NoBlockSlow = "block without losing speed",
DomWalk = "walk into enemy domains",
FlyOn = "free flight",
AutoSurf = "float on a head automatically",
AutoHeadTap = "tap heads without input",
EmoteSlot = "add an extra emote slot",
RespOn = "respawn without the timer",
RespBreak = "force the death register to fire",
GrabItem = "pull the chosen item to you",
TPAttack = "teleport behind and attack",
-- Piano and UI
PianoMute = "play the sheet without sound",
MobileBtns = "show the button panel",
MobileLock = "lock the panel in place",
MobileDrops = "turn dropdown values into buttons",
MobileGuiBtn = "button that toggles the hub",
KBListOn = "list every bound key on screen",
KBListAll = "include keys with nothing bound",
SafeMode = "hide the hub window and every notification",
SafeModeKey = "toggle Safe Mode without opening the menu",
};
local function rdesc(o)
if type(o) ~= "table" then return nil; end
if o.Desc then return o.Desc; end
if o.Flag then return DESC[o.Flag]; end
return nil; end;
-- Be ngang that cua mot chuoi o TextSize cho truoc. Dung de biet mot cai ten co lot vao cot cua no
-- khong, thay vi doan bang so ky tu. pcall vi khong phai executor nao cung expose TextService; tra 0
-- nghia la "khong biet", va caller giu nguyen bo cuc cu.
local TEXTSVC;
local function txtneed(s, px)
if not TEXTSVC then
local ok, t = pcall(function() return game:GetService("TextService"); end);
TEXTSVC = (ok and t) or false; end
if not TEXTSVC then return 0; end
local ok2, v = pcall(function()
return TEXTSVC:GetTextSize(s, px, Enum.Font.Gotham, Vector2.new(1000, 40)).X; end);
return (ok2 and tonumber(v)) or 0; end;
-- MOI HANG MOT LayoutOrder RIENG. Truoc day moi hang deu la 7, ma UIListLayout sap theo dung khoa do:
-- bang nhau thi thu tu hien thi phu thuoc buoc sap xep chu khong phai thu tu dang ky. Hau qua da thay
-- that (anh nguoi dung 2026-10-29): khoi "M1 After Side Dash / M1 Delay / Cooldown / Side Dash Key"
-- nam LEN TREN "Enabled", tuc ca the bi xoay vong, va cu them mot hang la lai dao. Cap phat so tang
-- dan tu 1000 thi thu tu = thu tu dang ky, va `pin()` (dat 1..n) van luon thang len truoc.
local function nxt(g)
if not g then return 1000; end
local n = (g.__ln or 0) + 1; g.__ln = n;
return 1000 + n; end;
local function row(g, h, name, nameoff, topname, desc)
-- A row is a LIST LINE now, not a surface of its own. It used to paint a near-invisible white
local first = true;
for _, ch in ipairs(g.c:GetChildren()) do
if ch:IsA("GuiObject") then first = false; break; end
end
-- A described row is 12px taller and its name moves to the top line. Everything else about the
-- row is unchanged, so a group that mixes described and plain rows still lines up: only the rows
-- that carry a second line grow, and the card's list layout absorbs the difference.
local H = h or 32; if desc then H = H + 12; topname = true; end
local r = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, H),
BorderSizePixel = 0, LayoutOrder = nxt(g),
}, g.c); corner(r, 4);
-- Hovering tints the row with a rose wash that fades out to the right. The fade is a Transparency
new("UIGradient", {
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0),
NumberSequenceKeypoint.new(0.55, .82),
NumberSequenceKeypoint.new(1, 1),
}), Rotation = 0,
}, r);
if not first then
new("Frame", {
BackgroundColor3 = C.line, BackgroundTransparency = .42, BorderSizePixel = 0,
Position = UDim2.fromOffset(7, 0), Size = UDim2.new(1, -14, 0, 1),
}, r); end
-- Hovering tints the row with 'act'. Nothing suppresses it any more: the toggle used to hold a
-- fill of its own while on and needed a guard so the leave handler would not wipe it, but the ON
-- state is now carried by the label and the rail alone, so every row hovers the same way.
r.MouseEnter:Connect(function()
r.BackgroundColor3 = C.act; r.BackgroundTransparency = .89; end);
r.MouseLeave:Connect(function()
r.BackgroundTransparency = 1; end);
local lbl;
if name then
lbl = txt({
Text = tostring(name), TextSize = 12,
Size = topname and UDim2.new(1, -(nameoff or 74), 0, 16) or UDim2.new(1, -(nameoff or 74), 1, 0),
Position = topname and UDim2.fromOffset(10, desc and 5 or 8) or UDim2.fromOffset(10, 0),
TextYAlignment = topname and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
}, r);
-- 10px, in 'dim', truncated. A description that wraps would push the row height around and make
-- two neighbouring rows different sizes, so it is one line or it is cut.
if desc then
txt({
Text = tostring(desc), TextSize = 10, TextColor3 = C.dim,
Size = UDim2.new(1, -(nameoff or 74), 0, 13), Position = UDim2.fromOffset(10, 21),
TextYAlignment = Enum.TextYAlignment.Top, TextTruncate = Enum.TextTruncate.AtEnd,
}, r);
end
end
return r, lbl; end;
local function mkopt(o, kind, idx, frame)
local opt = {
t = kind, nm = o.Name, f = o.Flag, flag = o.Flag,
cb = o.Callback, on = false, bind = { v = nil },
}; opt.i = frame or idx;
if o.Flag then lib.opts[o.Flag] = opt; end
return opt; end;
local gmethods = {}; function gmethods:Toggle(o)
o = o or {}; local grp = self;
local idx = o.Flag or nid("__tog");
local r, rlbl = row(grp, 32, o.Name, 52, nil, rdesc(o));
-- The 2px rail is what marks a row as live. It is built once and only its width is animated - the
-- same idiom the rail tabs use - so flipping a switch costs no Instance churn.
local rail = new("Frame", {
BackgroundColor3 = C.acc, AnchorPoint = Vector2.new(0, .5),
Position = UDim2.new(0, 0, .5, 0), Size = UDim2.new(0, 0, 0, 20), BorderSizePixel = 0,
}, r); corner(rail, 1); grad(rail, C.acc, C.act);
local sw = new("Frame", {
BackgroundColor3 = C.inset, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -9, .5, 0), Size = UDim2.new(0, 30, 0, 16), BorderSizePixel = 0,
}, r); corner(sw, 8);
-- The chip outline sat at .5, which all but vanished once the row stopped drawing its own border.
local swst = stroke(sw, C.line, 0.25); local knob = new("Frame", {
BackgroundColor3 = C.dim, AnchorPoint = Vector2.new(0, .5),
Position = UDim2.new(0, 2, .5, 0), Size = UDim2.new(0, 12, 0, 12), BorderSizePixel = 0,
}, sw); corner(knob, 6);
local opt = mkopt(o, "toggle", idx, r);
-- Sliding the knob is the whole point of a switch, so the travel is tweened with the hub's own
local ison; local function paint(v, instant)
local same = ison == v; ison = v;
local kpos = v and UDim2.new(1, -14, .5, 0) or UDim2.new(0, 2, .5, 0);
local swc = v and C.acc or C.inset; local knc = v and C.black or C.dim;
local stc = v and C.acc or C.line; local stt = v and .62 or .25; local sth = v and 2 or 1;
local rs = UDim2.new(0, v and 2 or 0, 0, 20); local lc = C.txt;
if instant or same then
knob.Position = kpos; sw.BackgroundColor3 = swc; knob.BackgroundColor3 = knc;
swst.Color = stc; swst.Transparency = stt; swst.Thickness = sth; rail.Size = rs;
if rlbl then rlbl.TextColor3 = lc; end
else
anim(knob, .16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Position = kpos, BackgroundColor3 = knc });
anim(sw, .16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { BackgroundColor3 = swc });
anim(swst, .16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Color = stc, Transparency = stt, Thickness = sth });
anim(rail, .16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Size = rs });
if rlbl then anim(rlbl, .16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { TextColor3 = lc }); end
end
-- Font is the one thing that cannot be tweened - an Enum has no in-between value - so it snaps
-- in both paths, which is also what makes the label jump to bold the moment the switch is on.
if rlbl then rlbl.Font = v and Enum.Font.GothamBold or Enum.Font.Gotham; end
end;
function opt:Set(v, silent, instant)
v = v == true; if opt.flag then lib.flags[opt.flag] = v end
paint(v, instant); if not silent then fire(opt.cb, v) end
end; function opt:Get() return opt.flag and lib.flags[opt.flag] == true end;
function opt:Des(v) opt:Set(v == true or v == "true", true, true); return true end;
function opt:Keybind(ko) return gmethods.Keybind(grp, ko or {}, opt) end; function opt:Colorpicker(co) return gmethods.Colorpicker(grp, co or {}) end;
local btn = new("TextButton", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = "",
}, r); ut.add(btn.MouseButton1Click:Connect(function()
opt:Set(not (opt.flag and lib.flags[opt.flag] == true)); end));
if opt.flag then
if lib.flags[opt.flag] == nil then lib.flags[opt.flag] = o.Default == true; end
paint(lib.flags[opt.flag] == true, true); else
paint(false, true); end
if grp.tab then grp.tab.entries[#grp.tab.entries + 1] = opt; end
return opt; end;
function gmethods:Slider(o)
o = o or {}; local grp = self;
local mn = tonumber(o.Min) or 0; local mx = tonumber(o.Max) or 100;
if mx <= mn then mx = mn + 1 end
local step = tonumber(o.Step) or 0; local rnd = tonumber(o.Round) or 0;
local suffix = tostring(o.Suffix or ""); local idx = o.Flag or nid("__sld");
-- One line per slider: name left, track middle, value right. The old build gave the track its own
local r = row(grp, 32, nil, nil, nil, rdesc(o));
-- With a description the row is 44 tall, so the track drops to y=37 to sit under the second line
-- instead of straight through it. Without one nothing moves: the track stays on the centre line.
local dsc = rdesc(o); local ty = dsc and 37 or 16;
-- Ten slider nam trong cot 94px (x=10..104, mep trai thanh truot). Ten dai hon cot do bi cat thanh
-- "CI Cooldown..." trong khi ca hang con thua cho - dung cai nguoi dung doc la "loi layout". Thay vi
-- doan mot con so rong hon (se de len thanh truot), do chu THAT roi day thanh truot sang phai vua du
-- (xem fit() ben duoi). Cach nay dung cho MOI ten, khong chi hai cai dang bi cat.
local nm = txt({
Text = tostring(o.Name or ""), TextSize = 12, Position = UDim2.fromOffset(10, dsc and 5 or 0),
Size = dsc and UDim2.new(1, -20, 0, 16) or UDim2.new(0, 94, 1, 0),
TextYAlignment = dsc and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
}, r);
if dsc then
txt({
Text = tostring(dsc), TextSize = 10, TextColor3 = C.dim,
Size = UDim2.new(1, -20, 0, 13), Position = UDim2.fromOffset(10, 21),
TextYAlignment = Enum.TextYAlignment.Top, TextTruncate = Enum.TextTruncate.AtEnd,
}, r);
end
local vl = txt({
Text = "", TextSize = 11, TextColor3 = C.txt, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -9, 0, ty), Size = UDim2.new(0, 62, 0, 16),
TextXAlignment = Enum.TextXAlignment.Right,
}, r); local bar = new("Frame", {
BackgroundColor3 = C.inset, AnchorPoint = Vector2.new(0, .5),
Position = UDim2.new(0, 104, 0, ty), Size = UDim2.new(1, -184, 0, 6),
BorderSizePixel = 0,
}, r); corner(bar, 3);
local fill = new("Frame", { BackgroundColor3 = C.act, Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, bar);
corner(fill, 3); local grab = new("Frame", {
BackgroundColor3 = C.txt, AnchorPoint = Vector2.new(.5, .5),
Position = UDim2.new(0, 0, .5, 0), Size = UDim2.new(0, 12, 0, 12), BorderSizePixel = 0,
}, bar); corner(grab, 6);
local hit = new("TextButton", {
BackgroundTransparency = 1, Text = "", AnchorPoint = Vector2.new(0, .5),
Position = UDim2.new(0, 104, 0, ty), Size = UDim2.new(1, -184, 0, 26),
BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 2,
}, r); local opt = mkopt(o, "slider", idx, r);
-- Do chu that mot lan (TextService) roi day mep trai thanh truot sang phai vua du cho ten. Thanh
-- truot giu toi thieu TRACKMIN px; het cho nua thi ten quay lai bi cat, vi khong con cach nao khac.
-- Chi chay khi be ngang cua hang doi (keo panel / doi do phan giai), khong chay moi frame.
if not dsc then
local TRACKMIN = 80;
local function fit()
local aw = r.AbsoluteSize.X; if aw <= 0 then return; end
local need = txtneed(nm.Text, 12); local tx = 104;
if need > 0 then tx = math.clamp(need + 14, 104, math.max(104, aw - 80 - TRACKMIN)); end
nm.Size = UDim2.new(0, tx - 10, 1, 0);
bar.Position = UDim2.new(0, tx, 0, ty); bar.Size = UDim2.new(1, -(tx + 80), 0, 6);
hit.Position = UDim2.new(0, tx, 0, ty); hit.Size = UDim2.new(1, -(tx + 80), 0, 26); end
ut.add(r:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)); fit(); end
-- o.Format is for the few sliders whose number is not the thing worth showing: the window size is
-- stored as a percentage so it survives a resolution change, but a percentage says nothing about
-- the window, so that slider prints the pixel pair the percentage resolves to instead.
local function fmt(v)
if o.Format then return tostring(o.Format(v)) end;
return string.format("%." .. rnd .. "f", v) .. suffix; end;
local function setv(v, silent)
v = math.clamp(tonumber(v) or mn, mn, mx); if step > 0 then
v = mn + math.floor((v - mn) / step + .5) * step; v = math.clamp(v, mn, mx);
end
if rnd > 0 then
local m = 10 ^ rnd; v = math.floor(v * m + .5) / m;
end
if opt.flag then lib.flags[opt.flag] = v end
local a = (mx - mn) > 0 and ((v - mn) / (mx - mn)) or 0; fill.Size = UDim2.new(a, 0, 1, 0);
grab.Position = UDim2.new(a, 0, .5, 0); vl.Text = fmt(v);
if not silent then fire(opt.cb, v) end
end; function opt:Set(v, silent) setv(v, silent) end;
function opt:Get() return opt.flag and tonumber(lib.flags[opt.flag]) or mn end; function opt:Des(v) setv(v, true);
return true end; ut.add(hit.InputBegan:Connect(function(io)
begin_drag(io, function(p)
local w = bar.AbsoluteSize.X; if w <= 0 then return;
end
setv(mn + math.clamp((p.X - bar.AbsolutePosition.X) / w, 0, 1) * (mx - mn)); end);
end)); local def = tonumber(o.Default) or mn;
if opt.flag then
if lib.flags[opt.flag] == nil then lib.flags[opt.flag] = def; end
setv(lib.flags[opt.flag], true); else
setv(def, true); end
if grp.tab then grp.tab.entries[#grp.tab.entries + 1] = opt; end
return opt; end;
local function asmap(v)
local m = {}; if type(v) ~= "table" then return m;
end
if v[1] ~= nil then
for i = 1, #v do if v[i] ~= nil then m[v[i]] = true; end end
else
for k, x in next, v do if x then m[k] = true; end end
end
return m; end;
function gmethods:Dropdown(o)
o = o or {}; local grp = self;
local multi = o.Multi == true; local vals = {};
if type(o.Values) == "table" then
for i = 1, #o.Values do vals[i] = o.Values[i]; end
end
local idx = o.Flag or nid("__dd"); local r = row(grp, 32, o.Name, 146, nil, rdesc(o));
local b = new("TextButton", {
BackgroundColor3 = C.elem, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -9, .5, 0), Size = UDim2.new(0, 128, 0, 20),
BorderSizePixel = 0, Text = "",
}, r); corner(b, 6); grad(b, C.inset, C.bg);
stroke(b, C.line, 0.4); pad(b, 0, 8);
-- Text must be cleared, not merely unused. An Instance.new("TextButton") starts life with the
local bl = txt({
Text = "", TextSize = 11, TextColor3 = C.txt, TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, -22, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd,
}, b);
txt({
Text = "v", TextSize = 11, TextColor3 = C.dim, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -7, .5, 0), Size = UDim2.new(0, 10, 1, 0),
TextXAlignment = Enum.TextXAlignment.Right,
}, b); local pop = new("Frame", {
BackgroundColor3 = C.panel, Size = UDim2.new(0, 172, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y, Visible = false, BorderSizePixel = 0, ZIndex = 61,
}, sg); corner(pop, 6);
stroke(pop, C.line, 0.3); pad(pop, 5);
vlist(pop, 2); local search;
if o.Search then
search = new("TextBox", {
BackgroundColor3 = C.inset, Size = UDim2.new(1, 0, 0, 22), Text = "",
PlaceholderText = "search", Font = Enum.Font.Gotham, TextSize = 11,
TextColor3 = C.txt, PlaceholderColor3 = C.dim, ClearTextOnFocus = false,
BorderSizePixel = 0,
}, pop); corner(search, 4);
stroke(search, C.line, 0.5); end
local list = new("ScrollingFrame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
ScrollBarImageColor3 = C.line, BorderSizePixel = 0,
}, pop); vlist(list, 2);
local opt = mkopt(o, "dropdown", idx, r); opt.multi = multi;
opt.vals = vals; local function cur()
if multi then
if opt.flag then
local v = lib.flags[opt.flag]; return type(v) == "table" and v or {};
end
return {}; end
return opt.flag and lib.flags[opt.flag] or nil; end;
local function label()
if multi then
local t, n = cur(), 0; local out = {};
for k, x in next, t do if x then n += 1; out[n] = tostring(k);
end end
table.sort(out); bl.Text = n == 0 and (o.Holder or "none") or table.concat(out, ", ");
else
local v = cur(); bl.Text = (v == nil or v == "") and (o.Holder or "select") or tostring(v);
end
end; local function rebuild()
for _, ch in ipairs(list:GetChildren()) do
if ch:IsA("TextButton") then ch:Destroy(); end
end
local f = search and search.Text:lower() or ""; local n = 0;
local cm = multi and cur() or nil; for _, v in ipairs(vals) do
if f == "" or tostring(v):lower():find(f, 1, true) then
n += 1; local sel = multi and (cm[v] == true) or (cur() == v);
local ob = new("TextButton", {
BackgroundColor3 = sel and C.act or C.inset,
Size = UDim2.new(1, 0, 0, 20), Text = "  " .. tostring(v),
Font = Enum.Font.Gotham, TextSize = 11,
TextColor3 = sel and C.black or C.txt,
TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
}, list); corner(ob, 3);
ut.add(ob.MouseButton1Click:Connect(function()
if multi then
local m = asmap(cur()); m[v] = (not m[v]) or nil;
opt:Set(m); rebuild();
else
opt:Set(v); closepop();
end
end)); end
end
list.Size = UDim2.new(1, 0, 0, math.clamp(n * 22, 22, tonumber(o.MaxH) or 180)); end;
function opt:Set(v, silent)
if multi then
local m = asmap(v); if opt.flag then lib.flags[opt.flag] = m end
label(); if not silent then fire(opt.cb, (function()
local out, i = {}, 0; for k, x in next, m do if x then i += 1;
out[i] = k; end end
return out; end)()) end
else
local s = v; if s ~= nil and type(s) ~= "string" then s = tostring(s);
end
if opt.flag then lib.flags[opt.flag] = s end
label(); if not silent then fire(opt.cb, s) end
end
end; function opt:Get()
if multi then
local out, i = {}, 0; for k, x in next, cur() do if x then i += 1;
out[i] = k; end end
return out; end
return cur(); end;
function opt:Des(v)
if multi then opt:Set(type(v) == "table" and v or {}, true); else opt:Set(type(v) == "string" and v or tostring(v or ""), true);
end
return true; end;
function opt:SetValues(nv, keep)
local l = {}; if type(nv) == "table" then
for i = 1, #nv do l[i] = nv[i]; end
end
vals = l; opt.vals = l;
if not keep then
if multi then
if opt.flag then lib.flags[opt.flag] = {} end
elseif o.Default ~= nil and opt.flag then
lib.flags[opt.flag] = o.Default; end
end
label(); rebuild();
end; ut.add(b.MouseButton1Click:Connect(function()
if pop.Visible then return closepop(); end
closepop(); local a = b.AbsolutePosition;
local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720); rebuild();
pop.Position = UDim2.fromOffset(a.X, a.Y + b.AbsoluteSize.Y + 3); showpop(pop);
local h = pop.AbsoluteSize.Y; if a.Y + b.AbsoluteSize.Y + 3 + h > vp.Y - 8 then
pop.Position = UDim2.fromOffset(a.X, math.max(a.Y - h - 3, 6)); end
end)); if search then
ut.add(search:GetPropertyChangedSignal("Text"):Connect(rebuild)); end
if opt.flag then
if lib.flags[opt.flag] == nil then
if multi then lib.flags[opt.flag] = asmap(o.Default); else lib.flags[opt.flag] = o.Default ~= nil and o.Default or "None";
end
end
end
label(); rebuild();
if grp.tab then grp.tab.entries[#grp.tab.entries + 1] = opt; end
return opt; end;
function gmethods:Button(o)
o = o or {}; local b = new("TextButton", {
BackgroundColor3 = C.elem, BackgroundTransparency = 0,
Size = UDim2.new(1, 0, 0, 32), BorderSizePixel = 0, LayoutOrder = nxt(self), Text = "",
}, self.c); corner(b, 6);
-- The caption is a child label for the same reason the fields use one: a UIGradient paints its
-- parent's own text as well as its background, so a button that draws its caption on a gradient
-- surface comes out with the text at the fill's brightness - effectively black.
txt({
Text = tostring(o.Name or "Button"), Font = Enum.Font.GothamMedium, TextSize = 12,
TextColor3 = C.txt, TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.fromScale(1, 1), TextTruncate = Enum.TextTruncate.AtEnd,
}, b);
-- The button used to be a flat 'panel2' rectangle. It is a two-stop gradient now, so it falls off
local bg = grad(b, C.panel2, C.panel);
stroke(b, C.line, .3); ut.add(b.MouseEnter:Connect(function()
bg.Color = cseq(C.raise1, C.raise2); end));
ut.add(b.MouseLeave:Connect(function()
bg.Color = cseq(C.panel2, C.panel); end));
ut.add(b.MouseButton1Click:Connect(function() fire(o.Callback);
end));
-- Buttons are one-shot actions rather than settings, so they stay out of tab.entries (which the config
-- layer walks) and are indexed separately for the search bar instead.
if self.tab and self.tab.acts then
self.tab.acts[#self.tab.acts + 1] = { nm = tostring(o.Name or "Button"), t = "button", i = b }; end
return nil;
end;
-- A ROW of buttons instead of a stack. Four one-word actions stacked full width read as four
function gmethods:Buttons(list)
list = list or {}; local n = #list; if n == 0 then return end
local gap = 7; local br = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), BorderSizePixel = 0, LayoutOrder = nxt(self),
}, self.c); pad(br, 4, 7);
for i = 1, n do
local o = list[i] or {};
-- Offset and width come from the index rather than a UIListLayout: a list layout cannot hand out
-- equal fractions AND a gap, and every button in this row is deliberately the same width. The
-- (i-1)*gap/n term is the share of the gaps to the left of this button.
local b = new("TextButton", {
BackgroundColor3 = C.elem, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
Position = UDim2.new((i - 1) / n, (i - 1) * gap / n, 0, 0),
Size = UDim2.new(1 / n, -(n - 1) * gap / n, 1, 0),
}, br); corner(b, 6);
if o.Primary then
-- The accent surface is FLAT, not a gradient. A gradient is what makes the secondary buttons
-- look recessed, and the primary is the one surface in the card that has to come forward.
b.BackgroundColor3 = C.act; stroke(b, C.act, .2);
ut.add(b.MouseEnter:Connect(function() b.BackgroundColor3 = lift(C.act, .12); end));
ut.add(b.MouseLeave:Connect(function() b.BackgroundColor3 = C.act; end));
else
local bg = grad(b, C.panel2, C.panel); stroke(b, C.line, .3);
ut.add(b.MouseEnter:Connect(function() bg.Color = cseq(C.raise1, C.raise2); end));
ut.add(b.MouseLeave:Connect(function() bg.Color = cseq(C.panel2, C.panel); end));
end
-- Caption is a child label for the same reason as gmethods:Button: a UIGradient paints its
-- parent's own text too, so a caption owned by the gradient surface comes out at fill brightness.
txt({
Text = tostring(o.Name or "Button"),
Font = o.Primary and Enum.Font.GothamBold or Enum.Font.GothamMedium,
TextSize = 12, TextColor3 = o.Primary and C.elem or C.txt,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.fromScale(1, 1), TextTruncate = Enum.TextTruncate.AtEnd,
}, b);
ut.add(b.MouseButton1Click:Connect(function() fire(o.Callback);
end));
if self.tab and self.tab.acts then
self.tab.acts[#self.tab.acts + 1] = { nm = tostring(o.Name or "Button"), t = "button", i = b }; end
end
end; -- Keybind capture hint. One panel for the whole hub, built on first use, shown under whichever
-- keybind is waiting for a key. It is parented to the ScreenGui, not to the row, because the row
local kbhint, kbhbtn = nil, nil;
local function kbhide()
kbhbtn = nil;
if kbhint then kbhint.Visible = false; end;
end;
local function kbshow(btn)
if not btn then kbhide(); return; end;
if not kbhint then
kbhint = new("Frame", {
BackgroundColor3 = C.panel2, Size = UDim2.new(0, 0, 0, 0), Visible = false,
AutomaticSize = Enum.AutomaticSize.XY, BorderSizePixel = 0, ZIndex = 90,
AnchorPoint = Vector2.new(1, 0),
}, sg); corner(kbhint, 4); stroke(kbhint, C.line, 0.4);
-- Padding lives on the FRAME, not as an offset on the label. The frame sizes itself to its child,
pad(kbhint, 4, 10);
-- One action per line. Side by side the two hints made a pill twice as wide as the field it points
txt({
Text = "Backspace to clear\nRight click to cancel", TextSize = 11, TextColor3 = C.dim,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(0, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.XY,
}, kbhint); end
-- Right-aligned to the field and just under it, so the pill grows leftwards and cannot run off the
-- right edge of the window. AbsolutePosition is in screen space, and sg ignores the GUI inset, so
-- the two agree without any conversion.
kbhbtn = btn;
kbhint.Position = UDim2.fromOffset(
btn.AbsolutePosition.X + btn.AbsoluteSize.X,
btn.AbsolutePosition.Y + btn.AbsoluteSize.Y + 4);
kbhint.Visible = true; end;
function gmethods:Keybind(o, owner)
o = o or {}; local grp = self;
local name = tostring(o.Name or (owner and "Keybind") or "Keybind"); local flag = o.Flag;
local idx = flag or nid("__kb"); local r = row(grp, 32, name, 96);
local b = new("TextButton", {
BackgroundColor3 = C.elem, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -9, .5, 0), Size = UDim2.new(0, 78, 0, 20),
BorderSizePixel = 0, Text = "",
}, r); corner(b, 6); grad(b, C.inset, C.bg);
-- The key name is a CHILD label. A UIGradient multiplies with everything the object it sits on
-- draws, text included, so a caption owned by the gradient button is rendered at the fill's own
-- brightness and the field looks empty. A gradient never reaches a child, so the name survives.
local bl = txt({
Text = "None", TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.fromScale(1, 1), TextTruncate = Enum.TextTruncate.AtEnd,
}, b);
stroke(b, C.line, 0.4); local opt = mkopt(o, "keybind", idx, r);
opt.mode = o.Mode or "Toggle"; opt.owner = owner;
opt.gate = o.Gate; local function read()
return flag and lib.flags[flag] or opt.bind.v; end;
local function write(v)
if flag then lib.flags[flag] = v else opt.bind.v = v end
end; local function label()
local v = read(); bl.Text = typeof(v) == "EnumItem" and v.Name or (type(v) == "string" and v ~= "" and v or "None");
if bl.Text == "None" then bl.TextColor3 = C.dim else bl.TextColor3 = C.txt end
end; function opt:Set(v, silent)
write(v); label();
if not silent then fire(opt.cb, v) end
end; function opt:Get() return read() end;
function opt:Des(v)
if typeof(v) == "EnumItem" then opt:Set(v, true); elseif type(v) == "string" then opt:Set(str2enum(v) or v, true);
elseif type(v) == "table" then
if type(v.m) == "string" then opt.mode = v.m end
if type(v.k) == "string" then opt:Set(str2enum(v.k) or v.k, true) end
end
return true; end;
ut.add(b.MouseButton1Click:Connect(function()
capture = opt; bl.Text = "...";
bl.TextColor3 = C.act; kbshow(b); end));
-- cancel() puts the field back to whatever it was bound to. A right click or Escape is "forget I
-- asked", so the key must survive it - Backspace still writes nil and stays the way to clear a bind.
opt.relabel = label;
function opt:cancel()
if type(opt.relabel) == "function" then opt.relabel(); end
end;
lib.kbs[#lib.kbs + 1] = opt; if flag then
if lib.flags[flag] == nil and typeof(o.Default) == "EnumItem" then
lib.flags[flag] = o.Default; end
elseif typeof(o.Default) == "EnumItem" then
opt.bind.v = o.Default; end
label(); if grp.tab then grp.tab.entries[#grp.tab.entries + 1] = opt;
end
return opt; end;
function gmethods:Colorpicker(o)
o = o or {}; local grp = self;
local def = typeof(o.Default) == "Color3" and o.Default or Color3.new(1, 1, 1); local idx = o.Flag or nid("__cp");
local function hexof(c) return ("#%02X%02X%02X"):format(math.floor(c.R * 255 + .5), math.floor(c.G * 255 + .5), math.floor(c.B * 255 + .5));
end
-- The row shows the colour twice: its hex code as plain text, then the swatch itself. The old
-- row was a bare swatch, so there was no way to read or compare a colour without opening it.
local r = row(grp, 32, o.Name, 118); local hexlbl = txt({
Text = hexof(def), TextSize = 11, TextColor3 = C.txt,
TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -57, .5, 0), Size = UDim2.new(0, 58, 0, 16),
}, r); local sw = new("TextButton", {
BackgroundColor3 = def, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -9, .5, 0), Size = UDim2.new(0, 40, 0, 16),
Text = "", BorderSizePixel = 0,
}, r); corner(sw, 6);
stroke(sw, C.line, 0.4); local pop = new("Frame", {
BackgroundColor3 = C.panel, Size = UDim2.new(0, 230, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y, Visible = false, BorderSizePixel = 0, ZIndex = 61,
}, sg); corner(pop, 6);
stroke(pop, C.line, 0.3); pad(pop, 10);
vlist(pop, 7); local apply;
local comps = { def.R, def.G, def.B }; local hh0, ss0, vv0 = Color3.toHSV(def); local H, S, V = hh0, ss0, vv0;
-- H / S / V is what the square and the hue strip actually edit, but apply() builds the colour from
local function sync() local c = Color3.fromHSV(H, S, V); comps[1], comps[2], comps[3] = c.R, c.G, c.B; end;
txt({
Text = tostring(o.Name or "Colour"), TextSize = 11, TextColor3 = C.dim,
Size = UDim2.new(1, 0, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd,
}, pop);
-- Saturation / value square. The hub ships no image assets, so the square is built from two
local sv = new("Frame", {
BackgroundColor3 = Color3.fromHSV(H, 1, 1), Size = UDim2.new(1, 0, 0, 110), BorderSizePixel = 0, ZIndex = 62,
}, pop); corner(sv, 4);
local svgrad = new("UIGradient", {
Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromHSV(H, 1, 1)), Rotation = 0,
}, sv); local svdark = new("Frame", {
BackgroundColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(1, 0, 1, 0),
BorderSizePixel = 0, ZIndex = 2,
}, sv); corner(svdark, 4);
new("UIGradient", {
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }),
Rotation = 90,
}, svdark); local svk = new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(12, 12),
BackgroundColor3 = def, BorderSizePixel = 0, ZIndex = 3,
}, sv); corner(svk, 6);
stroke(svk, Color3.fromRGB(255, 255, 255), 0, 2);
local svhit = new("TextButton", {
BackgroundTransparency = 1, Text = "", Size = UDim2.new(1, 0, 1, 0),
BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 4,
}, sv); stroke(svhit, C.line, 0.5); ut.add(svhit.InputBegan:Connect(function(io)
local t = io.UserInputType; if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return;
end
begin_drag(io, function(p)
local w, h = sv.AbsoluteSize.X, sv.AbsoluteSize.Y; if w <= 0 or h <= 0 then return;
end
S = math.clamp((p.X - sv.AbsolutePosition.X) / w, 0, 1); V = 1 - math.clamp((p.Y - sv.AbsolutePosition.Y) / h, 0, 1); sync(); apply();
end); end));
-- Hue strip: a single UIGradient with a 7 stop rainbow, so it is a real gradient instead of the
-- old row of 24 separate dots.
local huebar = new("Frame", {
BackgroundColor3 = Color3.fromRGB(255, 255, 255), Size = UDim2.new(1, 0, 0, 12), BorderSizePixel = 0, ZIndex = 62,
}, pop); corner(huebar, 4);
stroke(huebar, C.line, 0.5); new("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
ColorSequenceKeypoint.new(.167, Color3.fromRGB(255, 255, 0)),
ColorSequenceKeypoint.new(.333, Color3.fromRGB(0, 255, 0)),
ColorSequenceKeypoint.new(.5, Color3.fromRGB(0, 255, 255)),
ColorSequenceKeypoint.new(.667, Color3.fromRGB(0, 0, 255)),
ColorSequenceKeypoint.new(.833, Color3.fromRGB(255, 0, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
}), Rotation = 0,
}, huebar); local huek = new("Frame", {
AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(14, 16),
BackgroundColor3 = def, BorderSizePixel = 0, ZIndex = 2,
}, huebar); corner(huek, 7);
stroke(huek, Color3.fromRGB(255, 255, 255), 0, 2);
local huehit = new("TextButton", {
BackgroundTransparency = 1, Text = "", Size = UDim2.new(1, 0, 1, 0),
BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 3,
}, huebar); ut.add(huehit.InputBegan:Connect(function(io)
local t = io.UserInputType; if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return;
end
begin_drag(io, function(p)
local w = huebar.AbsoluteSize.X; if w <= 0 then return;
end
H = math.clamp((p.X - huebar.AbsolutePosition.X) / w, 0, 1); sync(); apply();
end); end));
-- Preview + hex entry. A typing flag replaces TextBox:IsFocused() so apply() never overwrites the
-- text while it is being edited.
local hexrow = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24),
}, pop); local prev = new("Frame", {
BackgroundColor3 = def, Size = UDim2.new(0, 40, 1, 0), BorderSizePixel = 0,
}, hexrow); corner(prev, 4);
stroke(prev, C.line, 0.5); local hx = new("TextBox", {
BackgroundColor3 = C.inset, Position = UDim2.new(0, 46, 0, 0),
Size = UDim2.new(1, -46, 1, 0), Font = Enum.Font.Gotham, TextSize = 11,
TextColor3 = C.txt, Text = hexof(def), PlaceholderText = "#RRGGBB",
PlaceholderColor3 = C.dim, ClearTextOnFocus = false, BorderSizePixel = 0,
TextXAlignment = Enum.TextXAlignment.Center,
}, hexrow); corner(hx, 4);
stroke(hx, C.line, 0.6); local hxediting = false;
ut.add(hx.Focused:Connect(function() hxediting = true; end));
ut.add(hx.FocusLost:Connect(function()
hxediting = false; local s = string.gsub(hx.Text, "[^%x]", "");
local n = #s == 6 and tonumber(s, 16) or nil;
if n then
comps[1] = math.floor(n / 65536) % 256 / 255; comps[2] = math.floor(n / 256) % 256 / 255; comps[3] = n % 256 / 255;
local hh, ss, vv = Color3.toHSV(Color3.new(comps[1], comps[2], comps[3])); if ss > 0 then H = hh;
end
S, V = ss, vv; apply(); return; end
hx.Text = hexof(sw.BackgroundColor3); end));
-- Quick swatches.
local presrow = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18),
}, pop); new("UIListLayout", {
Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder,
FillDirection = Enum.FillDirection.Horizontal,
}, presrow);
local PRES = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(10, 10, 12), C.act,
Color3.fromRGB(233, 86, 86), Color3.fromRGB(88, 208, 138), Color3.fromRGB(78, 168, 222), Color3.fromRGB(238, 190, 96) };
for i, pc in ipairs(PRES) do
local pb = new("TextButton", {
BackgroundColor3 = pc, Size = UDim2.fromOffset(22, 18), Text = "",
BorderSizePixel = 0, LayoutOrder = i,
}, presrow); corner(pb, 4);
stroke(pb, C.line, 0.5); ut.add(pb.MouseButton1Click:Connect(function()
comps[1], comps[2], comps[3] = pc.R, pc.G, pc.B;
local hh, ss, vv = Color3.toHSV(pc); if ss > 0 then H = hh;
end
S, V = ss, vv; apply(); end));
end
local opt = mkopt(o, "colorpicker", idx, r); local lastH = -1;
local function paintHue()
if lastH == H then return; end
lastH = H; local pure = Color3.fromHSV(H, 1, 1);
sv.BackgroundColor3 = pure; svgrad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), pure);
huek.BackgroundColor3 = pure; huek.Position = UDim2.new(H, 0, .5, 0); end;
apply = function(silent)
local c = Color3.new(comps[1], comps[2], comps[3]); sw.BackgroundColor3 = c;
if opt.flag then lib.flags[opt.flag] = c end
paintHue(); svk.Position = UDim2.new(S, 0, 1 - V, 0); svk.BackgroundColor3 = c;
prev.BackgroundColor3 = c; hexlbl.Text = hexof(c); if not hxediting then hx.Text = hexof(c);
end
if not silent then fire(opt.cb, c) end
end;
function opt:Get() return sw.BackgroundColor3 end; function opt:Set(v, silent)
if typeof(v) == "Color3" then
comps[1], comps[2], comps[3] = v.R, v.G, v.B;
local hh, ss, vv = Color3.toHSV(v); if ss > 0 then H = hh;
end
S, V = ss, vv; end
apply(silent); end;
function opt:Des(v)
if typeof(v) == "Color3" then
opt:Set(v); elseif type(v) == "table" and typeof(v.c) == "Color3" then
if opt.flag then lib.flags[opt.flag] = v.c end
comps[1], comps[2], comps[3] = v.c.R, v.c.G, v.c.B;
local hh, ss, vv = Color3.toHSV(v.c); if ss > 0 then H = hh;
end
S, V = ss, vv; apply();
elseif type(v) == "table" then
opt:Set(v); end
return true; end;
ut.add(sw.MouseButton1Click:Connect(function()
if pop.Visible then return closepop(); end
closepop(); local a = sw.AbsolutePosition;
local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720); local h = pop.AbsoluteSize.Y;
pop.Position = UDim2.fromOffset(math.max(a.X - 190, 6), a.Y + 26);
if a.Y + 26 + h > vp.Y - 8 then
pop.Position = UDim2.fromOffset(math.max(a.X - 190, 6), math.max(a.Y - h - 6, 6)); end
showpop(pop); end));
if opt.flag then
if typeof(lib.flags[opt.flag]) ~= "Color3" then lib.flags[opt.flag] = def end
local v = lib.flags[opt.flag]; comps[1], comps[2], comps[3] = v.R, v.G, v.B;
local hh, ss, vv = Color3.toHSV(v); if ss > 0 then H = hh;
end
S, V = ss, vv;
end
apply(true); if grp.tab then grp.tab.entries[#grp.tab.entries + 1] = opt;
end
return opt; end;
function gmethods:Input(o)
o = o or {}; local grp = self;
local idx = o.Flag or nid("__in"); local r = row(grp, 32, o.Name, 146);
-- Roblox only applies a UIGradient to frames, text and image objects - a TextBox is not on that
-- list - so the field's surface gradient is painted on a plain Frame behind it and the TextBox is
-- left fully transparent on top.
local ibg = new("Frame", {
BackgroundColor3 = C.elem, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -9, .5, 0), Size = UDim2.new(0, 128, 0, 20), BorderSizePixel = 0,
}, r); corner(ibg, 6); grad(ibg, C.inset, C.bg);
stroke(ibg, C.line, 0.4);
local tb = new("TextBox", {
BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -9, .5, 0), Size = UDim2.new(0, 128, 0, 20),
Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.txt, Text = "",
PlaceholderText = tostring(o.Holder or ""), PlaceholderColor3 = C.dim,
ClearTextOnFocus = false, BorderSizePixel = 0,
TextXAlignment = o.Center == false and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
}, r); local opt = mkopt(o, "input", idx, r);
function opt:Get() return tb.Text end; function opt:Set(v, silent)
tb.Text = tostring(v or ""); if opt.flag then lib.flags[opt.flag] = tb.Text end
if not silent then fire(opt.cb, tb.Text) end
end; function opt:Des(v) opt:Set(v, true);
return true end; ut.add(tb.FocusLost:Connect(function()
if opt.flag then lib.flags[opt.flag] = tb.Text end
fire(opt.cb, tb.Text); end));
-- Live = true writes the flag on every keystroke instead of waiting for Enter or a click outside.
if o.Live then ut.add(tb:GetPropertyChangedSignal("Text"):Connect(function()
if opt.flag then lib.flags[opt.flag] = tb.Text end;
end)); end;
if opt.flag then
if lib.flags[opt.flag] == nil then lib.flags[opt.flag] = tostring(o.Default or "") end
tb.Text = tostring(lib.flags[opt.flag] or ""); end
if grp.tab then grp.tab.entries[#grp.tab.entries + 1] = opt; end
return opt; end;
-- Theme cards and accent chips. Settings used to expose both as dropdowns, which is the one
function gmethods:ThemeCards(o)
o = o or {}; local grp = self; local vals = o.Values or {};
local wrap = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nxt(grp),
}, grp.c); pad(wrap, 6, 7);
local h = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0,
}, wrap); new("UIGridLayout", {
-- A grid, not a list: a horizontal UIListLayout does not wrap, so the fourth theme was pushed off
-- the right edge of the card with nothing to scroll it back. Three per row, and the wrapper's
-- AutomaticSize grows the second row on its own.
CellSize = UDim2.new(1 / 3, -4, 0, 44), CellPadding = UDim2.new(0, 6, 0, 6),
FillDirection = Enum.FillDirection.Horizontal, FillDirectionMaxCells = 3,
SortOrder = Enum.SortOrder.LayoutOrder,
}, h);
local opt = mkopt(o, "themecards", o.Flag or nid("__tc"), wrap);
local cards = {};
-- Writes the selection straight to the instances, with no tween - and that is a rule, not a
local function paint(sel)
for i = 1, #cards do
local c = cards[i]; local on = (c.v == sel);
animstop(c.st); animstop(c.lbl); animstop(c.fill);
c.st.Color = on and C.act or C.line; c.st.Transparency = on and 0 or .4;
c.lbl.TextColor3 = on and C.act or C.dim;
c.fill.BackgroundColor3 = C.act; c.fill.BackgroundTransparency = on and .86 or 1;
c.dot.BackgroundColor3 = C.act;
-- The dot is the selection mark. It pops in rather than switching on, because a 7px square
-- appearing between two frames reads as a repaint; scaling it makes the choice feel made.
c.dot.Visible = on;
end
end;
for i = 1, #vals do
local name = vals[i]; local th = THEMES[name]; local an = ACCENTS[THEME_ACCENT[name] or "Rose"];
if th then
local card = new("Frame", {
BackgroundColor3 = C.panel2, BackgroundTransparency = .25,
Size = UDim2.fromOffset(0, 0), BorderSizePixel = 0,
}, h); corner(card, 5);
local fill = new("Frame", {
BackgroundColor3 = C.act, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
BorderSizePixel = 0,
}, card); corner(fill, 5);
local st = stroke(card, C.line, .4);
-- These three chips are the theme's OWN colours, so a theme switch must never remap them. The
-- __nx prefix is what recolor() skips; without it the Rose swatch would follow the new accent and
-- all three cards would end up showing the same colours.
local ch = new("Frame", {
BackgroundTransparency = 1, Position = UDim2.fromOffset(7, 7),
Size = UDim2.new(1, -14, 0, 9), BorderSizePixel = 0,
}, card); new("UIListLayout", {
FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3),
SortOrder = Enum.SortOrder.LayoutOrder,
}, ch);
local function sw(col)
local s2 = new("Frame", {Name = "__nxsw", BackgroundColor3 = col,
Size = UDim2.fromOffset(15, 9), BorderSizePixel = 0}, ch); corner(s2, 2); end;
sw(an and an[1] or C.act); sw(th.panel); sw(th.txt);
local lbl = txt({
Text = string.upper(THEME_LABEL[name] or name), TextSize = 9, TextColor3 = C.dim,
Position = UDim2.new(0, 7, 1, -19), Size = UDim2.new(1, -14, 0, 12),
TextTruncate = Enum.TextTruncate.AtEnd,
}, card);
local dot = new("Frame", {
BackgroundColor3 = C.act, AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -6, 0, 6), Size = UDim2.fromOffset(7, 7),
BorderSizePixel = 0, Visible = false,
}, card); corner(dot, 4);
local hit = new("TextButton", {
BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 2,
}, card);
ut.add(hit.MouseButton1Click:Connect(function() opt:Set(name); end));
ut.add(hit.MouseEnter:Connect(function()
if opt:Get() ~= name then
anim(st, .12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {Transparency = .1}); end
end)); ut.add(hit.MouseLeave:Connect(function()
if opt:Get() ~= name then
anim(st, .16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {Transparency = .4}); end
end));
cards[#cards + 1] = {v = name, st = st, lbl = lbl, fill = fill, dot = dot};
end
end
function opt:Set(v, silent, instant)
if opt.flag then lib.flags[opt.flag] = v end
-- 'instant' is accepted and ignored: paint() only has one mode now. It is kept in the signature
-- because Des() and the constructor pass it, and because dropping it would make the three call
-- shapes disagree with every other widget in the file.
paint(v); if not silent then fire(opt.cb, v) end
end; function opt:Get() return opt.flag and lib.flags[opt.flag] end;
function opt:Des(v) opt:Set(v, true, true); return true end;
-- Mark paints a selection that is NOT the stored value. The accent row needs it: while the accent
-- follows the theme, the lit chip is the theme's own accent and no flag holds that name.
function opt:Mark(v) paint(v); end;
if opt.flag and lib.flags[opt.flag] == nil then lib.flags[opt.flag] = tostring(o.Default or "Rose") end
paint(lib.flags[opt.flag] or o.Default);
if grp.tab then grp.tab.entries[#grp.tab.entries + 1] = opt; end
return opt; end;
function gmethods:Chips(o)
o = o or {}; local grp = self; local vals = o.Values or {};
local n = 0; for i = 1, #vals do if ACCENTS[vals[i]] then n = n + 1 end end
local r = row(grp, 30, o.Name, n * 20 + 20);
local opt = mkopt(o, "chips", o.Flag or nid("__ch"), r);
local h = new("Frame", {
BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -9, .5, 0), Size = UDim2.new(0, n * 20, 0, 16),
BorderSizePixel = 0,
}, r); new("UIListLayout", {
FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
SortOrder = Enum.SortOrder.LayoutOrder,
}, h);
local chips = {}; local locked = false;
-- Instant, for the same reason the cards are. The ring geometry itself does not depend on the
local function paint(sel)
for i = 1, #chips do
local c = chips[i]; local on = (c.v == sel);
local rs = on and 22 or 16; local rt = on and 0 or 1;
animstop(c.ring); animstop(c.rst);
c.ring.Size = UDim2.fromOffset(rs, rs); c.rst.Transparency = rt;
end
end
for i = 1, #vals do
local name = vals[i]; local a = ACCENTS[name];
if a then
local c = new("Frame", {Name = "__nxsw", BackgroundColor3 = a[1],
Size = UDim2.fromOffset(16, 16), BorderSizePixel = 0}, h); corner(c, 3);
stroke(c, Color3.fromRGB(255, 255, 255), .88);
-- The selected chip is ringed by a larger square whose STROKE is the mark; the fill stays
-- transparent so the swatch colour underneath is never tinted.
local ring = new("Frame", {
BackgroundColor3 = C.txt, BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5),
Position = UDim2.new(.5, 0, .5, 0), Size = UDim2.fromOffset(16, 16), BorderSizePixel = 0,
}, c); corner(ring, 4); local rst = stroke(ring, C.txt, 1, 1);
local hit = new("TextButton", {
BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 2,
}, c); ut.add(hit.MouseButton1Click:Connect(function()
-- SetLocked also sets Active=false, but the guard here is what makes the lock correct even if a
-- platform routes the click anyway: a locked row must never write ui_accent.
if locked then return end; opt:Set(name); end));
ut.add(hit.MouseEnter:Connect(function()
if locked then return end
if opt:Get() ~= name then anim(c, .12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {BackgroundTransparency = .18}); end
end)); ut.add(hit.MouseLeave:Connect(function()
anim(c, .16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {BackgroundTransparency = locked and .62 or 0}); end));
chips[#chips + 1] = {v = name, ring = ring, rst = rst, sw = c, hit = hit};
end
end
-- Locked is the state every theme except Default puts the row in: the accent is fixed by the theme,
-- so the swatches dim to a third and stop taking clicks. They are still drawn, because they are the
-- only place that says WHICH accent the current theme ships with.
function opt:SetLocked(v)
locked = v == true;
for i = 1, #chips do
local c = chips[i];
anim(c.sw, .16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out,
{BackgroundTransparency = locked and .62 or 0});
c.hit.Active = not locked;
end
end;
function opt:IsLocked() return locked end;
function opt:Set(v, silent, instant)
if opt.flag then lib.flags[opt.flag] = v end
paint(v); if not silent then fire(opt.cb, v) end
end; function opt:Get() return opt.flag and lib.flags[opt.flag] end;
function opt:Des(v) opt:Set(v, true, true); return true end;
function opt:Mark(v) paint(v); end;
if opt.flag and lib.flags[opt.flag] == nil then lib.flags[opt.flag] = tostring(o.Default or "Rose") end
paint(lib.flags[opt.flag] or o.Default);
if grp.tab then grp.tab.entries[#grp.tab.entries + 1] = opt; end
return opt; end;
function gmethods:Label(t, h, wrap)
local l = txt({
Text = tostring(t or ""), Size = UDim2.new(1, 0, 0, h or 17), TextColor3 = C.dim,
TextSize = 11, LayoutOrder = nxt(self), Position = UDim2.fromOffset(2, 0),
TextYAlignment = wrap and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
TextTruncate = wrap and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd,
TextWrapped = wrap == true,
AutomaticSize = wrap and Enum.AutomaticSize.Y or nil,
}, self.c); return { Set = function(_, v) l.Text = tostring(v);
end }; end;
function gmethods:Divider()
local f = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 9), LayoutOrder = nxt(self),
}, self.c); new("Frame", {
BackgroundColor3 = C.line, BackgroundTransparency = 0.5, AnchorPoint = Vector2.new(.5, .5),
Position = UDim2.new(.5, 0, .5, 0), Size = UDim2.new(0.96, 0, 0, 1), BorderSizePixel = 0,
}, f); return nil;
end; function gmethods:Stats(list)
list = type(list) == "table" and list or {}; local n = math.max(#list, 1);
local f = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 54), LayoutOrder = nxt(self),
}, self.c); new("UIListLayout", {
FillDirection = Enum.FillDirection.Horizontal,
SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6),
}, f); local out = {};
for i = 1, n do
local d = list[i] or {}; local t = new("Frame", {
BackgroundColor3 = C.line, BackgroundTransparency = .55,
Size = UDim2.new(1 / n, -6, 1, 0), BorderSizePixel = 0, LayoutOrder = i,
}, f); corner(t, 5);
stroke(t, C.line, 0.2); txt({
Text = tostring(d.Name or ""), TextSize = 10, TextColor3 = C.dim,
Position = UDim2.fromOffset(9, 7), Size = UDim2.new(1, -18, 0, 12),
TextTruncate = Enum.TextTruncate.AtEnd,
}, t); local v = txt({
Text = tostring(d.Value or "-"), Font = Enum.Font.GothamBold, TextSize = 15,
Position = UDim2.fromOffset(9, 24), Size = UDim2.new(1, -18, 0, 20),
TextTruncate = Enum.TextTruncate.AtEnd,
}, t); out[#out + 1] = {
Set = function(_, x) v.Text = tostring(x); end,
SetColor = function(_, c) if typeof(c) == "Color3" then v.TextColor3 = c; end;
end,
}; end
return out; end;
function gmethods:Piano(o)
o = o or {}; local f = new("Frame", {
BackgroundColor3 = C.inset, Size = UDim2.new(1, 0, 0, tonumber(o.Height) or 200),
BorderSizePixel = 0, LayoutOrder = nxt(self),
}, self.c); corner(f, 4);
stroke(f, C.line, 0.5); local st = txt({
Text = "no song loaded", TextColor3 = C.dim, TextSize = 12,
Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 18),
}, f); local bar = new("Frame", {
BackgroundColor3 = C.inset, Position = UDim2.fromOffset(12, 40),
Size = UDim2.new(1, -24, 0, 6), BorderSizePixel = 0,
}, f); corner(bar, 3);
local fill = new("Frame", { BackgroundColor3 = C.act, Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, bar); corner(fill, 3);
local roll = { on = false }; function roll:Set(notes)
local n = type(notes) == "table" and #notes or 0; st.Text = n > 0 and (tostring(n) .. " notes") or "no song loaded";
end; function roll:Play() roll.on = true;
end; function roll:Stop()
roll.on = false; fill.Size = UDim2.new(0, 0, 1, 0);
end; local rollacc = 0; ut.add(ctx.svc.runs.Heartbeat:Connect(function(dt)
if not roll.on then return; end
rollacc += dt or 0; if rollacc < 0.08 then return; end; rollacc = 0;
fill.Size = UDim2.new((os.clock() * .25) % 1, 0, 1, 0); end));
return roll; end;
gmethods.__index = gmethods; local function mkgroup(parentf, go, sec)
-- The group IS the card now. It used to be a bare heading with its controls floating under it on
go = go or {}; local g = new("Frame", {
BackgroundColor3 = C.panel2, BackgroundTransparency = .25,
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
BorderSizePixel = 0,
}, parentf); corner(g, 6); stroke(g, C.line, .38);
-- KHONG dat mang loa len card khi card la "Bare": content cua card Bare CHINH LA card, nen no mang
-- UIListLayout - va mot frame phu 100% chieu cao se thanh MOT DONG trong danh sach do, day noi dung
-- xuong duoi va lam hong chieu cao tu dong. Card thuong thi content la frame rieng nen an toan.
if not go.Bare then gloss(g, 6, 3); end; pad(g, 3, 3); local content;
if go.Bare then
content = g; else
local gd = new("Frame", {
BackgroundColor3 = C.acc, AnchorPoint = Vector2.new(0, .5),
Position = UDim2.new(0, 9, 0, 8.5), Size = UDim2.fromOffset(4, 4), BorderSizePixel = 0,
}, g); corner(gd, 2); txt({
Text = tostring(go.Name or ""), Font = Enum.Font.GothamBold, TextSize = 11,
TextColor3 = C.dim, Position = UDim2.fromOffset(19, 1),
Size = UDim2.new(1, -26, 0, 15), TextTruncate = Enum.TextTruncate.AtEnd,
}, g); content = new("Frame", {
BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 23),
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
}, g); end
vlist(content, 0); local g2 = { f = g, c = content, card = content };
if sec then
g2.sec = sec; g2.tab = sec.tab;
g2.scroll = sec.tab and sec.tab.scroll or nil; end
return setmetatable(g2, gmethods); end;
local function mksection(tab, so, secfull)
tab.secn = (tab.secn or 0) + 1; local sf = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = tab.secn,
}, tab.page); local headh = 0;
if so.Name and tostring(so.Name) ~= "" then
-- The tick gets a glow. A GuiObject may only carry one UIStroke and a stroke hugs the shape it
-- sits on, so the glow is built in two layers: a wider, more visible copy of the tick standing
-- behind it, plus a bright stroke on the tick itself for the tight inner light.
local hl = new("Frame", {
BackgroundColor3 = C.act, BackgroundTransparency = .64, Position = UDim2.fromOffset(-2, 0),
Size = UDim2.fromOffset(7, 19), BorderSizePixel = 0,
}, sf); corner(hl, 2); local tk = new("Frame", {
BackgroundColor3 = C.act, Position = UDim2.fromOffset(0, 2),
Size = UDim2.fromOffset(3, 15), BorderSizePixel = 0,
}, sf); corner(tk, 2); stroke(tk, C.act, .55, 2); txt({
Text = tostring(so.Name), Font = Enum.Font.GothamBold, TextSize = 14,
Size = UDim2.new(1, -12, 0, 19), Position = UDim2.fromOffset(11, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
}, sf); local yy = 19;
if so.Desc then
txt({
Text = tostring(so.Desc), TextSize = 11, TextColor3 = C.dim,
Position = UDim2.fromOffset(11, yy), Size = UDim2.new(1, -12, 0, 14),
TextTruncate = Enum.TextTruncate.AtEnd,
}, sf); yy = yy + 15; end
-- The rule under the heading is a rose hairline that fades out to the right, so it matches the
-- accent line already used under the title bar instead of being a flat grey separator.
local dl = new("Frame", {
BackgroundColor3 = C.act, Position = UDim2.fromOffset(0, yy + 3),
Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0,
}, sf); new("UIGradient", {
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.1),
NumberSequenceKeypoint.new(0.55, 0.84),
NumberSequenceKeypoint.new(1, 1),
}), Rotation = 0,
}, dl); headh = yy + 13; end
local cols = new("Frame", {
BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, headh),
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
}, sf); local colL = new("Frame", {
BackgroundTransparency = 1,
Size = secfull and UDim2.new(1, 0, 0, 0) or UDim2.new(.5, -6, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
}, cols); vlist(colL, 10);
local colR; if not secfull then
colR = new("Frame", {
BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, 0, 0, 0),
Size = UDim2.new(.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
}, cols); vlist(colR, 10);
end
local sec = { tab = tab }; function sec:Group(go)
go = go or {}; return mkgroup((colR and go.Side == 2) and colR or colL, go, sec);
end; return sec;
end; local OLDDIR = "RyuHubJJS";
local function migratecfg(newdir)
if type(newdir) ~= "string" or newdir == "" or newdir == OLDDIR then return 0; end
if type(isfolder) ~= "function" or type(listfiles) ~= "function" then return 0; end
if type(readfile) ~= "function" or type(writefile) ~= "function" then return 0; end
local ok, hasold = pcall(isfolder, OLDDIR); if not (ok and hasold) then return 0;
end
local ok2, hasnew = pcall(isfolder, newdir); if ok2 and hasnew then
local ok3, fs = pcall(listfiles, newdir); if ok3 and type(fs) == "table" then
for _, f in ipairs(fs) do
if tostring(f):sub(-5) == ".json" then return 0; end
end
end
elseif type(makefolder) == "function" then
pcall(makefolder, newdir); end
local ok4, fs2 = pcall(listfiles, OLDDIR); if not (ok4 and type(fs2) == "table") then return 0;
end
local n = 0; for _, f in ipairs(fs2) do
local nm = tostring(f):match("([^/\\]+)$"); if nm and nm:sub(-5) == ".json" then
local okr, data = pcall(readfile, f); if okr and type(data) == "string" and pcall(writefile, newdir .. "/" .. nm, data) then
n += 1; end
end
end
return n; end;
lib.MigrateConfigs = migratecfg; function lib:Window(o)
o = o or {}; self.cfgd = o.Folder or self.cfgd;
self.dir = o.Folder or self.dir; local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720);
local sz = o.Size or Vector2.new(900, 600); local w = math.clamp(math.floor(sz.X), 640, math.max(vp.X - 40, 640));
local h = math.clamp(math.floor(sz.Y), 420, math.max(vp.Y - 40, 420)); local side = 52; local TOPH = 36;
-- The window itself is a CanvasGroup when the client has it, so show/hide can fade the WHOLE
local okcg, main = pcall(Instance.new, "CanvasGroup")
if not okcg or not main then main = Instance.new("Frame"); end
local CANFADE = main.ClassName == "CanvasGroup";
main.Name = "Main"; main.BackgroundColor3 = C.bg; main.BorderSizePixel = 0;
main.AnchorPoint = Vector2.new(.5, .5); main.Position = UDim2.new(.5, 0, .5, 0);
main.Size = UDim2.fromOffset(w, h); main.ClipsDescendants = true; main.Parent = sg;
corner(main, 6);
stroke(main, C.line, 0.4); gloss(main, 6); local top = new("Frame", {
BackgroundColor3 = C.elem, Size = UDim2.new(1, 0, 0, TOPH), BorderSizePixel = 0,
}, main); corner(top, 6); grad(top, C.panel2, C.panel);
new("Frame", {
BackgroundColor3 = C.panel, Position = UDim2.new(0, 0, 1, -10),
Size = UDim2.new(1, 0, 0, 10), BorderSizePixel = 0,
}, top); -- Accent hairline under the title bar, fading out towards the right.
new("UIGradient", {
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.15),
NumberSequenceKeypoint.new(0.6, 0.6),
NumberSequenceKeypoint.new(1, 1),
}), Rotation = 0,
}, new("Frame", {
BackgroundColor3 = C.act, Position = UDim2.new(0, 0, 1, -1),
Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0,
}, top)); -- Brand mark, title, then a breadcrumb ("CATEGORY / Tab") that select() keeps current.
-- The mark used to be a plain accent dot. It is the Discord mascot now, drawn on the same 16-unit
local dglow = new("Frame", {
BackgroundColor3 = C.act, BackgroundTransparency = .90, AnchorPoint = Vector2.new(0, .5),
Position = UDim2.new(0, 5, .5, 0), Size = UDim2.fromOffset(26, 26), BorderSizePixel = 0,
}, top); corner(dglow, 9);
local dmark = mkicon("discord", top, 18, C.act, C.panel2);
dmark.f.AnchorPoint = Vector2.new(0, .5); dmark.f.Position = UDim2.new(0, 9, .5, 0);
txt({
Text = tostring(o.Title or (BRAND and BRAND.Name) or "Hub"), Font = Enum.Font.GothamBold,
TextSize = 13, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(0, 72, 1, 0),
}, top); -- win:Category only draws a bare separator now, so the breadcrumb is the ONLY place the
-- category name appears. RichText keeps the group muted while the tab name itself stays bright.
local CATFONT = ("<font color=\"rgb(%d,%d,%d)\">"):format(
math.floor(C.cat.R * 255 + .5), math.floor(C.cat.G * 255 + .5), math.floor(C.cat.B * 255 + .5));
local crumb = txt({
Text = "", TextSize = 10, TextColor3 = C.txt, RichText = true,
Position = UDim2.fromOffset(104, 0), Size = UDim2.new(1, -352, 1, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
}, top); local hb = new("TextButton", {
Name = "HideBtn",
BackgroundColor3 = C.elem, AnchorPoint = Vector2.new(1, .5), Text = "",
Position = UDim2.new(1, -40, .5, 0), Size = UDim2.new(0, 24, 0, 24), BorderSizePixel = 0,
ZIndex = 3,
}, top); corner(hb, 4); grad(hb, C.side, C.bg);
stroke(hb, C.line, 0.5); local hbar = new("Frame", {
BackgroundColor3 = C.dim, AnchorPoint = Vector2.new(.5, .5),
Position = UDim2.new(.5, 0, .5, 0), Size = UDim2.new(0, 9, 0, 2), BorderSizePixel = 0,
}, hb); corner(hbar, 1); ut.add(hb.MouseEnter:Connect(function() hbar.BackgroundColor3 = C.act;
end)); ut.add(hb.MouseLeave:Connect(function() hbar.BackgroundColor3 = C.dim;
end)); ut.add(hb.MouseButton1Click:Connect(function()
if hidefn then hidefn(); end
end)); local xb = new("TextButton", {
BackgroundColor3 = C.elem, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -10, .5, 0), Size = UDim2.new(0, 24, 0, 24), BorderSizePixel = 0,
ZIndex = 3,
Text = "",
}, top); corner(xb, 4); grad(xb, C.side, C.bg);
stroke(xb, C.line, 0.5);
-- The cross is a child label too: drawn by the gradient button itself it would be multiplied down
-- to the fill's own value and vanish entirely. It reads 'txt' rather than 'dim' so the close control
-- is findable at a glance, and it still warms to 'warn' while hovered.
local xl = txt({
Text = "x", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.txt,
TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1),
}, xb); ut.add(xb.MouseEnter:Connect(function() xl.TextColor3 = C.warn;
end)); ut.add(xb.MouseLeave:Connect(function() xl.TextColor3 = C.txt;
end)); ut.add(xb.MouseButton1Click:Connect(function()
if type(lib.onunload) == "function" then
pcall(function() sg:Destroy(); end);
pcall(lib.onunload); else
pcall(ctx.unload); end
end)); ut.add(top.InputBegan:Connect(function(io)
local spos = main.Position; local start = io.Position;
begin_drag(io, function(p)
local d = p - start; main.Position = UDim2.new(spos.X.Scale, spos.X.Offset + d.X, spos.Y.Scale, spos.Y.Offset + d.Y);
end); end));
local sb = new("Frame", {
BackgroundColor3 = C.rail, Position = UDim2.fromOffset(0, TOPH),
Size = UDim2.new(0, side, 1, -TOPH), BorderSizePixel = 0,
}, main); new("Frame", {
BackgroundColor3 = C.line, BackgroundTransparency = 0.5,
Position = UDim2.new(1, -1, 0, 0), Size = UDim2.new(0, 1, 1, 0), BorderSizePixel = 0,
}, sb); local sidehold = new("ScrollingFrame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0,
BorderSizePixel = 0,
}, sb); pad(sidehold, 6, 4);
vlist(sidehold, 3);
-- One shared accent bar, not one per tab. It is parented to `sb` and NOT to the scrolling rail: a
local sbar = new("Frame", {
BackgroundColor3 = C.act, AnchorPoint = Vector2.new(0, .5),
Position = UDim2.new(0, 1, 0, 0), Size = UDim2.new(0, 2, 0, 18),
BorderSizePixel = 0, ZIndex = 5,
}, sb); corner(sbar, 1);
-- Placed from the button's ABSOLUTE position rather than from its index: categories insert header
local function sbarplace(t, animate)
local b = t and t.btn; if not b then return; end
local bp, sp, bs = b.AbsolutePosition, sb.AbsolutePosition, b.AbsoluteSize;
-- Guarded: geometry only exists once the rail has actually been laid out, and the first select runs
-- before the first render. Without this the build throws on a nil AbsolutePosition.
if not (bp and sp and bs) then return; end
local pos = UDim2.new(0, math.floor(bp.X - sp.X + 1), 0, math.floor(bp.Y - sp.Y + bs.Y * .5));
if animate then
anim(sbar, .3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Position = pos });
else sbar.Position = pos; end; end;
local pagehold = new("Frame", {
BackgroundTransparency = 1, Position = UDim2.fromOffset(side, TOPH),
Size = UDim2.new(1, -side, 1, -TOPH),
}, main);
-- The rail only has room for a short tag, so hovering an item reveals the full tab name.
-- The tooltip lives inside `main`, which clips descendants, so it can never escape the window.
local tip = new("Frame", {
BackgroundColor3 = C.panel2, Size = UDim2.new(0, 0, 0, 22), Visible = false,
AutomaticSize = Enum.AutomaticSize.X, BorderSizePixel = 0, ZIndex = 30,
}, main); corner(tip, 4);
-- Le 9px ben trai va 0px ben phai lam chu trong pill bi lech ve ben trai. Padding deu hai ben
-- (va chu can giua) thi pill trong can doi.
pad(tip, 0, 9);
stroke(tip, C.line, 0.3); local tiplbl = txt({
Text = "", TextSize = 11, Position = UDim2.fromOffset(0, 0),
Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
TextXAlignment = Enum.TextXAlignment.Center,
}, tip); local win = {};
-- Forward declared: the search field is built further down, but select() has to be able to close its
-- result list when a rail tab is clicked, and select() is defined first.
tabs = {}; local cur = nil; local curcat = nil; local shide = nil;
-- Blend done by hand rather than Color3:Lerp. Lerp is a method on the Color3 userdata, so an
-- executor that sandboxes Color3 - or a test harness that stubs it as a plain table - turns the
-- rail into "attempt to call method 'Lerp'". Arithmetic on R/G/B works in every one of them.
local function mixc(a, b, t)
return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t);
end
-- Exposed for the same reason the tab list is: a tier-3 test can then read the bar's real position
-- instead of grepping for a tween call.
lib.sbar = sbar;
-- The rail can scroll once enough tabs exist, and the bar lives on the sidebar rather than inside the
-- scroller, so it has to be re-placed whenever the canvas moves. Not animated: a scroll is already a
-- continuous motion and a tween chasing it would lag behind the row.
ut.add(sidehold:GetPropertyChangedSignal("CanvasPosition"):Connect(function() sbarplace(cur); end));
local function select(t)
for _, t2 in ipairs(tabs) do
local on = t2 == t;
-- Reset the slide start BEFORE the page becomes visible, and only when it was actually hidden,
-- so re-clicking the tab you are already on does not replay the whole transition.
if on and not t2.pg.Visible then
t2.pg.Position = UDim2.fromOffset(12, 0);
if t2.cg then t2.pg.GroupTransparency = 1; end
end
t2.pg.Visible = on;
t2.lbl.TextColor3 = on and C.txt or C.dim;
t2.btn.BackgroundColor3 = C.act;
anim(t2.btn, on and .20 or .14, nil, nil, { BackgroundTransparency = on and 0.88 or 1 });
-- The second argument is the colour punched out of the glyph, so it has to be the colour that is
if t2.ic then t2.ic:Set(on and C.act or C.dim, on and mixc(C.rail, C.act, .12) or C.rail); end
if on then
-- Pop the glyph: drop the scale instantly, then tween back to 1 with Back easing so it overshoots.
if t2.isc then t2.isc.Scale = .72; anim(t2.isc, .34, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 }); end
local pp = { Position = UDim2.fromOffset(0, 0) };
if t2.cg then pp.GroupTransparency = 0; end
anim(t2.pg, .26, nil, nil, pp);
elseif t2.isc then
anim(t2.isc, .14, nil, nil, { Scale = 1 });
end
end
-- Moved ONCE, after the loop. Animating it inside the loop would fire a tween per tab - nine tweens
-- racing to nine different positions on every click - and only the last one would survive.
sbarplace(t, cur ~= nil);
-- The very first select runs before the rail has ever been laid out, so every AbsolutePosition is
if cur == nil and t and t.btn then
ut.add(t.btn:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
if cur == t then sbarplace(t); end; end)); end
tip.Visible = false;
crumb.Text = t.cat and (CATFONT .. t.cat .. "</font> / " .. t.name) or t.name;
cur = t; closepop(); if shide then shide(); end;
end; -- ===== top bar search =====
-- The rail is only 52px wide and the hub now carries 300+ controls, so finding one by hand means
local NOACT = {};
local sdrop = new("Frame", {
BackgroundColor3 = C.panel2, AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -72, 0, TOPH + 2), Size = UDim2.new(0, 260, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y, Visible = false, BorderSizePixel = 0, ZIndex = 40,
}, main); corner(sdrop, 5);
stroke(sdrop, C.line, 0.3); pad(sdrop, 4); vlist(sdrop, 2);
-- The field is anchored to the right edge 8px clear of the hide button, so it keeps that gap at every
-- window width while the breadcrumb absorbs the difference.
local srch = new("Frame", {
BackgroundColor3 = C.elem, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -72, .5, 0), Size = UDim2.new(0, 168, 0, 24), BorderSizePixel = 0,
}, top); corner(srch, 5); grad(srch, C.rail, C.bg);
local sstr = stroke(srch, C.line, 0.25);
local sico = mkicon("search", srch, 12, C.dim, C.inset); sico.f.Position = UDim2.fromOffset(13, 12);
local sbx = new("TextBox", {
BackgroundTransparency = 1, Position = UDim2.fromOffset(23, 0), Size = UDim2.new(1, -52, 1, 0),
Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.txt, Text = "",
PlaceholderText = "Search", PlaceholderColor3 = C.dim, ClearTextOnFocus = false,
BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left,
}, srch);
local sclr = new("TextButton", {
BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -6, .5, 0),
Size = UDim2.new(0, 14, 0, 14), Text = "x", Font = Enum.Font.GothamBold, TextSize = 11,
TextColor3 = C.dim, BorderSizePixel = 0, Visible = false, AutoButtonColor = false,
}, srch);
local shits, sover, sflash = {}, false, nil;
shide = function() sdrop.Visible = false; end;
local function srow(e, tab, ord)
local b = new("TextButton", {
BackgroundColor3 = C.act, BackgroundTransparency = 1, AutoButtonColor = false,
Size = UDim2.new(1, 0, 0, 22), Text = "", BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 41,
}, sdrop); corner(b, 4);
txt({
Text = tostring(e.nm), TextSize = 11, Position = UDim2.fromOffset(7, 0),
Size = UDim2.new(1, -74, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 42,
}, b);
txt({
Text = tostring(tab.name), TextSize = 10, TextColor3 = C.cat, AnchorPoint = Vector2.new(1, .5),
Position = UDim2.new(1, -7, .5, 0), Size = UDim2.new(0, 62, 1, 0),
TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 42,
}, b);
ut.add(b.MouseEnter:Connect(function() b.BackgroundTransparency = 0.72; end));
ut.add(b.MouseLeave:Connect(function() b.BackgroundTransparency = 1; end));
return b; end;
local function sgo(tab, inst)
if not (tab and inst) then return; end
shide(); select(tab);
if sflash then pcall(function() sflash:Destroy(); end); sflash = nil; end
local sp = tab.scroll;
if sp then
-- AbsolutePosition is a LAYOUT property, so it stays valid while the page is still hidden and a
-- single pass is enough. The 34px keeps the match clear of the page's top edge instead of flush.
local ap, sp2 = inst.AbsolutePosition, sp.AbsolutePosition;
if ap and sp2 then
local cp = sp.CanvasPosition;
sp.CanvasPosition = Vector2.new(0, math.max(0, ap.Y - sp2.Y + ((cp and cp.Y) or 0) - 34)); end
end
-- The flash is a child Frame with a transparent fill, so only its UIStroke shows and the row's text
-- and controls stay readable while it pulses. Only one is ever alive - the next jump destroys the
-- previous one - and the tween leaves it fully transparent, so no cleanup timer is needed.
local fl = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, ZIndex = 20,
}, inst); corner(fl, 4); sflash = fl;
anim(stroke(fl, C.act, 0, 1.5), .7, nil, nil, { Transparency = 1 }); end;
local function squery()
local q = string.lower(tostring(sbx.Text or ""));
sclr.Visible = q ~= "";
for _, r in ipairs(shits) do pcall(function() r.btn:Destroy(); end); end
shits = {};
if q == "" then shide(); return; end
local n = 0;
local function take(e, tab)
local nm = e.nm;
if n < 6 and type(nm) == "string" and nm ~= "" and string.find(string.lower(nm), q, 1, true) then
n += 1; local b = srow(e, tab, n);
-- Rows are rebuilt on every keystroke, so their connections are deliberately NOT pushed into ut:
-- that list is only cleared on unload and would grow without bound. Destroying the row drops them.
b.MouseButton1Click:Connect(function() sgo(tab, e.i); end);
shits[n] = { btn = b, tab = tab, e = e }; end
end
for _, tab in ipairs(tabs) do
for _, e in ipairs(tab.entries) do take(e, tab); end
for _, e in ipairs(tab.acts or NOACT) do take(e, tab); end
end
if n == 0 then
shits[1] = { btn = txt({
Text = "no matches", TextSize = 11, TextColor3 = C.cat, LayoutOrder = 1,
Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(7, 0),
}, sdrop) }; end
sdrop.Visible = true; end;
ut.add(sbx:GetPropertyChangedSignal("Text"):Connect(squery));
ut.add(sbx.Focused:Connect(function() sstr.Color = C.act; end));
ut.add(sbx.FocusLost:Connect(function(enter)
sstr.Color = C.line;
if enter and shits[1] and shits[1].tab then sgo(shits[1].tab, shits[1].e.i);
-- Clicking a result blurs the box before the click lands, so the list is kept up while the pointer
-- is over it; the row's own click handler closes it.
elseif not sover then shide(); end
end));
ut.add(sclr.MouseButton1Click:Connect(function() sbx.Text = ""; squery(); end));
ut.add(sdrop.MouseEnter:Connect(function() sover = true; end));
ut.add(sdrop.MouseLeave:Connect(function() sover = false; end));
function win:Tab(t)
local name = type(t) == "table" and (t.Name or "Tab") or tostring(t); local icon = type(t) == "table" and t.Icon or nil;
local btn = new("TextButton", {
BackgroundColor3 = C.act, BackgroundTransparency = 1, AutoButtonColor = false,
Size = UDim2.new(1, 0, 0, 38), Text = "", BorderSizePixel = 0,
}, sidehold); corner(btn, 4);
local ic = mkicon(icon, btn, 16, C.dim, C.rail);
-- One UIScale on the icon frame is what makes the glyph pop. It is built once here, never per
-- click, so animating costs no Instance churn.
local isc = new("UIScale", { Scale = 1 }, ic.f);
ic.f.Position = UDim2.new(.5, 0, 0, 11); local lbl = txt({
Text = shortof(name), Font = Enum.Font.GothamBold, TextSize = 9,
Size = UDim2.new(1, 0, 0, 10), Position = UDim2.new(0, 0, 0, 24),
TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Center,
}, btn);
-- The page sits inside a CanvasGroup so the whole subtree can fade as one unit; nothing else in
local okc, pg = pcall(Instance.new, "CanvasGroup"); if not okc or not pg then pg = Instance.new("Frame"); end
pg.Name = tostring(name) .. "Page"; pg.BackgroundTransparency = 1; pg.BorderSizePixel = 0;
pg.Size = UDim2.new(1, 0, 1, 0); pg.Visible = false; pg.Parent = pagehold;
local page = new("ScrollingFrame", {
Name = tostring(name), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollBarThickness = 3, ScrollBarImageColor3 = C.line, BorderSizePixel = 0,
}, pg); pad(page, 12);
vlist(page, 12); local tab = {
name = tostring(name), icon = icon, cat = curcat, btn = btn, lbl = lbl, ic = ic,
page = page, scroll = page, entries = {}, acts = {}, secn = 0,
pg = pg, isc = isc, cg = pg.ClassName == "CanvasGroup",
}; function tab:Group(go)
if not tab.implicit then tab.implicit = mksection(tab, {}, false); end
return tab.implicit:Group(go); end;
function tab:Section(a, b)
local so = type(a) == "table" and a or { Name = a, Desc = b }; return mksection(tab, so, so.Full == true);
end; ut.add(btn.MouseButton1Click:Connect(function() select(tab);
end)); ut.add(btn.MouseEnter:Connect(function()
tip.Position = UDim2.fromOffset(56, (btn.AbsolutePosition.Y - main.AbsolutePosition.Y) + 8);
tiplbl.Text = tostring(name); tip.Visible = true;
end)); ut.add(btn.MouseLeave:Connect(function() tip.Visible = false;
end)); tabs[#tabs + 1] = tab;
if #tabs == 1 then select(tab); end
return tab; end;
-- A category is a hairline separator in the rail: at 52px there is no room for a text header.
-- The name is remembered and shown as the breadcrumb in the title bar instead, so nothing is lost.
function win:Category(n)
local s = string.upper(tostring(n or "")); if s == "" then return;
end
local cw = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 9), BorderSizePixel = 0,
}, sidehold); new("Frame", {
BackgroundColor3 = C.line, BackgroundTransparency = 0.35, AnchorPoint = Vector2.new(.5, .5),
Position = UDim2.new(.5, 0, .5, 0), Size = UDim2.new(.72, 0, 0, 1), BorderSizePixel = 0,
}, cw); curcat = s; end;
-- ============================================================== theme engine
local WW, WH = w, h;
local curtheme, curaccent, curdeco = "Rose", nil, nil;
local deco_root, deco_rail;
local function ckey(c)
return pkey(c);
end
local function recolor(map)
local list = sg:GetDescendants();
for i = 1, #list do
local o = list[i];
-- typeof(), not type(): type() on a Roblox Instance is "userdata", so a `type(o) == "Instance"`
-- guard is false for every object in the tree and the whole pass silently does nothing.
if typeof(o) == "Instance" then
if o.Name == "__nxgloss" then
-- The specular band. Its fill is white on purpose, so the colour branch below must never touch it -
if o:IsA("GuiObject") then
o.BackgroundTransparency = C.gloss and 0 or 1;
if C.gloss then
local g = o:FindFirstChildOfClass("UIGradient");
if g then pcall(function() g.Transparency = glossseq(C.gloss); end); end
end
end
elseif string.sub(o.Name, 1, 4) ~= "__nx" then
-- UIStroke and UIGradient are UIComponents, not GuiObjects. They must be siblings of this branch,
-- not nested inside it, or they are never visited and strokes keep the old colour.
if o:IsA("GuiObject") then
local nb = map[ckey(o.BackgroundColor3)]; if nb then pcall(function() o.BackgroundColor3 = nb; end); end
-- Alpha rides the same walk as the colour: the fill was just remapped, so trk can now be asked
-- "how transparent is THIS colour in the new theme" and the answer also covers the way back out
-- (a theme with no trk restores whatever the instance had before glass touched it).
pcall(applyglass, o);
if o:IsA("ImageLabel") or o:IsA("ImageButton") then
local ni = map[ckey(o.ImageColor3)]; if ni then pcall(function() o.ImageColor3 = ni; end); end
end
if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
local nt = map[ckey(o.TextColor3)]; if nt then pcall(function() o.TextColor3 = nt; end); end
if o:IsA("TextBox") then
local np = map[ckey(o.PlaceholderColor3)]; if np then pcall(function() o.PlaceholderColor3 = np; end); end
end
end
elseif o:IsA("UIStroke") then
local nc = map[ckey(o.Color)]; if nc then pcall(function() o.Color = nc; end); end
elseif o:IsA("UICorner") then
-- Radii are baked at build time, so without this a switch out of glass left every card at 20px on
-- a theme designed around 6px. The base radius rides on the instance as an attribute, so the
-- recompute is exact in both directions and cannot be lost.
local b = o:GetAttribute("nxrad");
if b then
pcall(function() o.CornerRadius = UDim.new(0, math.floor(b * (C.radk or 1) + .5)); end);
end
elseif o:IsA("UIGradient") then
local ok, seq = pcall(function() return o.Color; end);
if ok and typeof(seq) == "ColorSequence" then
local kps, ch = {}, false;
for j = 1, #seq.Keypoints do
local kp = seq.Keypoints[j]; local nv = map[ckey(kp.Value)];
if nv then ch = true; end
kps[j] = ColorSequenceKeypoint.new(kp.Time, nv or kp.Value);
end
-- ColorSequence.new takes the keypoint ARRAY; the {from, to} form is a different overload and
-- would collapse a 3-stop gradient into 2.
if ch then pcall(function() o.Color = ColorSequence.new(kps); end); end
end
end
end
end
end
end;
-- --- decoration primitives -------------------------------------------------
local at2 = math.atan2 or math.atan;
local function dnew(par, x, y, wd, ht, col, tr, rot, rad, z)
local f = new("Frame", {Name = "__nxdeco", BackgroundColor3 = col, BackgroundTransparency = tr or 0,
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(math.floor(x), math.floor(y)),
Size = UDim2.fromOffset(math.max(math.floor(wd), 1), math.max(math.floor(ht), 1)),
BorderSizePixel = 0, Rotation = rot or 0, ZIndex = z or 0, Active = false}, par);
corner(f, rad or math.min(wd, ht) * .5); return f; end;
local function dseg(par, x1, y1, x2, y2, t, col, tr)
local dx, dy = x2 - x1, y2 - y1; local ln = math.sqrt(dx * dx + dy * dy);
return dnew(par, (x1 + x2) * .5, (y1 + y2) * .5, ln, t, col, tr, math.deg(at2(dy, dx)), t * .5); end;
local function dtext(par, x, y, s, col, tr)
return dnew(par, x, y, s, s, col, tr); end;
local function halloween(lv)
local cx, cy, A = WW - 4, 4, C.act;
-- Web: six radials plus four rings of chords. Chords, not arcs - a rotated bar is the only
-- primitive Roblox gives us - and at 1px a chain of short chords reads as an arc. The first pass
-- had two radials and two rings, which read as a scribble in the corner rather than as a web.
local spokes = {4, 26, 48, 70, 92, 114};
for i = 1, #spokes do
local a = spokes[i] * math.pi / 180;
dseg(deco_root, cx, cy, cx - math.cos(a) * 104, cy + math.sin(a) * 104, 1, A, .74);
end
for _, r in ipairs({20, 40, 62, 86}) do
for i = 2, #spokes do
local a1, a2 = spokes[i - 1] * math.pi / 180, spokes[i] * math.pi / 180;
dseg(deco_root, cx - math.cos(a1) * r, cy + math.sin(a1) * r,
cx - math.cos(a2) * r, cy + math.sin(a2) * r, 1, A, .86);
end
end
-- Bats in the title bar: a body plus two swept wings, grouped in one container so the whole bat
-- can drift as a single object. Drawing the parts straight into deco_root - as the first port did -
-- left three frames that could not be moved together, which is why nothing here animated.
local function bat(x, y, s)
local hold = new("Frame", {Name = "__nxdeco", BackgroundTransparency = 1,
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(x, y),
Size = UDim2.fromOffset(1, 1), BorderSizePixel = 0, ZIndex = 2, Active = false}, deco_root);
dnew(hold, 0, 0, 5 * s, 7 * s, A, .38, 0, 2);
dseg(hold, -1, -2, -10 * s, -6 * s, 3 * s, A, .38);
dseg(hold, 1, -2, 10 * s, -6 * s, 3 * s, A, .38);
return hold;
end
local out = { bats = {
{f = bat(WW * .46, 18, 1), x = WW * .46, y = 18, dx = 14, dy = -4, dur = 7},
{f = bat(WW * .60, 28, .8), x = WW * .60, y = 28, dx = 14, dy = -4, dur = 9.5, rev = true},
{f = bat(WW * .30, 24, .7), x = WW * .30, y = 24, dx = -9, dy = -5, dur = 8.2, rev = true},
}, pulse = {} };
if lv == "Festive" then
-- Crescent moon built from tapered discs along an arc. A disc plus a punched hole cannot work
local mx, my, mr = WW - 178, 48, 23;
for i = 0, 20 do
local t = i / 20; local a = (34 + 232 * t) * math.pi / 180;
local d = mr * .66 * math.sin(math.pi * t) + .9;
dnew(deco_root, mx + math.cos(a) * mr, my + math.sin(a) * mr, d * 2, d * 2, A, .74, 0, d);
end
-- The spider hangs from a thread that stretches as it bobs, and the legs live INSIDE the body
-- holder. That parenting is the whole trick: bobbing the body alone left eight legs behind, and
-- stretching the thread without moving the body left the animal floating.
local sx = WW - 262;
local sth = new("Frame", {Name = "__nxdeco", BackgroundColor3 = A, BackgroundTransparency = .52,
AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromOffset(sx, 1),
Size = UDim2.fromOffset(1, 30), BorderSizePixel = 0, ZIndex = 2, Active = false}, deco_root);
local sbody = new("Frame", {Name = "__nxdeco", BackgroundTransparency = 1,
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(sx, 36),
Size = UDim2.fromOffset(1, 1), BorderSizePixel = 0, ZIndex = 2, Active = false}, deco_root);
-- Abdomen, head, then four legs a side. Without the head the silhouette is a bead on strings.
dnew(sbody, 0, 2, 9, 11, A, .42, 0, 4.5);
dnew(sbody, 0, -5, 5, 5, A, .46, 0, 2.5);
for i = 1, 4 do
local ly = -6 + i * 3; local dy2 = (i <= 2) and -4 or 4;
dseg(sbody, -3, ly, -10, ly + dy2, 1, A, .52);
dseg(sbody, 3, ly, 10, ly + dy2, 1, A, .52);
end
out.spider = {body = sbody, thread = sth, x = sx, y = 36, dy = 6, dur = 2.75};
-- Pumpkins sitting on the bottom edge, half cut off by it. One disc plus two side lobes and two
local px = {.10, .34, .58, .84}; local pw = {46, 34, 58, 40};
for i = 1, 4 do
local x, s = WW * px[i], pw[i]; local yb = WH - s * .30;
dnew(deco_root, x, yb, s * 1.06, s * .84, A, .84);
dnew(deco_root, x - s * .20, yb, s * .34, s * .78, A, .84);
dnew(deco_root, x + s * .20, yb, s * .34, s * .78, A, .84);
dnew(deco_root, x - s * .19, yb, 1, s * .70, C.bg, .52);
dnew(deco_root, x + s * .19, yb, 1, s * .70, C.bg, .52);
dnew(deco_root, x, yb - s * .52, 4, s * .18, Color3.fromRGB(92, 118, 62), .38, 0, 2);
end
-- A headstone at the far left, cut by the bottom edge like the pumpkins. The cross is drawn in
-- the background colour, which is the only way to make a "hole" without punching one.
dnew(deco_root, 30, WH - 9, 26, 40, A, .84, 0, 8);
dnew(deco_root, 30, WH - 15, 2, 12, C.bg, .18);
dnew(deco_root, 30, WH - 18, 9, 2, C.bg, .18);
-- Embers off the fog. Five dots, each on its own phase: at this size a shared phase would read
-- as the whole bottom edge blinking, which is the one thing that would look like a bug.
for i = 1, 5 do
out.pulse[#out.pulse + 1] = {
f = dnew(deco_root, 60 + i * 63, WH - 30 - (i % 3) * 11, 3, 3, A, .5, 0, 1.5),
dur = 2.4 + (i % 3) * .8, lo = .3, hi = .95, delay = i * .37,
};
end
local fog = new("Frame", {Name = "__nxdeco", BackgroundColor3 = A, BackgroundTransparency = 0,
Position = UDim2.fromOffset(0, WH - 120), Size = UDim2.fromOffset(WW, 120),
BorderSizePixel = 0, ZIndex = 0}, deco_root);
new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, .9)}), }, fog);
end
return out;
end;
local function christmas(lv)
local red, gold, green = Color3.fromRGB(217, 54, 54), Color3.fromRGB(212, 165, 72), Color3.fromRGB(47, 164, 94);
-- Light string: two spans, each sagging on a parabola. The first pass strung the bulbs along a
-- straight rule and it read as a line of dots, not as a string - the sag IS the gesture, and
-- without it the whole top edge looks like a chart axis.
local n = 20; local span = (WW - 8) / 2; local sag = 30; local top = 5;
local prevx, prevy;
for i = 0, n do
local x = 4 + (WW - 8) * i / n;
local u = ((x - 4) % span) / span; local y = top + sag * math.sin(math.pi * u);
if prevx then dseg(deco_root, prevx, prevy, x, y, 1, C.line, .42); end
prevx, prevy = x, y;
if i > 0 and i < n then
local col = (i % 3 == 1) and red or ((i % 3 == 2) and gold or green);
dnew(deco_root, x, y + 3, 2, 4, C.line, .55);
dnew(deco_root, x, y + 7, 9, 9, col, .86);
dnew(deco_root, x, y + 7, 3, 3, col, 0);
end
end
-- Flakes are collected rather than merely drawn: each one falls on its own duration, so the drift
-- never reads as a single sheet sliding down. Three sizes, because a field of identical dots at
-- this scale reads as noise rather than as snow.
local out = {flakes = {}};
for i = 1, 24 do
local x = (i * 137) % math.max(WW - 24, 20) + 12;
local y = (i * 89) % math.max(WH - 60, 20) + 24;
local s = 2 + (i % 3);
out.flakes[#out.flakes + 1] = {
f = dnew(deco_root, x, y, s, s, Color3.fromRGB(255, 255, 255), .38 + (i % 3) * .06),
x = x, y = y, dur = 6 + (i % 5) * 1.7, delay = (i % 7) * .8,
};
end
if lv == "Festive" then
-- Snow bank: ONE opaque band with a scalloped top. The first pass stacked eighteen
local snowc = Color3.new(C.bg.R + (1 - C.bg.R) * .34, C.bg.G + (1 - C.bg.G) * .34,
C.bg.B + (1 - C.bg.B) * .34);
new("Frame", {Name = "__nxdeco", BackgroundColor3 = snowc, Position = UDim2.fromOffset(0, WH - 6),
Size = UDim2.fromOffset(WW, 6), BorderSizePixel = 0, ZIndex = 1}, deco_root);
local bw = WW / 11;
for i = 1, 11 do
dnew(deco_root, (i - .5) * bw, WH - 5, bw * .92, 24, snowc, 0, 0, 12);
end
-- A tiered pine in the bottom-left corner. Three bars of decreasing width is the closest a
-- rotated rect gets to a triangle, and at this opacity the steps read as branches.
local tx = WW * .09; local ty = WH - 6;
for i = 1, 3 do
local w = 66 - i * 15;
dnew(deco_root, tx, ty - 12 - (i - 1) * 15, w, 20, green, .56, 0, 4);
end
dnew(deco_root, tx, ty - 4, 6, 12, Color3.fromRGB(110, 72, 48), .42, 0, 2);
for i = 1, 5 do
local a = (i * 72 - 90) * math.pi / 180;
dseg(deco_root, tx + math.cos(a) * 1, ty - 48 + math.sin(a) * 1,
tx + math.cos(a) * 6, ty - 48 + math.sin(a) * 6, 2, gold, .4);
end
-- Baubles on the tiers, alternating so no two neighbours share a colour.
for i = 1, 7 do
local tier = 1 + (i % 3); local w = 66 - tier * 15;
dnew(deco_root, tx + ((i % 2 == 0) and 1 or -1) * (w * .22),
ty - 12 - (tier - 1) * 15 + ((i % 3) - 1) * 4, 4, 4,
(i % 2 == 0) and red or gold, .34);
end
-- Wreath from leaves only - a ring would need a punched hole over a gradient.
local wx, wy = WW - 46, WH - 46;
for i = 1, 12 do
local a = i * 30 * math.pi / 180;
dnew(deco_root, wx + 20 * math.cos(a), wy + 20 * math.sin(a), 10, 6, green, .62, i * 30, 3);
end
dnew(deco_root, wx, wy - 23, 9, 7, red, .5, 0, 2);
dnew(deco_root, wx, wy - 23, 2, 2, gold, .35);
-- Star above the wreath: five short bars from one centre, which is the closest a rotated-rect
-- primitive gets to a star.
for i = 1, 5 do
local a = (i * 72 - 90) * math.pi / 180;
dseg(deco_root, wx + math.cos(a) * 2, wy - 36 + math.sin(a) * 2,
wx + math.cos(a) * 9, wy - 36 + math.sin(a) * 9, 2, gold, .45);
end
-- Gifts along the bottom-left: box plus a ribbon cross plus a lid band, three of them so the
-- corner reads as a pile rather than as one crate.
local gifts = {{.22, 22, 20, red}, {.30, 16, 15, gold}, {.17, 14, 13, green}};
for i = 1, #gifts do
local gx, gw, gh, gc = WW * gifts[i][1], gifts[i][2], gifts[i][3], gifts[i][4];
-- .8 of the height, not .4: at .4 the boxes were two thirds below the snow line and read as three
-- coloured bars poking out of the drift instead of as a pile of presents.
local gy = WH - gh * .8;
dnew(deco_root, gx, gy, gw, gh, gc, .74, 0, 2);
dnew(deco_root, gx, gy, 2, gh, gold, .55);
dnew(deco_root, gx, gy - gh * .18, gw + 3, 3, gc, .66, 0, 1);
end
end
return out;
end;
-- Default carries NO ornament at any decoration level. It used to have corner brackets and edge
local function roseorn(lv)
return nil;
end;
-- Neon: a HUD. Perspective floor grid, rain streaks, a ring with a needle, and a scanline that
-- breathes. Everything is one accent bar, so nothing here can drift out of the theme.
local function neonorn(lv)
local A = C.act;
local base = WH - 5;
-- Floor grid. Spacing grows quadratically towards the horizon, which is what makes straight lines
-- read as a receding plane instead of as a ladder. Nine rows and sixteen columns is dense enough
-- to look like a mesh; six and twelve read as a ladder with rails.
for i = 1, 9 do
dseg(deco_root, 0, base - i * i * 2.4, WW, base - i * i * 2.4, 1, A, .84);
end
local vx, vy = WW * .5, base - 92;
for i = 0, 15 do
dseg(deco_root, (i / 15) * WW, base, vx, vy, 1, A, .9);
end
-- The horizon itself, one step brighter than the mesh: without it the plane has no edge and the
-- vanishing point floats.
dseg(deco_root, 0, vy, WW, vy, 1, A, .5);
local out = {pulse = {}, spin = {}};
-- Edge ticks down the right side, like a level meter. They are the only static thing on this
-- theme, which is what gives the falling rain something to fall against.
for i = 1, 8 do
dnew(deco_root, WW - 6, 66 + i * 26, (i % 2 == 0) and 9 or 5, 1, A, .72);
end
if lv == "Festive" then
-- Rain: thin vertical bars, each on its own duration so the sheet never pulses as one.
out.rain = {};
for i = 1, 18 do
local x = (i * 149) % math.max(WW - 20, 20) + 10;
local y = (i * 71) % math.max(WH - 40, 20) + 10;
out.rain[#out.rain + 1] = {
f = dnew(deco_root, x, y, 1, 12 + (i % 3) * 5, A, .5), x = x, y = y,
dur = 1.6 + (i % 4) * .5, delay = (i % 5) * .3,
};
end
-- Ring with a needle. A plain ring is rotationally symmetric, so spinning it would be invisible:
-- the needle is the only reason the rotation can be seen at all. The inner ring turns the other
-- way, which is what makes the pair read as a mechanism instead of as one wobbling circle.
local hold = new("Frame", {Name = "__nxdeco", BackgroundTransparency = 1,
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(WW - 54, 56),
Size = UDim2.fromOffset(1, 1), BorderSizePixel = 0, ZIndex = 2, Active = false}, deco_root);
local rg = dnew(hold, 0, 0, 38, 38, A, 1, 0, 19); stroke(rg, A, .5, 1);
dnew(hold, 0, -13, 1, 9, A, .45);
local h2 = new("Frame", {Name = "__nxdeco", BackgroundTransparency = 1,
AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(WW - 54, 56),
Size = UDim2.fromOffset(1, 1), BorderSizePixel = 0, ZIndex = 2, Active = false}, deco_root);
local rg2 = dnew(h2, 0, 0, 18, 18, A, 1, 0, 9); stroke(rg2, A, .62, 1);
dnew(h2, 0, -7, 1, 4, A, .5);
out.spin = {{f = hold, dur = 16, a0 = 0}, {f = h2, dur = 7, a0 = 0, dir = -1}};
-- Two scanlines, at different heights and speeds: one alone reads as a rendering artefact, two
-- read as a sweep.
out.pulse = {
{f = dnew(deco_root, WW * .5, 96, WW - 16, 1, A, .6), dur = 3.6, lo = .6, hi = .93},
{f = dnew(deco_root, WW * .5, WH * .62, WW - 60, 1, A, .8), dur = 2.4, lo = .72, hi = .96, delay = 1.2},
};
-- Sign bars in the top-left corner, breathing out of phase. They are what makes the corner look
-- occupied when the rain happens to be elsewhere.
out.pulse[#out.pulse + 1] = {f = dnew(deco_root, 52, 20, 34, 2, A, .55), dur = 4.2, lo = .5, hi = .9};
out.pulse[#out.pulse + 1] = {f = dnew(deco_root, 52, 27, 20, 2, A, .7), dur = 4.2, lo = .62, hi = .95, delay = .6};
end
return out;
end;
-- Sakura: a branch in the top-left, petals that fall AND turn, and blossoms along the bottom edge.
local function sakuraorn(lv)
local A = C.act;
-- Branches stay ABOVE y=44. The first pass reached y=62 and the twigs landed straight across the
-- "INTERFACE" header - an ornament over a section title reads as a rendering bug, not as a branch.
-- Segments rather than a polygon because a rotated bar is the only primitive available.
dseg(deco_root, -6, 4, 44, 24, 3, A, .82);
dseg(deco_root, 44, 24, 80, 18, 2, A, .82);
dseg(deco_root, 44, 24, 64, 42, 1, A, .82);
dseg(deco_root, 80, 18, 102, 30, 1, A, .82);
dseg(deco_root, 64, 42, 82, 40, 1, A, .82);
-- A mirrored branch in the top-right. One branch alone left that corner empty, and the eye reads
-- an empty corner as a missing ornament rather than as negative space.
dseg(deco_root, WW + 6, 10, WW - 48, 30, 3, A, .86);
dseg(deco_root, WW - 48, 30, WW - 86, 24, 2, A, .86);
dseg(deco_root, WW - 48, 30, WW - 66, 44, 1, A, .86);
dseg(deco_root, WW - 86, 24, WW - 108, 36, 1, A, .86);
-- Buds at the twig tips. Without them the branches are bare lines; with them the silhouette reads
-- as a flowering branch even at 1px.
local buds = {{102, 30}, {82, 40}, {WW - 108, 36}, {WW - 66, 44}, {80, 18}, {WW - 86, 24}};
for i = 1, #buds do
local bx, by = buds[i][1], buds[i][2];
for k = 1, 5 do
local a = k * 72 * math.pi / 180 + i;
dnew(deco_root, bx + math.cos(a) * 4, by + math.sin(a) * 4, 5, 5, A, .56, 0, 2.5);
end
dnew(deco_root, bx, by, 3, 3, A, .3, 0, 1.5);
end
-- A paper lantern hanging from the top edge. It is the one warm, non-petal shape in the theme,
-- which is what stops the whole thing reading as a flat wash of pink.
local lx = WW - 156;
dnew(deco_root, lx, 12, 1, 24, A, .55);
dnew(deco_root, lx, 30, 8, 4, A, .5, 0, 1);
local lb = dnew(deco_root, lx, 42, 14, 20, A, .62, 0, 7);
dnew(deco_root, lx, 36, 9, 3, A, .5, 0, 1);
dnew(deco_root, lx, 48, 9, 2, A, .48, 0, 1);
dnew(deco_root, lx, 52, 9, 2, A, .48, 0, 1);
dnew(deco_root, lx, 56, 1, 7, A, .55);
local out = {petals = {}, spin = {}, pulse = {
{f = lb, dur = 3.4, lo = .5, hi = .78},
}};
if lv == "Festive" then
for i = 1, 18 do
local x = (i * 167) % math.max(WW - 24, 20) + 12;
local y = (i * 103) % math.max(WH - 40, 20) + 14;
local r0 = (i * 37) % 360;
local f = dnew(deco_root, x, y, 7, 4, A, .52, r0, 2);
out.petals[#out.petals + 1] = {f = f, x = x, y = y, dur = 7 + (i % 5) * 1.4, delay = (i % 6) * .7};
out.spin[#out.spin + 1] = {f = f, dur = 9 + (i % 4) * 2.5, a0 = r0};
end
-- Blossoms on the bottom edge, half cut off by the window clip so they read as a hedge.
local bx2 = {.10, .26, .44, .62, .80, .93};
for i = 1, #bx2 do
local x, y = WW * bx2[i], WH - 4;
local s = (i % 2 == 0) and 9 or 7;
for k = 1, 5 do
local a = k * 72 * math.pi / 180;
dnew(deco_root, x + math.cos(a) * s, y + math.sin(a) * s, s + 1, s + 1, A, .58, 0, (s + 1) * .5);
end
dnew(deco_root, x, y, 5, 5, A, .3, 0, 2.5);
end
-- Petals that have already landed: lying flat on the sill, not falling. They are the difference
-- between "petals are falling through the window" and "this is a tree".
for i = 1, 6 do
local x = WW * (.14 + i * .12); local y = WH - 3 - (i % 3) * 2;
dnew(deco_root, x, y, 7, 3, A, .5, (i * 29) % 180, 1.5);
end
-- Pollen: five dots that only brighten, never move. At this opacity they read as dust caught in
-- the light rather than as a second petal layer.
for i = 1, 5 do
out.pulse[#out.pulse + 1] = {
f = dnew(deco_root, 70 + i * 149, 90 + (i % 3) * 130, 2, 2, A, .55),
dur = 3.1 + (i % 3) * .9, lo = .45, hi = .95, delay = i * .5,
};
end
-- A mist band at the bottom, in the accent, fading upwards. It is what makes the hedge sit in
-- something instead of being pasted on the last row of pixels.
local mist = new("Frame", {Name = "__nxdeco", BackgroundColor3 = A, BackgroundTransparency = 0,
Position = UDim2.fromOffset(0, WH - 86), Size = UDim2.fromOffset(WW, 86),
BorderSizePixel = 0, ZIndex = 0, Active = false}, deco_root);
new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, .93)}), }, mist);
end
return out;
end;
local function railorn(tn)
if not sidehold then return; end
-- The Default theme deliberately has NO rail ornament. It used to carry a 45-degree diamond down
if tn == "Rose" then return; end
-- ZIndex 0 keeps the rail ornament behind the tab rows: the rail can hold enough tabs to reach the
-- bottom, and an ornament sitting on top of one would read as a broken icon.
deco_rail = new("Frame", {Name = "__nxdeco", BackgroundTransparency = 1, Size = UDim2.fromOffset(52, 26),
Position = UDim2.new(0, 0, 1, -36), BorderSizePixel = 0, ZIndex = 0, Active = false}, sidehold);
if tn == "Halloween" then
dnew(deco_rail, 26, 16, 18, 15, C.act, .68);
dnew(deco_rail, 26, 6, 3, 7, C.act, .68, 0, 1);
elseif tn == "Christmas" then
dnew(deco_rail, 26, 17, 16, 16, C.act, .68);
dnew(deco_rail, 26, 6, 6, 6, C.act, .68, 0, 1);
dnew(deco_rail, 26, 2, 2, 4, C.act, .68, 0, 1);
elseif tn == "Neon" then
-- A ring with a dot inside, matching the needle-ring in the decoration layer.
local rg = dnew(deco_rail, 26, 13, 15, 15, C.act, 1, 0, 7.5); stroke(rg, C.act, .55, 1);
dnew(deco_rail, 26, 13, 5, 5, C.act, .68, 45, 1);
elseif tn == "Sakura" then
-- Five petals round a core, the same blossom as the bottom hedge, scaled down.
for k = 1, 5 do
local a = k * 72 * math.pi / 180;
dnew(deco_rail, 26 + math.cos(a) * 6, 13 + math.sin(a) * 6, 5, 5, C.act, .62, 0, 2.5);
end
dnew(deco_rail, 26, 13, 4, 4, C.act, .35, 0, 2);
end
end;
-- ---- motion -----------------------------------------------------------------
local deco_gen = 0;
local function dalive(my)
return my == deco_gen and deco_root ~= nil and deco_root.Parent ~= nil and sg.Parent ~= nil; end
-- Each animation is a chain of task.delay, not a while/task.wait loop: one leg is scheduled only
-- when the previous tween is due to land, so there is never more than one pending step per element
-- and the whole thing stops by simply not rescheduling when the theme changes.
local function drift(list)
for i = 1, #list do
local it = list[i]; local my = deco_gen;
local a = UDim2.fromOffset(it.x, it.y);
local b = UDim2.fromOffset(it.x + it.dx, it.y + it.dy);
if it.rev then a, b = b, a; end
pcall(function() it.f.Position = a; end);
local function leg(tob)
if not dalive(my) then return end
anim(it.f, it.dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, {Position = tob and b or a});
task.delay(it.dur, function() leg(not tob); end);
end
leg(true);
end
end
local function bob(it)
local my = deco_gen;
local up = UDim2.fromOffset(it.x, it.y);
local dn = UDim2.fromOffset(it.x, it.y + it.dy);
local t0 = UDim2.new(0, 1, 0, 30); local t1 = UDim2.new(0, 1, 0, 30 + it.dy);
local function leg(down)
if not dalive(my) then return end
anim(it.body, it.dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, {Position = down and dn or up});
anim(it.thread, it.dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, {Size = down and t1 or t0});
task.delay(it.dur, function() leg(not down); end);
end
leg(true);
end
local function snowfall(list)
local top, bot = -10, WH + 10;
for i = 1, #list do
local it = list[i]; local my = deco_gen; local first = true;
local function leg()
if not dalive(my) then return end
-- The first leg starts wherever the flake was drawn, so the window is already snowing on the
-- frame the theme is applied instead of emptying out and refilling.
local from = first and it.y or top; first = false;
pcall(function() it.f.Position = UDim2.fromOffset(it.x, from); end);
local d = math.max(it.dur * ((bot - from) / (bot - top)), .2);
anim(it.f, d, Enum.EasingStyle.Linear, Enum.EasingDirection.Out,
{Position = UDim2.fromOffset(it.x, bot)});
task.delay(d, leg);
end
task.delay(it.delay, leg);
end
end
local function pulse(list)
for i = 1, #list do
local it = list[i]; local my = deco_gen;
-- lo is the MORE visible end (lower transparency), so the first leg brightens.
local lo = it.lo or .35; local hi = it.hi or .92;
local function leg(up)
if not dalive(my) then return end
anim(it.f, it.dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut,
{BackgroundTransparency = up and lo or hi});
task.delay(it.dur, function() leg(not up); end);
end
task.delay(it.delay or 0, function() leg(true); end);
end
end
local function spin(list)
for i = 1, #list do
local it = list[i]; local my = deco_gen; local dir = it.dir or 1;
local function leg()
if not dalive(my) then return end
-- Snap back to the start angle before tweening a full turn. a0 and a0+360 are the same visual
pcall(function() it.f.Rotation = it.a0; end);
anim(it.f, it.dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, {Rotation = it.a0 + dir * 360});
task.delay(it.dur, function() it.a0 = (it.a0 + dir * 360) % 360; leg(); end);
end
leg();
end
end
-- Walking a dot around an ELLIPSE. Rotation cannot do this: Roblox UI has no non-uniform scale, so
local function orbit(list)
local steps = 36;
for i = 1, #list do
local it = list[i]; local my = deco_gen;
local function leg(n)
if not dalive(my) then return end
local a = (n % steps) / steps * math.pi * 2;
anim(it.f, it.dur / steps, Enum.EasingStyle.Linear, Enum.EasingDirection.Out,
{Position = UDim2.fromOffset(it.x + math.cos(a) * it.rx, it.y + math.sin(a) * it.ry)});
task.delay(it.dur / steps, function() leg(n + 1); end);
end
leg(it.phase or 0);
end
end
local function builddeco(lv, tn)
deco_gen += 1;
if deco_root then pcall(function() deco_root:Destroy(); end); deco_root = nil; end
if deco_rail then pcall(function() deco_rail:Destroy(); end); deco_rail = nil; end
if lv == "Off" then return; end
-- ZIndex 2 puts the layer above the cards (default 1) but below tooltips (30), dropdown lists (40)
deco_root = new("Frame", {Name = "__nxdeco", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
BorderSizePixel = 0, ZIndex = 2, Active = false, ClipsDescendants = true}, main);
-- The 1px inset frame belongs to the decorated themes. On Default it would be the only mark on
-- screen, which is exactly the "not actually bare" problem this pass is fixing.
if lv == "Festive" and tn ~= "Rose" then
local inf = new("Frame", {Name = "__nxdeco", BackgroundTransparency = 1, Size = UDim2.new(1, -8, 1, -8),
Position = UDim2.fromOffset(4, 4), BorderSizePixel = 0, ZIndex = 0, Active = false}, deco_root);
corner(inf, 4); stroke(inf, C.act, .84, 1);
end
local am;
if tn == "Halloween" then am = halloween(lv)
elseif tn == "Christmas" then am = christmas(lv)
elseif tn == "Neon" then am = neonorn(lv)
elseif tn == "Sakura" then am = sakuraorn(lv)
else am = roseorn(lv) end
if lv == "Festive" then pcall(railorn, tn); end
-- Motion only where the preview had it: the bats drift, the spider bobs, the flakes fall.
if am then
if am.bats then pcall(drift, am.bats); end
if am.spider then pcall(bob, am.spider); end
if am.flakes then pcall(snowfall, am.flakes); end
if am.rain then pcall(snowfall, am.rain); end
if am.petals then pcall(snowfall, am.petals); end
if am.pulse then pcall(pulse, am.pulse); end
if am.spin then pcall(spin, am.spin); end
if am.orbit then pcall(orbit, am.orbit); end
end
end;
-- ---- theme bar ---------------------------------------------------------------
local topbar;
local function buildtopbar(tn)
if topbar then pcall(function() topbar:Destroy(); end); topbar = nil; end
if tn == "Rose" then return; end
local a = ACCENTS[THEME_ACCENT[tn] or "Rose"] or ACCENTS.Rose;
topbar = new("Frame", {Name = "__nxtop", BackgroundColor3 = a[1], Size = UDim2.new(1, 0, 0, 2),
Position = UDim2.fromOffset(0, 0), BorderSizePixel = 0, ZIndex = 3, Active = false}, main);
new("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, a[1]), ColorSequenceKeypoint.new(.5, a[2]),
ColorSequenceKeypoint.new(1, a[1])}),
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.16, 0),
NumberSequenceKeypoint.new(.84, 0), NumberSequenceKeypoint.new(1, 1)}),
}, topbar);
end;
-- No BlurEffect, on purpose. It was here and it is gone: Lighting is GLOBAL, so "frost the panel"
local function applytheme(tn, an, lv)
if type(tn) ~= "string" or not THEMES[tn] then tn = "Rose"; end
if an == "Theme default" or an == "" then an = nil; end
if an and not ACCENTS[an] then an = nil; end
if lv ~= "Off" and lv ~= "Subtle" and lv ~= "Festive" then lv = "Festive"; end
if tn == curtheme and an == curaccent and lv == curdeco and deco_root then return; end
local newp = mkpal(tn, an); local map = {};
for k, ov in next, C do
local nv = newp[k];
-- type() ~= "number" matters now that the palette also carries radk: indexing a number with .R
-- raises, and the whole switch would die on the first glass-to-glass move.
if nv and type(ov) ~= "number" and ov.R and nv.R then map[ckey(ov)] = nv; end
end
for k, nv in next, newp do C[k] = nv; end
-- These keys are not colours, and `next` skips nil values - so switching AWAY from glass would leave
-- C.trk and C.radk behind from the theme being left. They are assigned explicitly, and that
-- assignment is what lets a plain theme restore every transparency glass touched.
C.trk, C.radk, C.gloss = newp.trk, newp.radk or 1, newp.gloss;
curtheme, curaccent, curdeco = tn, an, lv;
-- lib.theme is a snapshot taken at build time and is what notifications and the mobile buttons read.
lib.theme.act = C.act; lib.theme.acc = C.acc; lib.theme.bg = C.bg; lib.theme.txt = C.txt;
lib.theme.dim = C.dim; lib.theme.line = C.line; lib.theme.elem = C.panel; lib.theme.elem2 = C.panel2;
pcall(recolor, map);
-- recolor() already drove the specular bands: it visits every __nxgloss frame in the tree by name,
-- which is why there is no registry to keep in sync here.
pcall(function()
for _, t2 in ipairs(tabs) do
if t2.ic then
local on = (cur == t2);
t2.ic:Set(on and C.act or C.dim, on and mixc(C.rail, C.act, .12) or C.rail);
end
end
end);
-- Widgets that own a non-palette colour (theme cards, accent chips) repaint themselves here.
pcall(function() for _, f in ipairs(lib.themewatch) do pcall(f); end end);
pcall(buildtopbar, tn);
pcall(builddeco, lv, tn);
end;
lib.applytheme = function()
-- Reads the flags rather than taking arguments: every caller is a widget whose Set() has already
local tn = lib.flags.ui_theme;
if type(tn) ~= "string" or not THEMES[tn] then tn = "Rose"; end
local lv = lib.flags.ui_deco;
if lv ~= "Off" and lv ~= "Subtle" and lv ~= "Festive" then lv = "Festive"; end
local an; if tn == "Rose" then an = lib.flags.ui_accent; end
applytheme(tn, an, lv);
end;
-- ---- window size -------------------------------------------------------------
local BW, BH = w, h;
local function winsize(pc)
pc = tonumber(pc) or 100;
local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720);
local nw = math.floor(BW * pc / 100 + .5); local nh = math.floor(BH * pc / 100 + .5);
-- Same clamp the window opens with, so the slider can never produce a size the constructor would
-- have refused: 640x420 floor, viewport - 40 ceiling.
return math.clamp(nw, 640, math.max(vp.X - 40, 640)), math.clamp(nh, 420, math.max(vp.Y - 40, 420));
end;
function win.fitsize(pc)
return winsize(pc); end;
function win.setsize(nw, nh)
if not main or not main.Parent then return; end
main.Size = UDim2.fromOffset(nw, nh); WW, WH = nw, nh;
if deco_root then pcall(builddeco, curdeco or "Festive", curtheme or "Rose"); end;
end;
function win:Settings()
local t = win:Tab({ Name = "Settings", Icon = "settings" }); local isec = t:Section("Interface"); local gi = isec:Group({ Name = "Window", Side = 1 });
gi:Keybind({
Name = "Hide / Show GUI", Flag = "HideKey",
Default = Enum.KeyCode.RightShift, Mode = "Always",
}); gi:Label("Press the key above to hide or show this menu");
-- Safe Mode: one switch, one key. Both go through the same setter so the key's own on/off stays in
-- step with the row - the same arrangement the keybind list uses.
local smt, smk; local function setsafe(v)
v = v == true;
if lib.flags.SafeMode ~= v then
if smt then smt:Set(v, true) else lib.flags.SafeMode = v; end
end
if smk then smk.on = v; end
if type(lib.ApplySafeMode) == "function" then pcall(lib.ApplySafeMode, v); end
end;
smt = gi:Toggle({ Name = "Safe Mode", Flag = "SafeMode", Default = false, Callback = function(v)
setsafe(v); end });
smk = gi:Keybind({ Name = "Safe Mode Key", Flag = "SafeModeKey", Default = Enum.KeyCode.RightControl, Mode = "Toggle", Callback = function(v)
setsafe(v); end });
-- Published so a config load can put the KEY back in step with the saved flag. LoadCfg restores a
-- keybind silently and never replays its press, so without this the key's own on/off would still be
-- "off" after a profile with Safe Mode already on, and the first press would do nothing.
lib.SafeModeSet = setsafe;
gi:Label("No hub window and no notification while Safe Mode is on");
-- Theme lives on the right column of the same Interface section: it is a window setting, not a
local gt = isec:Group({ Name = "Theme", Side = 2 });
local cards = gt:ThemeCards({ Flag = "ui_theme", Default = "Rose",
Values = {"Rose", "Halloween", "Christmas", "Neon", "Sakura", "Glass"},
Callback = function() lib.applytheme(); end });
-- The accent is yours to pick on Default, and pinned by every other theme. The row is one widget in
local chips = gt:Chips({ Name = "Accent", Flag = "ui_accent", Default = "Rose",
Values = ACCENT_ORDER, Callback = function() lib.applytheme(); end });
gt:Dropdown({ Name = "Decoration", Flag = "ui_deco", Default = "Festive",
Values = {"Off", "Subtle", "Festive"},
Callback = function() lib.applytheme(); end });
-- The cards and the swatch row show colours that are not palette entries, so the generic recolour
-- pass cannot touch them. They re-mark themselves here instead, once applytheme has finished.
lib.themewatch[#lib.themewatch + 1] = function()
local tn = lib.flags.ui_theme;
if type(tn) ~= "string" or not THEMES[tn] then tn = "Rose"; end
cards:Mark(tn);
-- Default is the only theme that opens the accent row. On any other theme the row dims and the lit
-- chip is the theme's own accent, not the stored one - the two can differ, and showing the stored
-- one would imply a choice that does not currently apply.
local open = (tn == "Rose");
-- The stored accent has to be validated HERE as well as in applytheme. applytheme already discards
local stored = lib.flags.ui_accent;
if type(stored) ~= "string" or not ACCENTS[stored] then stored = "Rose"; end
chips:SetLocked(not open);
chips:Mark(open and stored or (THEME_ACCENT[tn] or "Rose"));
end;
gt:Label("Accent is yours on Default; every other theme pins its own");
-- One section, two groups: Profiles keeps the left column and the window size takes the right one,
-- so adding the size control does not push the profile card down a screen. A second
-- t:Section("Configs") would have drawn a second "Configs" heading instead.
local csec = t:Section("Configs"); local g1 = csec:Group({ Name = "Profiles", Side = 1 });
local dd; local function refresh()
dd:SetValues(lib:Configs(), true);
end; local nm = g1:Input({
Name = "Name", Flag = "cfg_name", Default = "", Holder = "config name",
}); nm.nosave = true;
g1:Toggle({ Name = "Auto load on start", Flag = "cfg_auto", Default = true, Callback = function(v)
lib:SetAuto(v and lib.flags.cfg_list or nil); refresh();
end }).nosave = true; dd = g1:Dropdown({
Name = "Config", Flag = "cfg_list", Values = lib:Configs(),
Default = "None", Search = true, Holder = "none",
Callback = function(v)
if lib.flags.cfg_auto ~= false and v and v ~= "None" then
lib:SetAuto(v); refresh();
end
end,
}); dd.nosave = true;
-- Four actions on ONE line, in the order they are used: save, refresh the list, load, delete.
g1:Buttons({
{ Name = "Save As", Primary = true, Callback = function()
local n = tostring(lib.flags.cfg_name or "");
if n == "" then
local sel = lib.flags.cfg_list; if sel and sel ~= "None" then n = tostring(sel) end
end
if n == "" then
return lib:Notify({ Title = "Config", Text = "type a name first" }); end
local ok, err = lib:SaveCfg(n); lib:Notify({ Title = "Config", Text = ok and ("saved " .. n) or tostring(err) });
refresh(); end },
{ Name = "Refresh", Callback = refresh },
{ Name = "Load", Callback = function()
local n = lib.flags.cfg_list; if not n or n == "None" then
return lib:Notify({ Title = "Config", Text = "pick a config first" }); end
local ok, err = lib:LoadCfg(n); lib:Notify({ Title = "Config", Text = ok and ("loaded " .. tostring(n)) or tostring(err) });
refresh(); end },
{ Name = "Delete", Callback = function()
local n = lib.flags.cfg_list; if not n or n == "None" then
return lib:Notify({ Title = "Config", Text = "pick a config first" }); end
if type(delfile) == "function" and lib.cfgd then
pcall(delfile, lib.cfgd .. "/" .. tostring(n) .. ".json"); if lib:AutoName() == n then lib:SetAuto(nil);
end
lib:Notify({ Title = "Config", Text = "deleted " .. tostring(n) }); refresh();
else
lib:Notify({ Title = "Config", Text = "executor cannot delete files" }); end
end },
}); refresh();
-- The window size lives here rather than in Interface because it is a per-profile setting: a phone
local gw = csec:Group({ Name = "Window", Side = 2 });
local wsz = gw:Slider({
Name = "Size", Flag = "ui_winsz", Default = 100, Min = 70, Max = 140, Step = 1,
Format = function(v)
-- No spaces around the multiplication sign: the value label is 62px wide, and the widest pair
-- this can produce ("1240×680") only clears that at 11px when it is written tight.
local a, b = win.fitsize(v); return a .. "×" .. b; end,
Callback = function(v)
local a, b = win.fitsize(v); win.setsize(a, b); end,
});
gw:Buttons({ { Name = "Reset", Callback = function() wsz:Set(100); end } });
-- A widget restores its flag silently at build time (no callback), so the stored size has to be
-- applied once by hand or the window opens at 900x600 whatever the profile says.
do local a, b = win.fitsize(wsz:Get()); win.setsize(a, b); end
return t; end;
-- GUI toggle button (hamburger). On phones a 44px touch target is too small for a finger
-- and easy to miss when tapping repeatedly, so we grow it to 56px plus extra margin. On PC we keep 44px to stay compact.
-- This button only shows when: (a) the device has touch, OR (b) the user turns on "Mobile GUI Button".
local touchdev = uis.TouchEnabled == true;
local fbsz = touchdev and 56 or 44;
local fbleft = touchdev and 22 or 16;
local fb = new("TextButton", {
Name = "OpenBtn", AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(fbleft, fbleft),
Size = UDim2.fromOffset(fbsz, fbsz), BackgroundColor3 = C.panel, Text = "",
BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 5,
}, sg); corner(fb, fbsz * .5);
stroke(fb, C.line, 0.5); for i = 0, 2 do
new("Frame", {
BackgroundColor3 = C.txt, BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5),
Position = UDim2.new(.5, 0, .5, (i - 1) * 7), Size = UDim2.new(0, 16, 0, 2),
}, fb); end
-- Show/hide animation. UIScale gives the pop, GroupTransparency the fade. They are two tweens on
local msc = new("UIScale", { Scale = 1 }, main);
local mopen, mgen = true, 0;
local function setwin(on)
mgen = mgen + 1; local mygen = mgen;
-- The keybind hint lives on the ScreenGui, not inside the window, so hiding the window would leave
-- it floating over the game. Any window state change clears it.
kbhide();
if on then
main.Visible = true;
if CANFADE then pcall(function() main.GroupTransparency = 1; end); end
msc.Scale = .9; anim(msc, .24, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 });
if CANFADE then anim(main, .24, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { GroupTransparency = 0 }); end
else
anim(msc, .16, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = .9 });
if CANFADE then anim(main, .16, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { GroupTransparency = 1 }); end
task.delay(.18, function()
if mgen ~= mygen then return; end
main.Visible = false; msc.Scale = 1;
if CANFADE then pcall(function() main.GroupTransparency = 0; end); end
end);
end
lib.gui = on; if not on then closepop(); end
end; local function togglewin()
mopen = not mopen; setwin(mopen);
end; hidefn = togglewin;
-- Apply the button according to device mode + user option. Returns true if the button is shown.
local function applyfb()
local on = touchdev or lib.flags.MobileGuiBtn == true;
fb.Visible = on; return on;
end; lib.ApplyOpenBtn = applyfb;
if lib.flags.HideKey == nil then lib.flags.HideKey = Enum.KeyCode.RightShift; end
-- Connect only ONE event: Activated already covers both mouse and touch; connecting MouseButton1Click as well
-- would make togglewin() run twice per click -> the window would flash open-then-closed instantly.
ut.add(fb.Activated:Connect(togglewin));
applyfb(); lib.gui = true;
if self.cfgd then
local moved = migratecfg(self.cfgd); if moved > 0 then
task.delay(1, function()
lib:Notify({ Title = "Configs", Text = moved .. " configs moved from " .. OLDDIR, Time = 8 }); end);
end
end
return win; end;
local nhold = new("Frame", {
BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -14, 0, 14), Size = UDim2.new(0, 288, 1, -28),
}, sg); vlist(nhold, 7);
-- ---- Safe Mode ---------------------------------------------------------------
-- A VISIBILITY gate, not an off switch: every feature keeps running, the hub just stops drawing
-- itself. 'sg' carries the window, the floating button, the keybind hint and the notifications -
-- they are all its children - so one Enabled flip covers them. The remaining surfaces the hub owns
-- sit in ScreenGuis of their own, hence the name set below.
local safenames = {};
local function safename(n)
if type(n) == "string" and n ~= "" then safenames[n] = true; end
end; safename((BRAND and BRAND.Tag or "hub") .. "_ui");
safename((BRAND and BRAND.Tag or "hub") .. "_acovl");
safename((BRAND and BRAND.Tag or "hub") .. "_esp");
safename((BRAND and BRAND.Tag or "hub") .. "_kblist");
safename("mbt"); safename("vv");
function lib.ApplySafeMode(on)
on = on == true;
-- Anything already on screen is torn down on the way in; a stale toast would defeat the point.
if on and nhold then
local chs = nhold:GetChildren();
for i = #chs, 1, -1 do
local ch = chs[i];
if ch and ch:IsA("GuiObject") then pcall(function() ch:Destroy(); end); end
end
end
local hosts = {};
pcall(function() local h = gethui and gethui() or nil; if h then hosts[#hosts + 1] = h; end; end);
pcall(function() hosts[#hosts + 1] = game:GetService("CoreGui"); end);
pcall(function() local pg = sv and sv.lp and sv.lp:FindFirstChildOfClass("PlayerGui"); if pg then hosts[#hosts + 1] = pg; end; end);
for _, host in ipairs(hosts) do
for _, c in ipairs(host:GetChildren()) do
if c:IsA("ScreenGui") and safenames[c.Name] then c.Enabled = not on; end
end
end
end;
function lib:Notify(o)
if lib.flags.SafeMode == true then return; end
o = o or {}; local f = new("Frame", {
BackgroundColor3 = C.panel2, Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, LayoutOrder = 7,
}, nhold); corner(f, 4);
stroke(f, C.line, 0.4); new("Frame", {
BackgroundColor3 = C.act, Size = UDim2.new(0, 2, 1, 0), BorderSizePixel = 0,
}, f); local body = new("Frame", {
BackgroundTransparency = 1, Position = UDim2.fromOffset(2, 0),
Size = UDim2.new(1, -2, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
}, f); pad(body, 8, 11);
vlist(body, 3); local hd = new("Frame", {
BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 15), BorderSizePixel = 0,
}, body); local nd = new("Frame", {
BackgroundColor3 = C.act, AnchorPoint = Vector2.new(0, .5),
Position = UDim2.new(0, 0, .5, 0), Size = UDim2.fromOffset(5, 5), BorderSizePixel = 0,
}, hd); corner(nd, 3); txt({
Text = tostring(o.Title or "Notice"), Font = Enum.Font.GothamBold, TextSize = 12,
Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -11, 1, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
}, hd); txt({
Text = tostring(o.Text or ""), TextColor3 = C.dim, TextSize = 11,
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
}, body); task.delay(tonumber(o.Time) or 4, function() pcall(function() f:Destroy();
end); end);
end; local function enc(v)
local t = typeof(v); if t == "Color3" then return { __k = "c", v = { v.R, v.G, v.B } };
end
if t == "EnumItem" then return { __k = "e", v = v.Name }; end
if t == "table" then
local r = {}; for i, x in next, v do r[i] = enc(x);
end
return { __k = "t", v = r }; end
if t == "boolean" or t == "number" or t == "string" then return v; end
return nil; end;
local function dec(v)
if type(v) ~= "table" then return v; end
local k = v.__k; if k == "c" then return Color3.new(v.v[1], v.v[2], v.v[3]);
end
if k == "e" then
local n = tostring(v.v); return str2enum(n) or n;
end
if k == "t" then
local r = {}; for i, x in next, v.v do r[i] = dec(x);
end
return r; end
return v; end;
local function cfgpath(n) return (lib.cfgd and (lib.cfgd .. "/") or "") .. n .. ".json"; end;
local function autopath() return (lib.cfgd and (lib.cfgd .. "/") or "") .. "autoload.txt"; end;
function lib:SetAuto(n)
self.autoname = nil; if type(n) == "string" and n ~= "" and n ~= "None" then self.autoname = n end
if type(writefile) ~= "function" or not self.cfgd then return end
pcall(function()
if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(self.cfgd) then
makefolder(self.cfgd); end
writefile(autopath(), self.autoname or ""); end);
end; function lib:AutoName()
if self.autoname ~= nil then return self.autoname end
if type(readfile) ~= "function" or type(isfile) ~= "function" or not self.cfgd then return nil end
local ok, has = pcall(isfile, autopath()); if not (ok and has) then return nil end
local ok2, v = pcall(readfile, autopath()); if ok2 and type(v) == "string" then
v = v:gsub("%s+$", ""); if v ~= "" and v ~= "None" then
self.autoname = v; return v;
end
end
return nil; end;
function lib:SaveCfg(n)
n = tostring(n or self.cfgname or "Default"); if n == "" then return false, "no name" end
if type(writefile) ~= "function" then return false, "no file access" end
self.cfgname = n; local ok, err = pcall(function()
if self.cfgd and type(isfolder) == "function" and not isfolder(self.cfgd) and type(makefolder) == "function" then
makefolder(self.cfgd); end
local d = {}; for flag, o2 in next, self.opts do
if flag and type(o2) == "table" and not o2.nosave then
local v = self.flags[flag]; if v ~= nil then d[flag] = enc(v);
end
end
end
writefile(cfgpath(n), ctx.svc.http:JSONEncode(d)); end);
if ok and self.cfgd and self.flags.cfg_auto ~= false then self:SetAuto(n); end
return ok, err; end;
function lib:LoadCfg(n)
n = tostring(n or ""); if type(readfile) ~= "function" or not self.cfgd then return false, "no file access" end
local p = cfgpath(n); if type(isfile) == "function" and not isfile(p) then return false, "not found" end
self.loading = true; local ok, err = pcall(function()
local d = ctx.svc.http:JSONDecode(readfile(p)); if type(d) ~= "table" then return end
self.cfgname = n; local apply = {};
for flag, v in next, d do
local o2 = self.opts[flag]; local val = dec(v);
if type(o2) == "table" and type(o2.Set) == "function" then
apply[#apply + 1] = { o2, val }; pcall(function() o2:Set(val, true, true) end);
else
self.flags[flag] = val; end
end
-- Both passes are 'instant'. A restored profile is not a person flipping a switch, so letting the
-- widgets animate here would slide a whole page of toggles one by one every time a config loads.
-- The second pass fires callbacks so toggles can re-arm themselves - but NEVER for a keybind. A
-- keybind is not a setting, it is an action: its callback means "the key went down", and the value
-- being replayed is the KEY ITSELF (an EnumItem, always truthy), not a press. Firing it turned every
-- saved bind into a phantom press on injection: "Side Dash Key" fired the dash the moment the script
-- loaded, "Projection Breaker Key" fired the move, "BF locked Target" pressed the lock. Restore the
-- key, never the press.
for i = 1, #apply do
local o2, val = apply[i][1], apply[i][2];
local silent = (o2.t == "keybind");
pcall(function() o2:Set(val, silent, true) end);
end
end); self.loading = false;
self.tpend = false; pcall(self.Apply, self);
return ok, err; end;
function lib.LoadAuto(self)
if self.flags and self.flags.cfg_auto == false then return end
if type(readfile) ~= "function" or not self.cfgd or type(isfile) ~= "function" then return end
local n = self:AutoName(); if n then pcall(self.LoadCfg, self, n);
end
end; function lib:Configs()
local out = {}; if type(listfiles) == "function" and self.cfgd and type(isfolder) == "function" and isfolder(self.cfgd) then
for _, f in listfiles(self.cfgd) do
local n = tostring(f):match("([^/\\]+)%.json$"); if n then out[#out + 1] = n;
end
end
end
table.sort(out); return out;
end; function lib:Count()
local n = 0; for _, v in next, self.flags do
if v == true then n += 1; end
end
return tostring(n); end;
function lib:Index()
-- Loi that trong console: ":10515: attempt to call a nil value", ba lan lien tiep, roi vao dung dong
-- `for _, e in ipairs(t.entries)` cua ham nay. Bien the duy nhat co the xay ra la mot phan tu trong
-- `tabs` khong phai tab (bi chen boi duong khac) hoac mot tab thieu `entries` - ca hai deu lam hong
-- CA danh sach cau hinh chu khong rieng gi. Vong lap so thay cho ipairs: khong con phep goi nao de
-- "call a nil value", va mot tab hong chi bi bo qua thay vi keo sap ca ham.
local out = {};
for _, t in ipairs(tabs) do
local en = type(t) == "table" and t.entries or nil;
if type(en) ~= "table" then
if not lib.idxwarn then lib.idxwarn = true;
if type(warn) == "function" then warn("[UI] Index: bo qua mot tab khong co entries (" .. tostring(type(t) == "table" and t.name or t) .. ")"); end; end
else
for i = 1, #en do out[#out + 1] = { it = en[i], tab = t }; end; end
end
return out; end;
function lib.Apply(self)
local cl = self.opts and self.opts.cfg_list; if type(cl) == "table" and type(cl.SetValues) == "function" then
pcall(cl.SetValues, cl, self:Configs(), true); end
-- Re-apply the GUI toggle button state after loading a config: if the user turned the button off
-- and saved it, it must not show up again by itself.
if type(lib.ApplyOpenBtn) == "function" then pcall(lib.ApplyOpenBtn); end;
-- Safe Mode is a saved flag like any other, so a loaded profile has to put the screen back the way
-- it says. SafeModeSet also re-arms the keybind's own on/off; the bare applier is the fallback for a
-- profile that carries the flag with no live widget behind it.
if type(lib.SafeModeSet) == "function" then pcall(lib.SafeModeSet, self.flags.SafeMode == true);
elseif type(lib.ApplySafeMode) == "function" then pcall(lib.ApplySafeMode, self.flags.SafeMode == true); end;
-- A config carries its own ui_theme / ui_accent / ui_deco, so loading one has to repaint. This is a
-- no-op when the theme did not change, which is the common case. ui_accent only takes effect when
-- the loaded theme is Default; on any other theme applytheme overrides it with the theme's own hue.
if type(lib.applytheme) == "function" then pcall(lib.applytheme); end;
if ctx.mobile and type(ctx.mobile.sync) == "function" then
pcall(ctx.mobile.sync); end
end; function lib.Unload()
pcall(function() sg:Destroy(); end);
end;
-- Anti trung keybind: tra ve keybind khac dang giu cung phim nay, hoac nil.
local function kbdup(me, k)
if not k then return nil; end
for _, o in ipairs(lib.kbs) do
if o ~= me and type(o) == "table" then
local v = (o.f and lib.flags[o.f]) or (o.bind and o.bind.v);
local same = (typeof(v) == "EnumItem" and v == k) or (type(v) == "string" and v == k.Name);
if same then return o end
end
end
return nil; end;
ut.add(uis.InputBegan:Connect(function(io)
if capture and io.UserInputType == Enum.UserInputType.Keyboard then
local o, k = capture, io.KeyCode;
-- Escape backs out of the capture instead of becoming the bind. It cannot be a useful bind (Roblox
if k == Enum.KeyCode.Escape then
capture = nil; kbhide();
if type(o.cancel) == "function" then pcall(o.cancel, o); end; return;
end
capture = nil; kbhide();
-- Backspace clears the bind, every other key becomes the bind. This used to read
if k == Enum.KeyCode.Backspace then k = nil; end;
-- Mot phim chi duoc giu MOT chuc nang. Truoc day bind trung van ghi de va ca hai cung chay, roi
-- nguoi dung khong hieu vi sao bam mot phim lai bat hai thu.
local d = kbdup(o, k);
if d then
-- `note` is a local of the NEXT module (_M31), declared three thousand lines below this handler, so
-- from here it was a nil global: pressing a key that was already bound threw "attempt to call a nil
-- value" instead of telling the player why the bind was refused. Call the notifier the hub actually
-- has in scope, and pcall it - a notification must never be able to break key capture.
pcall(lib.Notify, lib, { Title = "Keybind", Icon = "keyboard", Time = 5,
Text = (k.Name or "?") .. " is already bound to " .. tostring(d.nm or "another feature") });
if type(o.cancel) == "function" then pcall(o.cancel, o); end
return;
end
o:Set(k, true); return;
end
-- Right click abandons a capture without touching the bind, which is the one thing a left click
if capture and io.UserInputType == Enum.UserInputType.MouseButton2 then
local o = capture; capture = nil; kbhide();
if type(o.cancel) == "function" then pcall(o.cancel, o); end;
return;
end
if uis:GetFocusedTextBox() then return; end
if hidefn and keymatch(lib.flags.HideKey, io) then hidefn(); return;
end
for _, o in ipairs(lib.kbs) do
if type(o) == "table" and not o.inert
and (not o.gate or lib.flags[o.gate] == true) then
local bound = o.flag and lib.flags[o.flag] or o.bind.v; if keymatch(bound, io) then
if o.owner then
o.owner:Set(not (o.owner.flag and lib.flags[o.owner.flag] == true)); elseif o.mode == "Hold" then
if not o.on then o.on = true; fire(o.cb, true);
end
elseif o.mode == "Always" then
fire(o.cb, true); else
o.on = not o.on; fire(o.cb, o.on);
end
end
end
end
end)); ut.add(uis.InputEnded:Connect(function(io)
if io.UserInputType ~= Enum.UserInputType.Keyboard then return; end
for _, o in ipairs(lib.kbs) do
if type(o) == "table" and o.mode == "Hold" and o.on then
local bound = o.flag and lib.flags[o.flag] or o.bind.v; if keymatch(bound, io) then
o.on = false; fire(o.cb, false);
end
end
end
end)); return lib;
end;
