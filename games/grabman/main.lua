local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfs_beep.data = system.loadbin( 'Beep.pcm' )
unit1.pfs_bonus.data = system.loadbin( 'Bonus.pcm' )
unit1.pfs_miss.data = system.loadbin( 'Miss.pcm' )
unit1.pfs_point.data = system.loadbin( 'Point.pcm' )
unit1.pfs_start.data = system.loadbin( 'Start.pcm' )

unit1.form1.oncreate()

unit1.bsound = true

unit1.imode = 1
unit1.form1.gam_set_mode()

local zoom = { left = 75, top = 180, width = 327, height = 125 }
local top, bottom = system.splitv( zoom )
local up, upper = system.splitv( top )
local lower, down = system.splitv( bottom )
local middle = { left = zoom.left, top = upper.top, width = zoom.width, height = upper.height + lower.height }
local left, right = system.splith( middle )

return system.init{
  background = unit1.form1.im_background,
  zoom = zoom,

  controls = {
    {
      button = unit1.form1.btn_mode_top,
      label  = 'Time/Game'
    },
    {
      button = unit1.form1.btn_ama_top,
      label  = 'Amateur'
    },
    {
      button = unit1.form1.btn_pro_top,
      label  = 'Professional'
    },
    {
      button = unit1.form1.btn_time_top,
      label  = 'Time'
    },
    {
      button = unit1.form1.btn_up_down,
      zone   = up,
      label  = 'Up',
      keys   = { up = true },
      xkeys  = { forms.vk_up }
    },
    {
      button = unit1.form1.btn_down_down,
      zone   = down,
      label  = 'Down',
      keys   = { down = true },
      xkeys  = { forms.vk_down }
    },
    {
      button = unit1.form1.btn_left_down,
      zone   = left,
      label  = 'Left',
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = unit1.form1.btn_right_down,
      zone   = right,
      label  = 'Right',
      keys   = { right = true },
      xkeys  = { forms.vk_right }
    }
  },

  timers = {
    unit1.form1.timer_cherry_bonus,
    unit1.form1.timer_clock,
    unit1.form1.timer_game,
    unit1.form1.timer_game_start,
    unit1.form1.timer_ghost_bonus,
    unit1.form1.timer_intermission,
    unit1.form1.timer_miss,
    unit1.form1.timer_power_pill_sound,
    unit1.form1.timer_stage_complete
  },

  onkey = function( key, pressed )
    local handler = pressed and unit1.form1.onkeydown or unit1.form1.onkeyup
    handler( nil, key, 0 )
  end,

  onbutton = function( button, pressed )
    local handler = pressed and button.onmousedown or button.onmouseup

    if handler then
      handler( nil, controls.mbleft, false, 0, 0 )
    end
  end
}
