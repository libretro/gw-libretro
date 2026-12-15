local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfs_adjacent.data = system.loadbin( 'Adjacent.pcm' )
unit1.pfs_enemy.data = system.loadbin( 'Enemy.pcm' )
unit1.pfs_fire.data = system.loadbin( 'Fire.pcm' )
unit1.pfs_hit.data = system.loadbin( 'Hit.pcm' )
unit1.pfs_mine.data = system.loadbin( 'Mine.pcm' )
unit1.pfs_gameover.data = system.loadbin( 'GameOver.pcm' )
unit1.pfs_tick.data = system.loadbin( 'Tick.pcm' )

unit1.form1.oncreate()

unit1.bsound = true
unit1.imode = 0
unit1.form1.gam_set_mode()

local zoom = { left = 128, top = 168, width = 240, height = 272 }
local top, bottom = system.splitv( zoom )
local up, upper = system.splitv( top )
local lower, base = system.splitv( bottom )
local middle = { left = zoom.left, top = upper.top, width = zoom.width, height = upper.height + lower.height }
local left, right = system.splith( middle )
local fire, down = system.splith( base )

-- The d-pad arm images overlap at the corners, so each direction gets
-- only its own arm
local pad_up, pad_down = unit1.form1.btn_up_down, unit1.form1.btn_down_down
local pad_left, pad_right = unit1.form1.btn_left_down, unit1.form1.btn_right_down
local band_top = math.min( pad_left.top, pad_right.top )
local band_bottom = math.max( pad_left.top + pad_left.height, pad_right.top + pad_right.height )
local column_left = math.min( pad_up.left, pad_down.left )
local column_right = math.max( pad_up.left + pad_up.width, pad_down.left + pad_down.width )
local arm_up = {
  left = pad_up.left, top = pad_up.top,
  width = pad_up.width, height = band_top - pad_up.top
}
local arm_down = {
  left = pad_down.left, top = band_bottom,
  width = pad_down.width, height = pad_down.top + pad_down.height - band_bottom
}
local arm_left = {
  left = pad_left.left, top = pad_left.top,
  width = column_left - pad_left.left, height = pad_left.height
}
local arm_right = {
  left = column_right, top = pad_right.top,
  width = pad_right.left + pad_right.width - column_right, height = pad_right.height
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
      button = arm_up,
      zone   = up,
      label  = 'Up',
      keys   = { up = true },
      xkeys  = { forms.vk_up }
    },
    {
      button = arm_down,
      zone   = down,
      label  = 'Down',
      keys   = { down = true },
      xkeys  = { forms.vk_down }
    },
    {
      button = arm_left,
      zone   = left,
      label  = 'Left',
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = arm_right,
      zone   = right,
      label  = 'Right',
      keys   = { right = true },
      xkeys  = { forms.vk_right }
    },
    {
      button = unit1.form1.btn_fire_top,
      zone   = fire,
      label  = 'Fire',
      keys   = { b = true },
      xkeys  = { forms.vk_control }
    }
  },

  timers = {
    unit1.form1.timer_enemy_blink,
    unit1.form1.timer_game_over,
    unit1.form1.timer_game_sound_tick,
    unit1.form1.timer_game_time,
    unit1.form1.timer_miss,
    unit1.form1.timer_missed_shot,
    unit1.form1.timer_reprise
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
