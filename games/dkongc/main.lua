local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfbonus.data = system.loadbin( 'Bonus.pcm' )
unit1.pfbutton.data = system.loadbin( 'Button.pcm' )
unit1.pfcomplete.data = system.loadbin( 'Complete.pcm' )
unit1.pfgameover.data = system.loadbin( 'Gameover.pcm' )
unit1.pfjump.data = system.loadbin( 'Jump.pcm' )
unit1.pfhurryup.data = system.loadbin( 'Hurryup.pcm' )
unit1.pfmiss.data = system.loadbin( 'Miss.pcm' )
unit1.pfpower.data = system.loadbin( 'Power.pcm' )
unit1.pfstart1.data = system.loadbin( 'Start1.pcm' )
unit1.pfstart2.data = system.loadbin( 'Start2.pcm' )
unit1.pfstep1.data = system.loadbin( 'Step1.pcm' )
unit1.pfstep2.data = system.loadbin( 'Step2.pcm' )

unit1.form1.oncreate()
unit1.form1.im_background_on.layer = 0;
unit1.bsound = true

local zoom = { left = 178, top = 177, width = 137, height = 245 }
local top, bottom = system.splitv( zoom )
local up, upper = system.splitv( top )
local lower, base = system.splitv( bottom )
local middle = { left = zoom.left, top = upper.top, width = zoom.width, height = upper.height + lower.height }
local left, right = system.splith( middle )
local down, jump = system.splith( base )

-- The directional control is one image, so each direction gets its own part of it
local stick = unit1.form1.btn_move_top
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
      label  = 'Power'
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
      lbl_dy = -40,
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = stick_right,
      zone   = right,
      label  = 'Right',
      lbl_dy = -40,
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
    unit1.form1.timer_game_1,
    unit1.form1.timer_game_2,
    unit1.form1.timer_game_3,
    unit1.form1.timer_game_start,
    unit1.form1.timer_mario_move,
    unit1.form1.timer_miss,
    unit1.form1.timer_stage_complete,
    unit1.form1.timer_time_counter,
    unit1.form1.timer_woman_blink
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
