--!nonstrict
-- icons.luau — bloque de escritorio: los accesos directos de ~/Escritorio.
--
-- Lee la carpeta (XDG_DESKTOP_DIR, con ~/Escritorio de respaldo), pinta un
-- icono por entrada y la lanza al clic:
--   * .desktop de tipo Application -> su Exec (lo manda al terminal si Terminal=true)
--   * .desktop de tipo Link        -> su URL con xdg-open
--   * carpeta                      -> xdg-open
--   * archivo suelto               -> xdg-open
-- No crea ni modifica nada en la carpeta: solo la lee.

local desktop = require("./lib/desktop.luau")

local settings = {
  columns = math.max(1, math.floor(tonumber(noctalia.getConfig("columns")) or 1)),
  icon = math.max(16, math.floor(tonumber(noctalia.getConfig("icon_size")) or 48)),
  names = noctalia.getConfig("show_names") ~= false,
  background = noctalia.getConfig("background") == true,
  lang = noctalia.getSetting("shell.lang") or "",
  onSurface = noctalia.getColor("on_surface") or "#ffffff",
}

local REFRESH_MS = 3000
local FALLBACK_DIR = "~/Escritorio"

-- Nombre de icono de tema para archivos sueltos sin .desktop.
local EXT_ICONS = {
  txt = "text-x-generic", md = "text-markdown", pdf = "application-pdf",
  png = "image-x-generic", jpg = "image-x-generic", jpeg = "image-x-generic",
  webp = "image-x-generic", svg = "image-x-generic", gif = "image-x-generic",
  mp3 = "audio-x-generic", flac = "audio-x-generic", ogg = "audio-x-generic",
  mp4 = "video-x-generic", mkv = "video-x-generic", webm = "video-x-generic",
  zip = "application-zip", ["7z"] = "application-zip", tar = "application-x-tar",
  gz = "application-x-compressed-tar", xz = "application-x-compressed-tar",
  sh = "text-x-script", py = "text-x-python", js = "text-x-javascript",
  html = "text-html", json = "application-json",
}

local iconCache = {}
local lastSignature = nil

local function tr(key)
  return noctalia.tr(key)
end

local function desktopDir()
  local raw = noctalia.readFile("~/.config/user-dirs.dirs")
  local dir = desktop.parseUserDirs(raw)
  if not dir or dir == "" then
    return FALLBACK_DIR
  end
  return dir
end

-- El cache evita resolver el icono (que recorre el tema en disco) en cada refresco.
local function resolveIcon(iconName, px)
  if not iconName or iconName == "" then
    return nil
  end
  local key = tostring(iconName) .. "@" .. tostring(px)
  local cached = iconCache[key]
  if cached ~= nil then
    return cached or nil
  end
  local path = noctalia.appIconPath(iconName, px)
  iconCache[key] = path or false
  return path
end

local function readItems(dir)
  local names = noctalia.listDir(dir)
  if not names then
    return nil
  end
  table.sort(names)

  local items = {}
  local signature = { dir }

  for _, name in ipairs(names) do
    if name:sub(1, 1) ~= "." then -- ocultos fuera
      local full = dir:gsub("/+$", "") .. "/" .. name
      -- Una carpeta se reconoce porque listDir la abre; readFile sobre un
      -- directorio no es de fiar (devuelve cadena vacia en algunos casos y
      -- la carpeta acababa pintada como archivo).
      local isDir = noctalia.listDir(full) ~= nil
      local content = nil
      if not isDir then
        content = noctalia.readFile(full)
      end

      if isDir or content == nil then
        items[#items + 1] = {
          key = "d:" .. name,
          kind = "folder",
          label = name,
          icon = resolveIcon("folder", settings.icon),
          path = full,
        }
        signature[#signature + 1] = "d:" .. name
      elseif name:match("%.desktop$") then
        local entry = desktop.parseDesktopEntry(content, settings.lang)
        if entry and not entry.hidden and not entry.nodisplay
          and entry.name and entry.name ~= "" then
          local kind = nil
          if entry.type == nil or entry.type == "Application" then
            if entry.exec and entry.exec ~= "" then
              kind = "app"
            end
          elseif entry.type == "Link" and entry.url and entry.url ~= "" then
            kind = "link"
          end
          if kind then
            items[#items + 1] = {
              key = "a:" .. name,
              kind = kind,
              label = entry.name,
              icon = resolveIcon(entry.icon or "application-x-executable", settings.icon),
              path = full,
              entry = entry,
            }
            signature[#signature + 1] = "a:" .. name .. ":" .. content
          end
        end
      else
        local ext = desktop.extension(name)
        items[#items + 1] = {
          key = "f:" .. name,
          kind = "file",
          label = name,
          icon = resolveIcon(EXT_ICONS[ext] or "text-x-generic", settings.icon),
          path = full,
        }
        signature[#signature + 1] = "f:" .. name
      end
    end
  end

  desktop.sortItems(items)
  return items, table.concat(signature, "\n")
end

local function launch(item)
  if item.kind == "folder" or item.kind == "file" then
    noctalia.runAsync({ "xdg-open", item.path })
    return
  end
  if item.kind == "link" then
    noctalia.runAsync({ "xdg-open", item.entry.url })
    return
  end
  -- app
  local cmd = desktop.launchCommand(item.entry)
  if not cmd then
    noctalia.notifyError(tr("ui.error.title"), item.label)
    return
  end
  if item.entry.terminal then
    noctalia.runInTerminal(cmd)
  else
    noctalia.runAsync(cmd)
  end
end

local function itemBox(item, cellWidth)
  local children = {}
  if item.icon then
    children[#children + 1] = ui.image({
      path = item.icon,
      width = settings.icon,
      height = settings.icon,
      fit = "contain",
    })
  else
    children[#children + 1] = ui.glyph({
      name = item.kind == "folder" and "folder" or "file",
      size = math.floor(settings.icon * 0.8),
      color = settings.onSurface,
    })
  end

  if settings.names then
    children[#children + 1] = ui.label({
      text = item.label,
      fontSize = 12,
      fontWeight = "medium",
      color = settings.onSurface,
      shadow = true,
      textAlign = "center",
      maxWidth = cellWidth - 12,
      maxLines = 2,
    })
  end

  return ui.column({
    key = item.key,
    width = cellWidth,
    align = "center",
    gap = 4,
    padding = 6,
    radius = 12,
    onClick = function()
      launch(item)
    end,
  }, children)
end

local function render(items)
  local cellWidth = settings.icon + 44
  local gap = 4

  if #items == 0 then
    desktopWidget.render(ui.column({ align = "center", padding = 10 }, {
      ui.label({
        text = tr("ui.empty"),
        fontSize = 12,
        color = settings.onSurface,
        shadow = true,
        textAlign = "center",
      }),
    }))
    return
  end

  local rows = {}
  local row = {}
  for index, item in ipairs(items) do
    row[#row + 1] = itemBox(item, cellWidth)
    if #row == settings.columns or index == #items then
      rows[#rows + 1] = ui.row({ gap = gap, align = "start" }, row)
      row = {}
    end
  end

  local root
  if settings.background then
    root = ui.column({
      width = "fill",
      align = "center",
      gap = gap,
      padding = 10,
      radius = 18,
      fill = "surface/0.55",
    }, rows)
  else
    root = ui.column({ gap = gap, align = "center" }, rows)
  end

  desktopWidget.render(root)
end

local function refresh()
  local dir = desktopDir()
  local items, signature = readItems(dir)
  if items == nil then
    -- La carpeta no existe (todavia): se dice una vez y se vuelve a probar.
    if lastSignature ~= "missing:" .. dir then
      lastSignature = "missing:" .. dir
      desktopWidget.render(ui.column({ align = "center", padding = 10 }, {
        ui.label({
          text = tr("ui.missing"),
          fontSize = 12,
          color = settings.onSurface,
          shadow = true,
          textAlign = "center",
        }),
      }))
    end
    return
  end
  if signature == lastSignature then
    return
  end
  lastSignature = signature
  render(items)
end

function update()
  refresh()
end

noctalia.setUpdateInterval(REFRESH_MS)
refresh()
