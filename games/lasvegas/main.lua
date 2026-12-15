local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfs_coin.data = system.loadbin( 'Coin.pcm' )
unit1.pfs_gameover.data = system.loadbin( 'Gameover.pcm' )
unit1.pfs_got.data = system.loadbin( 'Got.pcm' )
unit1.pfs_miss.data = system.loadbin( 'Miss.pcm' )
unit1.pfs_start.data = system.loadbin( 'Start.pcm' )

unit1.form1.oncreate()

unit1.bsound = true
unit1.imode = 1
unit1.form1.gam_set_mode()

local zoom = { left = 169, top = 86, width = 208, height = 140 }
local left, right = system.splith( zoom )

return system.init{
  background = unit1.form1.im_background,
  zoom = zoom,

  controls = {
    {
      button = unit1.form1.btn_sound_top,
      label  = 'Sound'
    },
    {
      button = unit1.form1.btn_mode_top,
      label  = 'Mode'
    },
    {
      button = unit1.form1.btn_acl_top,
      label  = 'ACL'
    },
    {
      button = unit1.form1.btn_left_down,
      zone   = left,
      label  = 'Left',
      lbl_dy = 32,
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = unit1.form1.btn_right_down,
      zone   = right,
      label  = 'Right',
      lbl_dy = 32,
      keys   = { right = true, a = true },
      xkeys  = { forms.vk_right }
    }
  },

  timers = {
    unit1.form1.timer_clock,
    unit1.form1.timer_game_start,
    unit1.form1.timer_game_over,
    unit1.form1.timer_game,
    unit1.form1.timer_game_got,
    unit1.form1.timer_game_miss,
    unit1.form1.timer_slot_777_start,
    unit1.form1.timer_slot_777_action,
    unit1.form1.timer_slot_777_spin,
    unit1.form1.timer_slot_777_bonus1,
    unit1.form1.timer_slot_777_bonus2,
    unit1.form1.timer_slot_777_bonus3,
    unit1.form1.timer_slot_777_miss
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
