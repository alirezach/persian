--[[
fa.lua: the date of a note in the Persian calendar

Quarto prints the date of a post in the Gregorian calendar. For the pages in
posts/ this filter reads the date from the front matter of the source file
(date: "2026-09-22") and puts the Persian date in its place: ۳۱ شهریور ۱۴۰۵.
The feed and the order of the list are not touched; they use the date in the
front matter. The list on the home page does the same sum in notes.ejs.
]]

local MONTHS = {
  'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
  'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند',
}
local DIGITS = {
  ['0'] = '۰', ['1'] = '۱', ['2'] = '۲', ['3'] = '۳', ['4'] = '۴',
  ['5'] = '۵', ['6'] = '۶', ['7'] = '۷', ['8'] = '۸', ['9'] = '۹',
}

local function persian_digits(number)
  return (tostring(number):gsub('%d', DIGITS))
end

-- Gregorian date to Persian (Jalali) date.
local function jalali(gy, gm, gd)
  local before = { 0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334 }
  local gy2 = gm > 2 and gy + 1 or gy
  local days = 355666 + 365 * gy + (gy2 + 3) // 4 - (gy2 + 99) // 100 + (gy2 + 399) // 400 + gd + before[gm]
  local jy = -1595 + 33 * (days // 12053)
  days = days % 12053
  jy = jy + 4 * (days // 1461)
  days = days % 1461
  if days > 365 then
    jy = jy + (days - 1) // 365
    days = (days - 1) % 365
  end
  if days < 186 then
    return jy, 1 + days // 31, 1 + days % 31
  end
  return jy, 7 + (days - 186) // 30, 1 + (days - 186) % 30
end

local function source_date()
  local path = quarto and quarto.doc and quarto.doc.input_file
  if not path and PANDOC_STATE and PANDOC_STATE.input_files then
    path = PANDOC_STATE.input_files[1]
  end
  if not path or not path:gsub('\\', '/'):match('posts/') then return nil end
  local file = io.open(path, 'r')
  if not file then return nil end
  local head = '\n' .. (file:read(6000) or '')
  file:close()
  local y, m, d = head:match('\ndate:%s*["\']?(%d%d%d%d)%-(%d%d)%-(%d%d)')
  if not y then return nil end
  return tonumber(y), tonumber(m), tonumber(d)
end

function Meta(meta)
  if not FORMAT:match('html') then return nil end
  local y, m, d = source_date()
  if not y or m < 1 or m > 12 then return nil end
  local jy, jm, jd = jalali(y, m, d)
  meta.date = pandoc.MetaInlines({
    pandoc.Str(persian_digits(jd) .. ' ' .. MONTHS[jm] .. ' ' .. persian_digits(jy)),
  })
  return meta
end
