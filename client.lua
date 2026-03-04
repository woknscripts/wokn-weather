local frozen = false
local frozenWeather = nil
local frozenHour = nil
local frozenMinute = nil

local weathers = {
    'EXTRASUNNY', 'CLEAR', 'CLOUDS', 'SMOG', 'FOGGY',
    'OVERCAST', 'RAIN', 'THUNDER', 'CLEARING', 'NEUTRAL',
    'SNOW', 'BLIZZARD', 'SNOWLIGHT', 'XMAS', 'HALLOWEEN'
}

local timeOptions = {}
for h = 0, 23 do
    for m = 0, 45, 15 do
        timeOptions[#timeOptions + 1] = string.format('%02d:%02d', h, m)
    end
end

local function setWeather(weather)
    SetWeatherTypePersist(weather)
    SetWeatherTypeNow(weather)
    SetWeatherTypeNowPersist(weather)
    ClearOverrideWeather()
    ClearWeatherTypePersist()
    SetWeatherTypePersist(weather)
    SetWeatherTypeNow(weather)
    SetWeatherTypeNowPersist(weather)
end

local function setTime(hour, minute)
    NetworkOverrideClockTime(hour, minute, 0)
end

local freezeTick = nil

local function startFreeze()
    if freezeTick then return end
    freezeTick = CreateThread(function()
        while frozen do
            setWeather(frozenWeather)
            NetworkOverrideClockTime(frozenHour, frozenMinute, 0)
            Wait(2000)
        end
        freezeTick = nil
    end)
end

RegisterCommand('weather', function()
    local weatherList = {}
    for i, v in ipairs(weathers) do
        weatherList[i] = { label = v, value = v }
    end

    local timeList = {}
    for i, v in ipairs(timeOptions) do
        timeList[i] = { label = v, value = v }
    end

    local input = lib.inputDialog('Weather Control', {
        {
            type = 'select',
            label = 'Weather',
            description = 'Select weather type',
            options = weatherList,
            required = true
        },
        {
            type = 'select',
            label = 'Time',
            description = 'Select time (24hr)',
            options = timeList,
            required = true
        },
        {
            type = 'checkbox',
            label = 'Freeze Time & Weather',
            checked = frozen
        }
    })

    if not input then return end

    local selectedWeather = input[1]
    local selectedTime = input[2]
    local shouldFreeze = input[3]

    local hour = tonumber(string.sub(selectedTime, 1, 2))
    local minute = tonumber(string.sub(selectedTime, 4, 5))

    setWeather(selectedWeather)
    setTime(hour, minute)

    frozen = shouldFreeze
    frozenWeather = selectedWeather
    frozenHour = hour
    frozenMinute = minute

    if frozen then
        startFreeze()
    end
end, false)
