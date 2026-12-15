local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfs_beep.data = system.loadbin('Beep.pcm')
unit1.pfs_block.data = system.loadbin('Block.pcm')
unit1.pfs_bomb.data = system.loadbin('Bomb.pcm')
unit1.pfs_bonus.data = system.loadbin('Bonus.pcm')
unit1.pfs_gameover.data = system.loadbin('Gameover.pcm')
unit1.pfs_got.data = system.loadbin('Got.pcm')
unit1.pfs_start.data = system.loadbin('Start.pcm')
unit1.pfs_throw.data = system.loadbin('Throw.pcm')

unit1.akeys[1].word_ = 49
unit1.akeys[2].word_ = 50
unit1.akeys[3].word_ = 51
unit1.akeys[4].word_ = forms.vk_control
unit1.akeys[5].word_ = forms.vk_left
unit1.akeys[6].word_ = forms.vk_right
unit1.akeys[7].word_ = 52
unit1.akeys[8].word_ = 53
unit1.akeys[9].word_ = 54

unit1.ascore[1] = 0
unit1.ascore[2] = 0

unit1.form1.oncreate()

unit1.bsound = true
unit1.imode = 0
unit1.form1.gam_set_mode()

-- 2nd controller plays the seal (akeys 7, 8, 9 are attack, left, right)
local player2 = {
  [ 'left/2' ]  = 53,
  [ 'right/2' ] = 54,
  [ 'b/2' ]     = 52
}

return system.init{
  background = unit1.form1.im_background,

  controls = {
    {
      button = unit1.form1.btn_power_top,
      label  = 'Power'
    },
    {
      button = unit1.form1.btn_select_top,
      label  = 'Select'
    },
    {
      button = unit1.form1.btn_sound_top,
      label  = 'Sound'
    },
    {
      button = unit1.form1.btn_penguin_left_down,
      label  = 'Left',
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = unit1.form1.btn_penguin_right_down,
      label  = 'Right',
      keys   = { right = true },
      xkeys  = { forms.vk_right }
    },
    {
      button = unit1.form1.btn_penguin_atk_down,
      label  = 'Penguin Attack',
      keys   = { up = true, b = true },
      xkeys  = { forms.vk_control }
    },
    {
      button = unit1.form1.btn_seal_left_down,
      label  = 'Seal Left',
      keys   = { y = true },
      xkeys  = { 53 }
    },
    {
      button = unit1.form1.btn_seal_right_down,
      label  = 'Seal Right',
      keys   = { a = true },
      xkeys  = { 54 }
    },
    {
      button = unit1.form1.btn_seal_atk_down,
      label  = 'Seal Attack',
      keys   = { x = true },
      xkeys  = { 52 }
    }
  },

  timers = {
    unit1.form1.timer_block_generate,
    unit1.form1.timer_blocks_bonus,
    unit1.form1.timer_cpu_ai_execute,
    unit1.form1.timer_game,
    unit1.form1.timer_game_miss,
    unit1.form1.timer_game_over,
    unit1.form1.timer_game_start,
    unit1.form1.timer_move_arm_penguin,
    unit1.form1.timer_move_arm_seal,
    unit1.form1.timer_vulture_move,
    unit1.form1.timer_wall_move
  },

  onkey = function( key, pressed )
    local handler = pressed and unit1.form1.onkeydown or unit1.form1.onkeyup
    handler( nil, key, 0 )
  end,

  rawkey = function( key, pressed )
    local xkey = player2[ key ]

    if xkey then
      local handler = pressed and unit1.form1.onkeydown or unit1.form1.onkeyup
      handler( nil, xkey, 0 )
    end
  end,

  onbutton = function( button, pressed )
    local handler = pressed and button.onmousedown or button.onmouseup

    if handler then
      handler( nil, controls.mbleft, false, 0, 0 )
    end
  end
}
