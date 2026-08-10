#!/usr/bin/lua

-- Install as /www/cgi-bin/bootdirector and run chmod 0755 on it.

local api_keys = {
  -- ["replace-with-a-random-api-key"] = true,
}

-- toggle follows this order and wraps back to the first entry.
local entries = {
  "windows",
  "linux",
}

local environment_path = "/www/boot.cfg"
local grub_editenv = "/usr/bin/grub-editenv"

local function respond(status)
  io.write("Status: ", status, "\r\n")
  io.write("Content-Length: 0\r\n")
  io.write("Cache-Control: no-store\r\n\r\n")
  os.exit(0)
end

local function respond_entry(entry)
  local body = entry .. "\n"
  io.write("Status: 200 OK\r\n")
  io.write("Content-Type: text/plain\r\n")
  io.write("Content-Length: ", #body, "\r\n")
  io.write("Cache-Control: no-store\r\n\r\n")
  io.write(body)
  os.exit(0)
end

local function entry_index(value)
  for index, entry in ipairs(entries) do
    if entry == value then
      return index
    end
  end
end

local function get_entry()
  local file = io.open(environment_path, "rb")
  if not file then
    return nil
  end
  local contents = file:read("*a") or ""
  file:close()
  return contents:match("\nsaved_entry=([A-Za-z0-9._-]+)\n")
end

local function set_entry(entry)
  local first, _, third = os.execute(
    grub_editenv .. " " .. environment_path .. " " .. entry .. " >/dev/null"
  )
  return first == 0 or first == true and third == 0
end

local request_method = os.getenv("REQUEST_METHOD")
if request_method == "GET" then
  local entry = get_entry()
  if not entry_index(entry) then
    respond("409 Conflict")
  end
  respond_entry(entry)
end

if request_method ~= "POST" then
  respond("405 Method Not Allowed")
end

local authorization = os.getenv("HTTP_AUTHORIZATION") or ""
local api_key = authorization:match("^Bearer ([^%s]+)$")
if not api_key or api_keys[api_key] ~= true then
  respond("401 Unauthorized")
end

local content_length = tonumber(os.getenv("CONTENT_LENGTH") or "")
if not content_length or content_length < 1 or content_length > 256 then
  respond("400 Bad Request")
end

local body = io.read(content_length)
if not body or #body ~= content_length or body:find("&&", 1, true)
    or body:sub(1, 1) == "&" or body:sub(-1) == "&" then
  respond("400 Bad Request")
end

local params = {}
for field in body:gmatch("[^&]+") do
  local name, value = field:match("^([a-z_]+)=([A-Za-z0-9._-]+)$")
  if not name or params[name] ~= nil then
    respond("400 Bad Request")
  end
  params[name] = value
end

for name in pairs(params) do
  if name ~= "action" and name ~= "entry" then
    respond("400 Bad Request")
  end
end

local selected_entry
if params.action == "set" then
  if not params.entry or not entry_index(params.entry) then
    respond("400 Bad Request")
  end
  selected_entry = params.entry
elseif params.action == "toggle" then
  if params.entry then
    respond("400 Bad Request")
  end
  local index = entry_index(get_entry())
  if not index then
    respond("409 Conflict")
  end
  selected_entry = entries[index % #entries + 1]
else
  respond("400 Bad Request")
end

if not set_entry(selected_entry) then
  respond("500 Internal Server Error")
end

respond_entry(selected_entry)
