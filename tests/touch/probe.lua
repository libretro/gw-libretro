-- Test-only main.lua: reports the game's control layout and every key and
-- button event the core sends, then runs the real main.lua (realmain.bs)

local log = system.log
local init = system.init

local function rect( r )
  if not r then
    return '-'
  end

  return string.format( '%d,%d,%d,%d', r.left, r.top, r.width, r.height )
end

local function list( t )
  local items = {}

  for k, v in pairs( t or {} ) do
    items[ #items + 1 ] = type( k ) == 'number' and tostring( v ) or tostring( k )
  end

  table.sort( items )
  return #items ~= 0 and table.concat( items, ',' ) or '-'
end

system.init = function( options, ... )
  if type( options ) ~= 'table' then
    log( 'PROBE compat' )
    return init( options, ... )
  end

  log( string.format( 'PROBE background %d %d', options.background.width, options.background.height ) )
  log( 'PROBE zoom ' .. rect( options.zoom ) )

  local index = {}

  for i, control in ipairs( options.controls ) do
    log( string.format( 'PROBE control %d %s %s %s %s %s', i, rect( control.button ), rect( control.zone ),
      list( control.keys ), control.xkeys and list( control.xkeys ) or '-', ( control.label:gsub( ' ', '_' ) ) ) )

    if control.button then
      index[ control.button ] = index[ control.button ] or i
    end
  end

  local onkey, onbutton = options.onkey, options.onbutton

  options.onkey = function( key, pressed )
    log( string.format( 'PROBE onkey %s %s', tostring( key ), tostring( pressed ) ) )
    return onkey( key, pressed )
  end

  options.onbutton = function( button, pressed )
    log( string.format( 'PROBE onbutton %s %s', tostring( index[ button ] ), tostring( pressed ) ) )
    return onbutton( button, pressed )
  end

  return init( options, ... )
end

return load( system.loadbs( 'realmain.bs' ), 'main.lua', 't' )()
