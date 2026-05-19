object fParams: TfParams
  Left = 0
  Top = 0
  Margins.Left = 5
  Margins.Top = 5
  Margins.Right = 5
  Margins.Bottom = 5
  Caption = 'Parameter set module'
  ClientHeight = 881
  ClientWidth = 1159
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -18
  Font.Name = 'Tahoma'
  Font.Style = []
  PixelsPerInch = 144
  TextHeight = 22
  object Label1: TLabel
    Left = 376
    Top = 499
    Width = 158
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'CRU_Casens, mM ='
  end
  object Label2: TLabel
    Left = 388
    Top = 535
    Width = 144
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'CRU_ProbConst ='
  end
  object Label3: TLabel
    Left = 349
    Top = 461
    Width = 187
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'CRU_ProbPower, mM ='
  end
  object Label24: TLabel
    Left = 43
    Top = 199
    Width = 80
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Onset, ms'
  end
  object Label25: TLabel
    Left = 43
    Top = 235
    Width = 88
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = '% to apply'
  end
  object Label5: TLabel
    Left = 41
    Top = 131
    Width = 92
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Frac Cav1.3'
  end
  object Label7: TLabel
    Left = 360
    Top = 49
    Width = 207
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'NTicks_Diffu2D_Ring_FSR'
  end
  object Label8: TLabel
    Left = 357
    Top = 127
    Width = 205
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'NTicks_Diffu_FSR_to_JSR'
  end
  object Label9: TLabel
    Left = 314
    Top = 87
    Width = 257
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'NTicks_Diffu_Ring_to_Core_FSR'
  end
  object Label10: TLabel
    Left = 307
    Top = 168
    Width = 265
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = '  NTicks_Diffu_Ring_to_Core_Cyt'
  end
  object Label11: TLabel
    Left = 431
    Top = 208
    Width = 127
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = '  NTicks_SERCA'
  end
  object Label12: TLabel
    Left = 396
    Top = 247
    Width = 162
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = '  NTicks_test_trends'
  end
  object Label13: TLabel
    Left = 379
    Top = 580
    Width = 155
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'ScalingProbConst ='
  end
  object Label33: TLabel
    Left = 403
    Top = 820
    Width = 66
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Kterm ='
  end
  object Label14: TLabel
    Left = 357
    Top = 328
    Width = 202
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Ispark_activation_tau_ms'
  end
  object Label15: TLabel
    Left = 429
    Top = 288
    Width = 124
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Sr_Ca_t=0_mM'
  end
  object Label16: TLabel
    Left = 40
    Top = 7
    Width = 1103
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 
      'p:= ScalingPobConst*(CRU_ProbConst/144) * NRyR* power((Casub_loc' +
      'al/CRU_Casens ), CRU_ProbPower)*BorderEffect[NRyR]*TimeTick;'
  end
  object Label17: TLabel
    Left = 41
    Top = 52
    Width = 95
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Pup mM/ms'
  end
  object Label18: TLabel
    Left = 40
    Top = 91
    Width = 91
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'gCaL nS/pF'
  end
  object Label30: TLabel
    Left = 816
    Top = 39
    Width = 165
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Parameters summary'
  end
  object Edit12: TEdit
    Left = 145
    Top = 45
    Width = 107
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 0
    Text = '0.012'
  end
  object Edit13: TEdit
    Left = 145
    Top = 85
    Width = 107
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 1
    Text = '0.464'
  end
  object Edit1: TEdit
    Left = 528
    Top = 493
    Width = 157
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 2
    Text = '0.00015'
  end
  object Edit2: TEdit
    Left = 528
    Top = 535
    Width = 157
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 3
    Text = '0.00027'
  end
  object Edit3: TEdit
    Left = 528
    Top = 453
    Width = 157
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 4
    Text = '3'
  end
  object CheckBox3: TCheckBox
    Left = 41
    Top = 160
    Width = 256
    Height = 25
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'beta adrenergic stimulation'
    TabOrder = 5
  end
  object Edit22: TEdit
    Left = 133
    Top = 193
    Width = 138
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 6
    Text = '0'
  end
  object Edit23: TEdit
    Left = 133
    Top = 235
    Width = 138
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 7
    Text = '100'
  end
  object Edit4: TEdit
    Left = 145
    Top = 127
    Width = 107
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 8
    Text = '0.5'
  end
  object Edit5: TEdit
    Left = 580
    Top = 41
    Width = 105
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 9
    Text = '5'
  end
  object Edit6: TEdit
    Left = 580
    Top = 81
    Width = 105
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 10
    Text = '1'
  end
  object Edit7: TEdit
    Left = 580
    Top = 121
    Width = 105
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 11
    Text = '10'
  end
  object Edit8: TEdit
    Left = 580
    Top = 163
    Width = 105
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 12
    Text = '10'
  end
  object Edit9: TEdit
    Left = 580
    Top = 203
    Width = 105
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 13
    Text = '5'
  end
  object Edit10: TEdit
    Left = 580
    Top = 244
    Width = 105
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 14
    Text = '10'
  end
  object Edit11: TEdit
    Left = 528
    Top = 575
    Width = 157
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 15
    Text = '1'
  end
  object CheckBox11: TCheckBox
    Left = 389
    Top = 363
    Width = 219
    Height = 26
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Do_Buffer_CQ_jSR'
    Checked = True
    State = cbChecked
    TabOrder = 16
  end
  object RadioGroup2: TRadioGroup
    Left = 379
    Top = 667
    Width = 244
    Height = 138
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Termination'
    ItemIndex = 2
    Items.Strings = (
      '2022 JGP Iterm=0.175'
      'scale via phase trans'
      'Iterm=Kterm*I_1RyR')
    TabOrder = 17
  end
  object Edit25: TEdit
    Left = 491
    Top = 815
    Width = 109
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 18
    Text = '1'
  end
  object Edit14: TEdit
    Left = 580
    Top = 324
    Width = 105
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 19
    Text = '10'
  end
  object Edit15: TEdit
    Left = 580
    Top = 284
    Width = 105
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 20
    Text = '1'
  end
  object CheckBox1: TCheckBox
    Left = 429
    Top = 607
    Width = 256
    Height = 26
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Include CRU border effect'
    Checked = True
    State = cbChecked
    TabOrder = 21
  end
  object GroupBox1: TGroupBox
    Left = 43
    Top = 453
    Width = 252
    Height = 310
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'External current'
    Color = clGradientActiveCaption
    ParentBackground = False
    ParentColor = False
    TabOrder = 22
    object Label49: TLabel
      Left = 7
      Top = 52
      Width = 131
      Height = 22
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Ramp_begin_ms'
    end
    object Label50: TLabel
      Left = 7
      Top = 83
      Width = 114
      Height = 22
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Ramp_dur_ms'
    end
    object Label51: TLabel
      Left = 5
      Top = 112
      Width = 124
      Height = 22
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Ramp_ampl_pA'
    end
    object Label52: TLabel
      Left = 9
      Top = 199
      Width = 129
      Height = 22
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Tonic_begin_ms'
    end
    object Label53: TLabel
      Left = 9
      Top = 232
      Width = 112
      Height = 22
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Tonic_dur_ms'
    end
    object Label54: TLabel
      Left = 7
      Top = 264
      Width = 122
      Height = 22
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Tonic_ampl_pA'
    end
    object CheckBox13: TCheckBox
      Left = 17
      Top = 23
      Width = 164
      Height = 25
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Add Ramp current'
      TabOrder = 0
    end
    object Edit37: TEdit
      Left = 149
      Top = 47
      Width = 90
      Height = 30
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 1
      Text = '5000'
    end
    object Edit38: TEdit
      Left = 149
      Top = 79
      Width = 90
      Height = 30
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 2
      Text = '10000'
    end
    object Edit39: TEdit
      Left = 149
      Top = 113
      Width = 90
      Height = 30
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 3
      Text = '10'
    end
    object CheckBox14: TCheckBox
      Left = 17
      Top = 160
      Width = 164
      Height = 25
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Add tonic cuurent'
      TabOrder = 4
    end
    object Edit40: TEdit
      Left = 149
      Top = 193
      Width = 90
      Height = 30
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 5
      Text = '5000'
    end
    object Edit41: TEdit
      Left = 149
      Top = 228
      Width = 90
      Height = 30
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 6
      Text = '10000'
    end
    object Edit42: TEdit
      Left = 149
      Top = 261
      Width = 90
      Height = 30
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 7
      Text = '10'
    end
  end
  object GroupBox2: TGroupBox
    Left = 43
    Top = 275
    Width = 252
    Height = 169
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Change gCaL'
    Color = clGradientActiveCaption
    ParentBackground = False
    ParentColor = False
    TabOrder = 23
    object Label20: TLabel
      Left = 9
      Top = 52
      Width = 131
      Height = 22
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Ramp_begin_ms'
    end
    object Label21: TLabel
      Left = 9
      Top = 83
      Width = 114
      Height = 22
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Ramp_dur_ms'
    end
    object Label22: TLabel
      Left = 11
      Top = 112
      Width = 126
      Height = 22
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Max_nS_per_pF'
    end
    object CheckBox2: TCheckBox
      Left = 17
      Top = 23
      Width = 164
      Height = 25
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Add gCaL Ramp'
      TabOrder = 0
    end
    object Edit16: TEdit
      Left = 149
      Top = 47
      Width = 90
      Height = 30
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 1
      Text = '5000'
    end
    object Edit17: TEdit
      Left = 149
      Top = 79
      Width = 90
      Height = 30
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 2
      Text = '10000'
    end
    object Edit18: TEdit
      Left = 149
      Top = 113
      Width = 90
      Height = 30
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 3
      Text = '-0.2'
    end
  end
  object CheckBox7: TCheckBox
    Left = 389
    Top = 399
    Width = 234
    Height = 27
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'INI state: Steady-state fCQ'
    Checked = True
    State = cbChecked
    TabOrder = 24
  end
  object CheckBox15: TCheckBox
    Left = 721
    Top = 18
    Width = 223
    Height = 27
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Enable SK Ca-K current'
    Checked = True
    State = cbChecked
    TabOrder = 25
  end
  object Label55: TLabel
    Left = 721
    Top = 49
    Width = 33
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'gSK'
  end
  object Edit43: TEdit
    Left = 760
    Top = 45
    Width = 71
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 26
    Text = '0.008'
  end
  object Label56: TLabel
    Left = 843
    Top = 49
    Width = 48
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'KmSK'
  end
  object Edit44: TEdit
    Left = 899
    Top = 45
    Width = 71
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 27
    Text = '0.0005'
  end
  object Label57: TLabel
    Left = 984
    Top = 49
    Width = 30
    Height = 22
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'nSK'
  end
  object Edit45: TEdit
    Left = 1022
    Top = 45
    Width = 71
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 28
    Text = '4'
  end
  object GroupBox3: TGroupBox
    Left = 721
    Top = 83
    Width = 419
    Height = 202
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Emerging players'
    TabOrder = 29
    object CheckBox16: TCheckBox
      Left = 12
      Top = 30
      Width = 95
      Height = 27
      Caption = 'SOCE'
      TabOrder = 0
    end
    object Label58: TLabel
      Left = 112
      Top = 33
      Width = 44
      Height = 22
      Caption = 'gSOCE'
    end
    object Edit46: TEdit
      Left = 164
      Top = 29
      Width = 71
      Height = 30
      TabOrder = 1
      Text = '0.003'
    end
    object Label59: TLabel
      Left = 246
      Top = 33
      Width = 64
      Height = 22
      Caption = 'KdSOCE'
    end
    object Edit47: TEdit
      Left = 318
      Top = 29
      Width = 71
      Height = 30
      TabOrder = 2
      Text = '0.3'
    end
    object CheckBox17: TCheckBox
      Left = 12
      Top = 69
      Width = 95
      Height = 27
      Caption = 'PIEZO'
      TabOrder = 3
    end
    object Label60: TLabel
      Left = 112
      Top = 72
      Width = 50
      Height = 22
      Caption = 'gPIEZO'
    end
    object Edit48: TEdit
      Left = 164
      Top = 68
      Width = 71
      Height = 30
      TabOrder = 4
      Text = '0.005'
    end
    object Label61: TLabel
      Left = 246
      Top = 72
      Width = 55
      Height = 22
      Caption = 'stretch'
    end
    object Edit49: TEdit
      Left = 318
      Top = 68
      Width = 71
      Height = 30
      TabOrder = 5
      Text = '1.0'
    end
    object CheckBox18: TCheckBox
      Left = 12
      Top = 108
      Width = 95
      Height = 27
      Caption = 'IP3R'
      TabOrder = 6
    end
    object Label62: TLabel
      Left = 112
      Top = 111
      Width = 25
      Height = 22
      Caption = 'IP3'
    end
    object Edit50: TEdit
      Left = 164
      Top = 107
      Width = 71
      Height = 30
      TabOrder = 7
      Text = '0.01'
    end
    object Label63: TLabel
      Left = 246
      Top = 111
      Width = 35
      Height = 22
      Caption = 'kIP3'
    end
    object Edit51: TEdit
      Left = 318
      Top = 107
      Width = 71
      Height = 30
      TabOrder = 8
      Text = '0.08'
    end
    object CheckBox19: TCheckBox
      Left = 12
      Top = 149
      Width = 315
      Height = 27
      Caption = 'IP3 AC/cAMP/PKA amplification'
      TabOrder = 9
    end
  end
  object Memo4: TMemo
    Left = 721
    Top = 295
    Width = 419
    Height = 550
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    ScrollBars = ssVertical
    TabOrder = 30
  end
end
