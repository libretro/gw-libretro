local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfs_beep.data = system.loadbin( 'Beep.pcm' )
unit1.pfs_complete.data = system.loadbin( 'Complete.pcm' )
unit1.pfs_disc.data = system.loadbin( 'Disc.pcm' )
unit1.pfs_enginehi.data = system.loadbin( 'Enginehi.pcm' )
unit1.pfs_enginelo.data = system.loadbin( 'Enginelo.pcm' )
unit1.pfs_gameover.data = system.loadbin( 'Gameover.pcm' )
unit1.pfs_miss1.data = system.loadbin( 'Miss1.pcm' )
unit1.pfs_miss2.data = system.loadbin( 'Miss2.pcm' )
unit1.pfs_start.data = system.loadbin( 'Start.pcm' )
unit1.pfs_turn.data = system.loadbin( 'Turn.pcm' )
unit1.pfs_win.data = system.loadbin( 'Win.pcm' )

if system.GW_VERSION and system.GW_VERSION >= 0x010400 then
  unit1.pfs_enginehi.loop = true
  unit1.pfs_enginelo.loop = true
end

unit1.form1.oncreate()
unit1.form1.im_background_screen.layer = 0;

unit1.bsound = true
unit1.imode = 0

local zoom = { left = 209, top = 132, width = 348, height = 144 }
local top, bottom = system.splitv( zoom )
local up, upper = system.splitv( top )
local lower, base = system.splitv( bottom )
local middle = { left = zoom.left, top = upper.top, width = zoom.width, height = upper.height + lower.height }
local left, right = system.splith( middle )
local down, action = system.splith( base )

-- The directional control is one image, so each direction gets its own part of it
local stick = unit1.form1.btn_pad_top
local stick_left = {
  left = stick.left, top = stick.top,
  width = stick.width // 3, height = stick.height
}
local stick_right = {
  left = stick.left + stick.width - stick.width // 3, top = stick.top,
  width = stick.width // 3, height = stick.height
}
local stick_up = {
  left = stick.left + stick.width // 3, top = stick.top,
  width = stick.width - stick.width // 3 * 2, height = stick.height // 3
}
local stick_down = {
  left = stick.left + stick.width // 3, top = stick.top + stick.height - stick.height // 3,
  width = stick.width - stick.width // 3 * 2, height = stick.height // 3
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
      button = stick_up,
      zone   = up,
      label  = 'Up',
      keys   = { up = true },
      xkeys  = { forms.vk_up }
    },
    {
      button = stick_down,
      zone   = down,
      label  = 'Down',
      keys   = { down = true },
      xkeys  = { forms.vk_down }
    },
    {
      button = stick_left,
      zone   = left,
      label  = 'Left',
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = stick_right,
      zone   = right,
      label  = 'Right',
      keys   = { right = true },
      xkeys  = { forms.vk_right }
    },
    {
      button = unit1.form1.btn_action_down,
      zone   = action,
      label  = 'Speed/Shoot',
      keys   = { b = true },
      xkeys  = { forms.vk_control }
    }
  },

  timers = {
    unit1.form1.timer_phase_1_2_3_mcp,
    unit1.form1.timer_phase_1_start,
    unit1.form1.timer_phase_1_cycle_tron,
    unit1.form1.timer_phase_1_cycle_sark,
    unit1.form1.timer_phase_1_win,
    unit1.form1.timer_phase_1_miss,
    unit1.form1.timer_phase_2_start,
    unit1.form1.timer_phase_2_tron_move,
    unit1.form1.timer_phase_2_sark_move,
    unit1.form1.timer_phase_2_sark_throw,
    unit1.form1.timer_phase_2_tron_disc,
    unit1.form1.timer_phase_2_sark_disc,
    unit1.form1.timer_phase_2_win,
    unit1.form1.timer_phase_2_miss_disc,
    unit1.form1.timer_phase_2_miss_life,
    unit1.form1.timer_phase_3_start,
    unit1.form1.timer_phase_3_clock,
    unit1.form1.timer_phase_3_tron_disc,
    unit1.form1.timer_phase_3_barrier_open,
    unit1.form1.timer_phase_3_barrier_close,
    unit1.form1.timer_phase_3_barrier_move,
    unit1.form1.timer_phase_3_win,
    unit1.form1.timer_phase_3_miss,
    unit1.form1.timer_game_over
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
