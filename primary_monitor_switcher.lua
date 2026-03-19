obs = obslua
local ffi = require("ffi")

-- ===== Windows API =====
ffi.cdef[[
typedef struct {
    int left;
    int top;
    int right;
    int bottom;
} RECT;

typedef struct {
    int cbSize;
    RECT rcMonitor;
    RECT rcWork;
    unsigned int dwFlags;
} MONITORINFO;

typedef int BOOL;
typedef void* HMONITOR;
typedef void* HDC;
typedef RECT* LPRECT;

typedef BOOL (__stdcall *MONITORENUMPROC)(HMONITOR, HDC, LPRECT, long);

BOOL EnumDisplayMonitors(HDC, LPRECT, MONITORENUMPROC, long);
BOOL GetMonitorInfoA(HMONITOR, MONITORINFO*);
]]

local user32 = ffi.load("user32")

-- ===== Variables =====
local source1_name = ""
local source2_name = ""
local script_enabled = false
local invert_logic = false
local current_primary = -1

-- ===== Monitor Detection =====
local enum_callback
local monitors = {}

enum_callback = ffi.cast("MONITORENUMPROC", function(hMonitor, hdc, rect, lparam)
    local info = ffi.new("MONITORINFO")
    info.cbSize = ffi.sizeof("MONITORINFO")

    if user32.GetMonitorInfoA(hMonitor, info) ~= 0 then
        table.insert(monitors, {
            primary = (bit.band(info.dwFlags, 1) == 1)
        })
    end
    return 1
end)

function get_primary()
    monitors = {}
    user32.EnumDisplayMonitors(nil, nil, enum_callback, 0)

    for i, m in ipairs(monitors) do
        if m.primary then
            return i - 1
        end
    end
    return -1
end

-- ===== Global Visibility Logic =====
function set_visible_global(source_name, visible)
    if source_name == "" then return end

    local scenes = obs.obs_frontend_get_scenes()
    if scenes ~= nil then
        for _, scene_source in ipairs(scenes) do
            local scene = obs.obs_scene_from_source(scene_source)
            if scene then
                local item = obs.obs_scene_find_source(scene, source_name)
                if item ~= nil then
                    obs.obs_sceneitem_set_visible(item, visible)
                end
            end
        end
        obs.source_list_release(scenes)
    end
end

function apply_switch(index)
    if not script_enabled then return end
    
    local target_index = index
    if invert_logic then
        target_index = (index == 0) and 1 or 0
    end

    if target_index == 0 then
        set_visible_global(source1_name, true)
        set_visible_global(source2_name, false)
    elseif target_index == 1 then
        set_visible_global(source1_name, false)
        set_visible_global(source2_name, true)
    end
end

-- ===== Timer Tick =====
function tick()
    if not script_enabled then return end

    local p = get_primary()
    if p ~= -1 and p ~= current_primary then
        current_primary = p
        apply_switch(p)
    end
end

-- ===== OBS Script Integration =====
function script_description()
    return [[
<center><h2>Primary Monitor Switcher</h2></center>
<p>Automatically toggles source visibility based on the active Windows primary monitor.</p>
<hr/>
<ul>
  <li><b>Monitor 1 Source:</b> Shown when Display 1 is Primary.</li>
  <li><b>Monitor 2 Source:</b> Shown when Display 2 is Primary.</li>
  <li><b>Invert Logic:</b> Instantly swaps the logic between Source 1 and 2.</li>
</ul>
<p align="right"><i>Created by Tamoza.net</i></p>
]]
end

function script_properties()
    local props = obs.obs_properties_create()

    obs.obs_properties_add_bool(props, "enabled", "Enable Script")
    obs.obs_properties_add_bool(props, "invert", "Invert Monitor Logic")

    local s1_list = obs.obs_properties_add_list(props, "source1", "Monitor 1 Source", obs.OBS_COMBO_TYPE_LIST, obs.OBS_COMBO_FORMAT_STRING)
    local s2_list = obs.obs_properties_add_list(props, "source2", "Monitor 2 Source", obs.OBS_COMBO_TYPE_LIST, obs.OBS_COMBO_FORMAT_STRING)

    local sources = obs.obs_enum_sources()
    if sources ~= nil then
        for _, source in ipairs(sources) do
            local name = obs.obs_source_get_name(source)
            obs.obs_property_list_add_string(s1_list, name, name)
            obs.obs_property_list_add_string(s2_list, name, name)
        end
        obs.source_list_release(sources)
    end

    return props
end

function script_update(settings)
    script_enabled = obs.obs_data_get_bool(settings, "enabled")
    invert_logic = obs.obs_data_get_bool(settings, "invert")
    source1_name = obs.obs_data_get_string(settings, "source1")
    source2_name = obs.obs_data_get_string(settings, "source2")

    -- Instant Update on setting change
    if script_enabled then
        local p = get_primary()
        if p ~= -1 then
            current_primary = p
            apply_switch(p)
        end
    end
end

function script_load(settings)
    obs.timer_add(tick, 1000)
end

function script_unload()
    obs.timer_remove(tick)
    if enum_callback then enum_callback:free() end
end