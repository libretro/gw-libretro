local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfs_gameover.data = system.loadbin( 'Gameover.pcm' )
unit1.pfs_miss.data = system.loadbin( 'Miss.pcm' )
unit1.pfs_semaph.data = system.loadbin( 'Semaph.pcm' )
unit1.pfs_service1.data = system.loadbin( 'Service1.pcm' )
unit1.pfs_service2.data = system.loadbin( 'Service2.pcm' )
unit1.pfs_stage.data = system.loadbin( 'Stage.pcm' )
unit1.pfs_start.data = system.loadbin( 'Start.pcm' )
unit1.apfengine[ 1 ].data = system.loadbin( 'Engine1.pcm' )
unit1.apfengine[ 2 ].data = system.loadbin( 'Engine2.pcm' )
unit1.apfengine[ 3 ].data = system.loadbin( 'Engine3.pcm' )

if system.GW_VERSION and system.GW_VERSION >= 0x010400 then
  unit1.apfengine[ 1 ].loop = true
  unit1.apfengine[ 2 ].loop = true
  unit1.apfengine[ 3 ].loop = true
end

unit1.form1.oncreate()

unit1.bsound = true
unit1.imode = 0
unit1.form1.gam_set_mode()

local zoom = { left = 138, top = 104, width = 205, height = 154 }
local top, bottom = system.splitv( zoom )
local up, upper = system.splitv( top )
local lower, down = system.splitv( bottom )
local middle = { left = zoom.left, top = upper.top, width = zoom.width, height = upper.height + lower.height }
local left, right = system.splith( middle )

-- The cross pad is one image, so each direction gets its own arm
local cross_v, cross_h = unit1.form1.btn_cross_v, unit1.form1.btn_cross_h
local cross_up = {
  left = cross_v.left, top = cross_v.top,
  width = cross_v.width, height = cross_h.top - cross_v.top
}
local cross_down = {
  left = cross_v.left, top = cross_h.top + cross_h.height,
  width = cross_v.width, height = cross_v.top + cross_v.height - cross_h.top - cross_h.height
}
local cross_left = {
  left = cross_h.left, top = cross_h.top,
  width = cross_v.left - cross_h.left, height = cross_h.height
}
local cross_right = {
  left = cross_v.left + cross_v.width, top = cross_h.top,
  width = cross_h.left + cross_h.width - cross_v.left - cross_v.width, height = cross_h.height
}

return system.init{
  background = unit1.form1.im_background,
  zoom = zoom,

  controls = {
    {
      button = unit1.form1.btn_power_top,
      label  = 'On/Off'
    },
    {
      button = unit1.form1.btn_sound_top,
      label  = 'Sound'
    },
    {
      button = unit1.form1.btn_acl_top,
      label  = 'ACL'
    },
    {
      button = unit1.form1.btn_start_down,
      label  = 'Start',
      keys   = { a = true },
      xkeys  = { forms.vk_control }
    },
    {
      button = cross_up,
      zone   = up,
      label  = 'Accelerate',
      keys   = { b = true },
      xkeys  = { forms.vk_up }
    },
    {
      button = cross_down,
      zone   = down,
      label  = 'Break',
      keys   = { y = true },
      xkeys  = { forms.vk_down }
    },
    {
      button = cross_left,
      zone   = left,
      label  = 'Left',
      lbl_dx = -20,
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = cross_right,
      zone   = right,
      label  = 'Right',
      lbl_dx = 20,
      keys   = { right = true },
      xkeys  = { forms.vk_right }
    }
  },

  timers = {
    unit1.form1.timer_fuel,
    unit1.form1.timer_fuel_pump,
    unit1.form1.timer_game,
    unit1.form1.timer_game_over,
    unit1.form1.timer_game_start,
    unit1.form1.timer_miss,
    unit1.form1.timer_spanner,
    unit1.form1.timer_stage_complete,
    unit1.form1.timer_track
  },

  onkey = function( key, pressed )
    local handler = pressed and unit1.form1.onkeydown or unit1.form1.onkeyup
    handler( nil, key, 0 )
  end,

  onbutton = function( button, pressed )
    local handler = pressed and button.onmousedown or button.onmouseup
    handler( nil, controls.mbleft, false, 0, 0 )
  end
}
