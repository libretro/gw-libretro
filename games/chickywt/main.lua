local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfbonus.data = system.loadbin( 'Bonus.pcm' )
unit1.pfcomplete.data = system.loadbin( 'Complete.pcm' )
unit1.pfgameover.data = system.loadbin( 'Gameover.pcm' )
unit1.pfmiss.data = system.loadbin( 'Miss.pcm' )
unit1.pfmove.data = system.loadbin( 'Move.pcm' )
unit1.pfpower1.data = system.loadbin( 'Power1.pcm' )
unit1.pfpower2.data = system.loadbin( 'Power2.pcm' )
unit1.pfpoweron.data = system.loadbin( 'Poweron.pcm' )
unit1.pfstart.data = system.loadbin( 'Start.pcm' )
unit1.pfstgstart.data = system.loadbin( 'Stgstart.pcm' )

-- Fix structures
do
  for i = 0, 6 do
    for j = 0, 8 do
      unit1.alabyrinth[ i ][ j ].chicky = {}
      unit1.alabyrinth[ i ][ j ].wolf = {}
    end
  end
end

unit1.form1.oncreate()
unit1.form1.im_hint_1.picture = nil
unit1.form1.im_hint_2.picture = nil
unit1.form1.im_hint_3.picture = nil

unit1.form1.im_background_screen.layer = 0;

unit1.bsound = true
unit1.imode = 0
unit1.form1.gam_setmode()

local zoom = { left = 239, top = 106, width = 195, height = 164 }
local top, bottom = system.splitv( zoom )
local up, upper = system.splitv( top )
local lower, down = system.splitv( bottom )
local middle = { left = upper.left, top = upper.top, width = upper.width, height = upper.height + lower.height }
local left, right = system.splith( middle )

-- The joystick is one image, so each direction gets its own arm
local pad = unit1.form1.btn_joystick_top
local pad_w, pad_h = pad.width // 3, pad.height // 3
local pad_up = { left = pad.left + pad_w, top = pad.top, width = pad_w, height = pad_h }
local pad_down = { left = pad.left + pad_w, top = pad.top + 2 * pad_h, width = pad_w, height = pad_h }
local pad_left = { left = pad.left, top = pad.top + pad_h, width = pad_w, height = pad_h }
local pad_right = { left = pad.left + 2 * pad_w, top = pad.top + pad_h, width = pad_w, height = pad_h }

return system.init{
  background = unit1.form1.im_background,
  zoom = zoom,

  controls = {
    {
      button = unit1.form1.btn_on_top,
      label  = 'On/Off'
    },
    {
      button = unit1.form1.btn_select_top,
      label  = 'Select'
    },
    {
      button = unit1.form1.btn_start_top,
      label  = 'Start'
    },
    {
      button = pad_up,
      zone   = up,
      label  = 'Up',
      keys   = { up = true },
      xkeys  = { forms.vk_up }
    },
    {
      button = pad_down,
      zone   = down,
      label  = 'Down',
      keys   = { down = true },
      xkeys  = { forms.vk_down }
    },
    {
      button = pad_left,
      zone   = left,
      label  = 'Left',
      lbl_dx = -16,
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = pad_right,
      zone   = right,
      label  = 'Right',
      lbl_dx = 16,
      keys   = { right = true },
      xkeys  = { forms.vk_right }
    }
  },

  timers = {
    unit1.form1.timergame,
    unit1.form1.timergameover,
    unit1.form1.timergamestart,
    unit1.form1.timermiss,
    unit1.form1.timerpowerpill,
    unit1.form1.timerstagecomplete,
    unit1.form1.timerstagestart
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
