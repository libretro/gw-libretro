local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfs_bonus1.data = system.loadbin( 'Bonus1.pcm' )
unit1.pfs_bonus2.data = system.loadbin( 'Bonus2.pcm' )
unit1.pfs_bonus3.data = system.loadbin( 'Bonus3.pcm' )
unit1.pfs_chance.data = system.loadbin( 'Chance.pcm' )
unit1.pfs_coconut.data = system.loadbin( 'Coconut.pcm' )
unit1.pfs_crow.data = system.loadbin( 'Crow.pcm' )
unit1.pfs_falling.data = system.loadbin( 'Falling.pcm' )
unit1.pfs_flying.data = system.loadbin( 'Flying.pcm' )
unit1.pfs_hand1.data = system.loadbin( 'Hand1.pcm' )
unit1.pfs_hand2.data = system.loadbin( 'Hand2.pcm' )
unit1.pfs_jump.data = system.loadbin( 'Jump.pcm' )
unit1.pfs_key1.data = system.loadbin( 'Key1.pcm' )
unit1.pfs_key2.data = system.loadbin( 'Key2.pcm' )
unit1.pfs_miss.data = system.loadbin( 'Miss.pcm' )
unit1.pfs_point.data = system.loadbin( 'Point.pcm' )
unit1.pfs_start1.data = system.loadbin( 'Start1.pcm' )
unit1.pfs_start2.data = system.loadbin( 'Start2.pcm' )
unit1.pfs_step.data = system.loadbin( 'Step.pcm' )

unit1.form1.oncreate()

unit1.form1.im_background_screen.layer = 0;

unit1.bsound = true
unit1.imode = 1
unit1.form1.gam_set_mode()

local zoom = { left = 81, top = 96, width = 320, height = 182 }
local top, bottom = system.splitv( zoom )
local up, upper = system.splitv( top )
local lower, base = system.splitv( bottom )
local middle = { left = zoom.left, top = upper.top, width = zoom.width, height = upper.height + lower.height }
local left, right = system.splith( middle )
local down, jump = system.splith( base )

-- The directional control is one image, so each direction gets its own part of it
local stick = unit1.form1.btn_joystick_top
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
      button = unit1.form1.btn_game_a_top,
      label  = 'Game A'
    },
    {
      button = unit1.form1.btn_game_b_top,
      label  = 'Game B'
    },
    {
      button = unit1.form1.btn_time_top,
      label  = 'Time'
    },
    {
      button = unit1.form1.btn_acl_top,
      label  = 'ACL'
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
      button = unit1.form1.btn_jump_down,
      zone   = jump,
      label  = 'Jump',
      keys   = { b = true },
      xkeys  = { forms.vk_control }
    }
  },

  timers = {
    unit1.form1.timer_bonus_phase_1,
    unit1.form1.timer_bonus_phase_2,
    unit1.form1.timer_chance,
    unit1.form1.timer_clock,
    unit1.form1.timer_coconut,
    unit1.form1.timer_coconut_bonus,
    unit1.form1.timer_coconut_music,
    unit1.form1.timer_flying_music,
    unit1.form1.timer_game,
    unit1.form1.timer_game_over,
    unit1.form1.timer_game_start,
    unit1.form1.timer_junior_1_1_hand,
    unit1.form1.timer_junior_6_hand,
    unit1.form1.timer_junior_jump,
    unit1.form1.timer_junior_step,
    unit1.form1.timer_key_blink,
    unit1.form1.timer_key_fall,
    unit1.form1.timer_kong_arm,
    unit1.form1.timer_miss_crow,
    unit1.form1.timer_miss_fall,
    unit1.form1.timer_score_blink,
    unit1.form1.timer_umbrella_balloon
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
