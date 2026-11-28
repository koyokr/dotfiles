local options = { enabled = false }
require("mp.options").read_options(options, "nvidia-super-resolution")

local label = "nvidia-super-resolution"
local hdr_requested = false
local function update_filter(clear)
  local scale = 0
  local w = mp.get_property_number("video-params/w")
  local h = mp.get_property_number("video-params/h")
  local rotation = mp.get_property_number("video-params/rotate", 0)
  if rotation % 180 == 90 then
    w, h = h, w
  end
  if not clear and options.enabled and w and h and w > 0 and h > 0 then
    scale = math.min(mp.get_property_number("osd-width", 0) / w,
                     mp.get_property_number("osd-height", 0) / h)
  end

  local upscale = scale > 1
  local factor = string.format("%.6f", upscale and scale or 1)
  local gamma = mp.get_property("video-params/gamma")
  local hdr = not clear and hdr_requested and gamma ~= nil and gamma ~= "auto"
      and gamma ~= "pq" and gamma ~= "hlg"
  for _, filter in ipairs(mp.get_property_native("vf", {})) do
    if filter.label == label then
      local params = filter.params or {}
      if (upscale or hdr) and filter.enabled ~= false and
          tonumber(params.scale or 1) == tonumber(factor) and
          (params["scaling-mode"] == "nvidia") == upscale and
          (params["nvidia-true-hdr"] == "yes") == hdr then
        return
      end
      mp.commandv("vf", "remove", "@" .. label)
      break
    end
  end
  if upscale or hdr then
    local params = { "scale=" .. factor }
    if upscale then table.insert(params, "scaling-mode=nvidia") end
    if hdr then table.insert(params, "nvidia-true-hdr=yes") end
    mp.commandv("vf", "add", "@" .. label .. ":d3d11vpp=" .. table.concat(params, ":"))
  end
end

local resize_timer = mp.add_timeout(0.25, update_filter)
resize_timer:kill()
local function queue_update()
  if options.enabled or hdr_requested then
    resize_timer:kill()
    resize_timer:resume()
  end
end
mp.observe_property("osd-width", "number", queue_update)
mp.observe_property("osd-height", "number", queue_update)
mp.observe_property("video-params/gamma", "string", queue_update)
mp.register_event("file-loaded", queue_update)
mp.register_event("video-reconfig", queue_update)
mp.register_event("end-file", function()
  resize_timer:kill()
  update_filter(true)
end)

mp.add_key_binding("n", "toggle-nvidia-super-resolution", function()
  options.enabled = not options.enabled
  update_filter()
  mp.osd_message(options.enabled and "RTX VSR: on (upscaling only)" or "RTX VSR: off")
end)

mp.add_key_binding("N", "toggle-nvidia-video-hdr", function()
  hdr_requested = not hdr_requested
  update_filter()
  mp.osd_message(hdr_requested and "RTX Video HDR: on (SDR sources only)" or "RTX Video HDR: off")
end)
