--!nonstrict
-- Autocomprobacion del bloque (sin noctalia ni ui de verdad):
--   luajit escritorio/test.luau    (desde la raiz del repo)

local DIR = "escritorio"

local count = 0

local function eq(actual, expected, message)
  count = count + 1
  if actual ~= expected then
    error(string.format("%s: %s ~= %s", message, tostring(actual), tostring(expected)), 2)
  end
end

local function load(path)
  return assert(loadfile(path))()
end

local function read(path)
  local file = assert(io.open(path, "r"))
  local raw = file:read("*a")
  file:close()
  return raw
end

local desktop = load(DIR .. "/lib/desktop.luau")

-- ── user-dirs.dirs ──────────────────────────────────────────────────────────

eq(desktop.parseUserDirs(nil), nil, "sin archivo")
eq(desktop.parseUserDirs("# comentario\nXDG_DESKTOP_DIR=\"$HOME/Escritorio\"\n"),
  "~/Escritorio", "$HOME se vuelve ~")
eq(desktop.parseUserDirs("XDG_DOWNLOAD_DIR=\"$HOME/Descargas\"\nXDG_DESKTOP_DIR=\"$HOME/Mi Escritorio\""),
  "~/Mi Escritorio", "solo la primera XDG_DESKTOP_DIR, con espacios")
eq(desktop.parseUserDirs('XDG_DESKTOP_DIR="/srv/escritorio"'), "/srv/escritorio", "ruta absoluta intacta")
eq(desktop.parseUserDirs('XDG_DESKTOP_DIR=""'), nil, "valor vacio se ignora")

-- ── .desktop ────────────────────────────────────────────────────────────────

local FORTNITE = [==[
[Desktop Entry]
Type=Application
Version=1.0
Name=Fortnite
Exec=env VKD3D_DISABLE_EXTENSIONS=VK_NV_raw_access_chains "/home/u/Applications/EpicGamesLauncher.AppImage" "com.epicgames.launcher://apps/fn:4fe75bbc5a674f4f9b356b5c90567da5:Fortnite?action=launch"
Icon=/home/u/.local/share/com.epicgames.eglv2/shortcut-icons/0d5d520074ffd7aa.png
Terminal=false
Categories=Game;
X-Epic-Games-Launcher-Link=com.epicgames.launcher://apps/fn:4fe75bbc5a674f4f9b356b5c90567da5:Fortnite?action=launch
]==]

local f = desktop.parseDesktopEntry(FORTNITE, "es")
eq(f.name, "Fortnite", "nombre de Fortnite")
eq(f.terminal, false, "Terminal=false")
eq(f.hidden, false, "Hidden por defecto false")
eq(f.icon, "/home/u/.local/share/com.epicgames.eglv2/shortcut-icons/0d5d520074ffd7aa.png", "Icon")
eq(desktop.launchCommand(f),
  'env VKD3D_DISABLE_EXTENSIONS=VK_NV_raw_access_chains "/home/u/Applications/EpicGamesLauncher.AppImage" "com.epicgames.launcher://apps/fn:4fe75bbc5a674f4f9b356b5c90567da5:Fortnite?action=launch"',
  "Exec de Fortnite intacto (comillas y = dentro del valor)")

local LOCALIZED = [==[
# comentario
[Desktop Entry]
Type=Application
Name=Files
Name[es]=Archivos
Name[es_MX]=Archivos MX
Exec=nautilus --new-window %U
Icon=folder
Terminal=false

[Desktop Action new]
Name=Nueva ventana
Exec=nautilus %u
]==]

local l = desktop.parseDesktopEntry(LOCALIZED, "es_MX")
eq(l.name, "Archivos MX", "Name[es_MX] exacto")
local l2 = desktop.parseDesktopEntry(LOCALIZED, "es")
eq(l2.name, "Archivos", "Name[es] cuando el locale es es")
local l3 = desktop.parseDesktopEntry(LOCALIZED, "en")
eq(l3.name, "Files", "Name base cuando no hay traduccion")
eq(desktop.launchCommand(l2), "nautilus --new-window", "%U se va")

local localizedPt = desktop.parseDesktopEntry(
  "[Desktop Entry]\nType=Application\nName=Files\nName[pt]=Arquivos PT\nName[pt_BR]=Arquivos BR\nExec=true\n", "pt-BR")
eq(localizedPt.name, "Arquivos BR", "Name[pt_BR] con codigo pt-BR (guion a guion bajo)")
local localizedDe = desktop.parseDesktopEntry(
  "[Desktop Entry]\nType=Application\nName=Dateien\nExec=true\n", "de")
eq(localizedDe.name, "Dateien", "Name sin traduccion: queda el base")

local LINK = "[Desktop Entry]\nType=Link\nName=Web\nURL=https://example.org\nIcon=web-browser\n"
local k = desktop.parseDesktopEntry(LINK, "es")
eq(k.type, "Link", "Type=Link")
eq(k.url, "https://example.org", "URL de Link")
eq(k.exec, nil, "Link sin Exec")

local HIDDEN = "[Desktop Entry]\nType=Application\nName=Oculto\nExec=true\nHidden=true\nNoDisplay=true\n"
local h = desktop.parseDesktopEntry(HIDDEN, "es")
eq(h.hidden, true, "Hidden=true")
eq(h.nodisplay, true, "NoDisplay=true")

local TERM = "[Desktop Entry]\nType=Application\nName=Terminal\nExec=htop\nTerminal=true\nPath=/home/u/Proyectos\n"
local t = desktop.parseDesktopEntry(TERM, "es")
eq(t.terminal, true, "Terminal=true")
eq(t.path, "/home/u/Proyectos", "Path")
eq(desktop.launchCommand(t), "cd '/home/u/Proyectos' && htop", "cd previo con comillas")

eq(desktop.parseDesktopEntry("", "es"), nil, "archivo vacio")
eq(desktop.parseDesktopEntry("[Otro]\nName=X\n", "es"), nil, "sin [Desktop Entry]")

-- ── codigos de campo ────────────────────────────────────────────────────────

eq(desktop.stripFieldCodes("app %f"), "app", "%f")
eq(desktop.stripFieldCodes("app %F %u %U"), "app", "varios codigos")
eq(desktop.stripFieldCodes("echo 100%%"), "echo 100%", "%% literal")
eq(desktop.stripFieldCodes("app %i --x"), "app  --x", "%i se va")
eq(desktop.stripFieldCodes('"/opt/app" %U   '), '"/opt/app"', "espacios finales sobran")
eq(desktop.stripFieldCodes("app @@u @@"), "app", "resto de flatpak")
eq(desktop.launchCommand({}), nil, "sin Exec no hay comando")
eq(desktop.launchCommand({ exec = "%U" }), nil, "Exec que solo era un codigo queda vacio")

-- ── comillas y orden ────────────────────────────────────────────────────────

eq(desktop.shellQuote("it's a test"), "'it'\\''s a test'", "comilla simple")

local sorted = {
  { label = "Outlast" },
  { label = "Concat" },
  { label = "atk hub" },
  { label = "Rocket League®" },
  { label = "Fortnite" },
}
desktop.sortItems(sorted)
local order = {}
for _, item in ipairs(sorted) do
  order[#order + 1] = item.label
end
eq(table.concat(order, "|"), "atk hub|Concat|Fortnite|Outlast|Rocket League®", "alfabetico sin mayusculas")

eq(desktop.extension("foto.PNG"), "png", "extension en minusculas")
eq(desktop.extension("carpeta"), "", "sin extension")
eq(desktop.extension(".oculto"), "oculto", "punto inicial")

-- ── resolver el acceso de un bloque ─────────────────────────────────────────
-- Misma forma que arma icons.luau: `file` = nombre en disco, `label` = visible.

local ESCR = "/home/u/Escritorio"
local available = {
  { file = "brave-mhjpomocnjdkdgnfpnpgknjpecdjigic-Default.desktop", label = "ATK HUB", path = ESCR .. "/brave-mhjpomocnjdkdgnfpnpgknjpecdjigic-Default.desktop" },
  { file = "Concat", label = "Concat", path = ESCR .. "/Concat" },
  { file = "Fortnite.desktop", label = "Fortnite", path = ESCR .. "/Fortnite.desktop" },
  { file = "Outlast.desktop", label = "Outlast", path = ESCR .. "/Outlast.desktop" },
  { file = "Rocket League®.desktop", label = "Rocket League®", path = ESCR .. "/Rocket League®.desktop" },
}

local function picked(target)
  local item, why = desktop.resolveTarget(available, target)
  return item and item.label or nil, why
end

eq(picked("Fortnite.desktop"), "Fortnite", "nombre de archivo exacto")
eq(picked("fortnite.DESKTOP"), "Fortnite", "nombre de archivo sin distinguir mayusculas")
eq(picked("Concat"), "Concat", "carpeta por su nombre")
eq(picked("ATK HUB"), "ATK HUB", "nombre visible (el archivo se llama brave-...)")
eq(picked("Rocket League®"), "Rocket League®", "nombre visible con simbolo")
eq(picked("atk"), "ATK HUB", "trozo unico del nombre visible")
eq(picked("Fort"), "Fortnite", "trozo unico del nombre de archivo")
eq(picked(ESCR .. "/Outlast.desktop"), "Outlast", "ruta absoluta")
eq(picked("~/Escritorio/Outlast.desktop"), nil, "ruta con ~ no es absoluta: no resuelve")
eq(picked(""), nil, "vacio = sin acceso elegido")
eq(picked("no existe"), nil, "ausente")

local ambiguous, whyAmbiguous = picked("o")
eq(ambiguous, nil, "trozo compartido no elige")
eq(whyAmbiguous, "ambiguo", "se avisa que es ambiguo")

-- ── Traducciones ────────────────────────────────────────────────────────────
-- Mismo juego de claves en los dos idiomas, y ninguna clave que el bloque use o
-- que su manifiesto declare sin texto: un typo se ve en el log, no en el GUI.

local PREFIXES = { ui = true, settings = true }
local FILES = { luau = true, toml = true, json = true }

local function keysOf(path)
  local out = {}
  for key in read(path):gmatch('"([%w%._]+)"%s*:') do
    out[key] = true
  end
  return out
end

local function translationFiles()
  local files = {}
  local pipe = assert(io.popen("ls " .. DIR .. "/translations 2>/dev/null"))
  for name in pipe:lines() do
    if name:match("%.json$") then
      files[#files + 1] = name
    end
  end
  pipe:close()
  table.sort(files)
  return files
end

local FILES_AVAILABLE = translationFiles()
eq(#FILES_AVAILABLE >= 10, true, "hay archivos de traduccion")

local english = keysOf(DIR .. "/translations/en.json")
local total = 0
for key in pairs(english) do
  total = total + 1
end
eq(total > 5, true, "el catalogo de textos no se ha vaciado")

-- Todos los idiomas declaran exactamente las mismas claves que en.json: uno
-- a medias muestra el texto en ingles a la mitad y nadie lo nota.
for _, file in ipairs(FILES_AVAILABLE) do
  local keys = keysOf(DIR .. "/translations/" .. file)
  for key in pairs(english) do
    eq(keys[key], true, file .. " tiene " .. key)
  end
  for key in pairs(keys) do
    eq(english[key], true, "en.json tiene " .. key .. " (sobra en " .. file .. ")")
  end
end

local SOURCES = { DIR .. "/plugin.toml", DIR .. "/icons.luau", DIR .. "/lib/desktop.luau" }
local used = {}
for _, path in ipairs(SOURCES) do
  for key in read(path):gmatch('"([%a]+%.[%w%._]+)"') do
    if PREFIXES[key:match("^(%a+)%.")] and not FILES[key:match("%.(%a+)$")] then
      used[key] = true
    end
  end
end

local referenced = 0
for key in pairs(used) do
  referenced = referenced + 1
  eq(english[key], true, "en.json tiene la clave usada " .. key)
end
eq(referenced > 3, true, "se han encontrado las claves del bloque")

-- Claves del manifiesto: cada label_key / description_key tiene texto.
for key in read(DIR .. "/plugin.toml"):gmatch('label_key%s*=%s*"([^"]+)"') do
  eq(english[key], true, "en.json tiene " .. key .. " (manifiesto)")
end
for key in read(DIR .. "/plugin.toml"):gmatch('description_key%s*=%s*"([^"]+)"') do
  eq(english[key], true, "en.json tiene " .. key .. " (manifiesto)")
end

print(string.format("ok — %d comprobaciones", count))
