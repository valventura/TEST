object fTest: TfTest
  Left = 0
  Top = 0
  Margins.Left = 5
  Margins.Top = 5
  Margins.Right = 5
  Margins.Bottom = 5
  Caption = 'Test'
  ClientHeight = 605
  ClientWidth = 955
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -18
  Font.Name = 'Segoe UI'
  Font.Style = []
  PixelsPerInch = 144
  TextHeight = 25
  object GroupBox2: TGroupBox
    Left = 476
    Top = 88
    Width = 410
    Height = 254
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'V clamp'
    Color = clMoneyGreen
    ParentBackground = False
    ParentColor = False
    TabOrder = 0
    object Label14: TLabel
      Left = 23
      Top = 32
      Width = 54
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'V_hold'
    end
    object Label15: TLabel
      Left = 19
      Top = 73
      Width = 61
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'V begin'
    end
    object Label16: TLabel
      Left = 31
      Top = 111
      Width = 46
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'V end'
    end
    object Label17: TLabel
      Left = 25
      Top = 156
      Width = 50
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'V step'
    end
    object Label18: TLabel
      Left = 187
      Top = 28
      Width = 104
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'V_TBegin, ms'
    end
    object Label19: TLabel
      Left = 187
      Top = 64
      Width = 88
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'V_Tend, ms'
    end
    object Label20: TLabel
      Left = 187
      Top = 112
      Width = 109
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'V_Trecord, ms'
    end
    object Label21: TLabel
      Left = 187
      Top = 160
      Width = 135
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'V_TSampling, ms'
    end
    object Label22: TLabel
      Left = 295
      Top = 196
      Width = 95
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'dL_at_Vhold'
    end
    object Label23: TLabel
      Left = 297
      Top = 228
      Width = 90
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'fL_at_Vhold'
    end
    object Edit14: TEdit
      Left = 84
      Top = 24
      Width = 80
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 0
      Text = '-45'
    end
    object Edit15: TEdit
      Left = 84
      Top = 64
      Width = 80
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 1
      Text = '-40'
    end
    object Edit16: TEdit
      Left = 84
      Top = 104
      Width = 80
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 2
      Text = '40'
    end
    object Edit17: TEdit
      Left = 84
      Top = 151
      Width = 80
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 3
      Text = '5'
    end
    object Edit18: TEdit
      Left = 316
      Top = 24
      Width = 83
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 4
      Text = '5'
    end
    object Edit19: TEdit
      Left = 316
      Top = 64
      Width = 83
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 5
      Text = '105'
    end
    object Edit20: TEdit
      Left = 316
      Top = 104
      Width = 83
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 6
      Text = '110'
    end
    object Button12: TButton
      Left = 69
      Top = 203
      Width = 112
      Height = 37
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Start V clamp'
      TabOrder = 7
      OnClick = Button12Click
    end
    object Edit21: TEdit
      Left = 316
      Top = 156
      Width = 83
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 8
      Text = '0.15'
    end
  end
  object GroupBox4: TGroupBox
    Left = 69
    Top = 88
    Width = 364
    Height = 417
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Test CRU'
    Color = clLime
    ParentBackground = False
    ParentColor = False
    TabOrder = 1
    object Label28: TLabel
      Left = 23
      Top = 111
      Width = 72
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = '#RyRs = '
    end
    object Label29: TLabel
      Left = 20
      Top = 135
      Width = 73
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = '#Voxels='
    end
    object Label36: TLabel
      Left = 214
      Top = 285
      Width = 30
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'in X'
    end
    object Label37: TLabel
      Left = 215
      Top = 321
      Width = 29
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'in Y'
    end
    object CheckBox1: TCheckBox
      Left = 7
      Top = 20
      Width = 184
      Height = 27
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'CRU fire test at ms'
      TabOrder = 0
    end
    object Edit3: TEdit
      Left = 187
      Top = 22
      Width = 117
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 1
      Text = '1'
    end
    object Edit23: TEdit
      Left = 266
      Top = 226
      Width = 55
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 2
      Text = '1'
    end
    object CheckBox9: TCheckBox
      Left = 7
      Top = 46
      Width = 151
      Height = 24
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Plot only Ispark'
      TabOrder = 3
    end
    object CheckBox3: TCheckBox
      Left = 9
      Top = 164
      Width = 213
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Show CRUtest in white'
      TabOrder = 4
    end
    object CheckBox10: TCheckBox
      Left = 10
      Top = 187
      Width = 349
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Show 0 voxel of CRU (xy cross-lines)'
      TabOrder = 5
    end
    object Button24: TButton
      Left = 11
      Top = 300
      Width = 190
      Height = 36
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Shift CRU xy (voxels) ='
      TabOrder = 6
      OnClick = Button24Click
    end
    object Edit26: TEdit
      Left = 255
      Top = 283
      Width = 54
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 7
      Text = '-5'
    end
    object Button25: TButton
      Left = 11
      Top = 261
      Width = 190
      Height = 37
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Set CRU in array center'
      TabOrder = 8
      OnClick = Button25Click
    end
    object Edit27: TEdit
      Left = 256
      Top = 318
      Width = 53
      Height = 33
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 9
      Text = '-5'
    end
    object Button4: TButton
      Left = 9
      Top = 224
      Width = 251
      Height = 35
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Find CRU of given size (voxels)'
      TabOrder = 10
      OnClick = Button4Click
    end
    object Button15: TButton
      Left = 7
      Top = 74
      Width = 122
      Height = 38
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Set CRU index'
      TabOrder = 11
    end
    object Edit6: TEdit
      Left = 142
      Top = 78
      Width = 109
      Height = 33
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 12
      Text = '0'
    end
    object UpDown1: TUpDown
      Left = 257
      Top = 66
      Width = 39
      Height = 59
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 13
      OnClick = UpDown1Click
    end
    object Button1: TButton
      Left = 36
      Top = 360
      Width = 133
      Height = 37
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'set CRU test'
      TabOrder = 14
      OnClick = Button1Click
    end
  end
end
